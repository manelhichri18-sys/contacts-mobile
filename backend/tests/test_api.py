from pathlib import Path
import sys

from fastapi.testclient import TestClient
import jwt
import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from main import JWT_ALGORITHM, _jwt_secret, app


@pytest.fixture()
def client(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> TestClient:
    db_file = tmp_path / 'test_contacts.db'
    monkeypatch.setenv('CONTACTS_DB_PATH', str(db_file))
    with TestClient(app) as test_client:
        yield test_client


def _auth_header(token: str) -> dict[str, str]:
    return {'Authorization': f'Bearer {token}'}


def test_jwt_signup_login_and_me(client: TestClient) -> None:
    signup_resp = client.post(
        '/auth/signup',
        json={
            'name': 'Alice Martin',
            'email': 'Alice@Example.com',
            'password': 'secret123',
        },
    )
    assert signup_resp.status_code == 201
    signup_data = signup_resp.json()
    assert signup_data['token_type'] == 'bearer'
    assert signup_data['user']['email'] == 'alice@example.com'

    decoded = jwt.decode(
        signup_data['token'],
        _jwt_secret(),
        algorithms=[JWT_ALGORITHM],
    )
    assert decoded['email'] == 'alice@example.com'

    dup_resp = client.post(
        '/auth/signup',
        json={
            'name': 'Alice 2',
            'email': 'alice@example.com',
            'password': 'secret123',
        },
    )
    assert dup_resp.status_code == 409

    bad_login = client.post(
        '/auth/login',
        json={'email': 'alice@example.com', 'password': 'wrong'},
    )
    assert bad_login.status_code == 401

    login_resp = client.post(
        '/auth/login',
        json={'email': 'alice@example.com', 'password': 'secret123'},
    )
    assert login_resp.status_code == 200
    token = login_resp.json()['token']

    me_resp = client.get('/auth/me', headers=_auth_header(token))
    assert me_resp.status_code == 200
    assert me_resp.json()['email'] == 'alice@example.com'

    invalid_resp = client.get('/auth/me', headers=_auth_header('not.a.jwt'))
    assert invalid_resp.status_code == 401


def test_contacts_crud_favorites_and_owner_isolation(client: TestClient) -> None:
    alice = client.post(
        '/auth/signup',
        json={
            'name': 'Alice',
            'email': 'alice@example.com',
            'password': 'password1',
        },
    ).json()
    bob = client.post(
        '/auth/signup',
        json={
            'name': 'Bob',
            'email': 'bob@example.com',
            'password': 'password2',
        },
    ).json()

    unauth = client.get('/contacts')
    assert unauth.status_code == 401

    created = client.post(
        '/contacts',
        headers=_auth_header(alice['token']),
        json={
            'name': 'Dr. Nadia',
            'email': 'nadia@lab.org',
            'phone': '+33600000000',
            'company': 'CNRS',
            'notes': 'Partenaire IA',
            'is_favorite': True,
        },
    )
    assert created.status_code == 201
    contact = created.json()
    assert contact['company'] == 'CNRS'
    assert contact['is_favorite'] is True
    contact_id = contact['id']

    alice_list = client.get('/contacts', headers=_auth_header(alice['token']))
    assert alice_list.status_code == 200
    assert len(alice_list.json()) == 1

    bob_list = client.get('/contacts', headers=_auth_header(bob['token']))
    assert bob_list.status_code == 200
    assert bob_list.json() == []

    bob_edit = client.put(
        f'/contacts/{contact_id}',
        headers=_auth_header(bob['token']),
        json={'name': 'Hacked', 'email': 'h@x.com', 'phone': ''},
    )
    assert bob_edit.status_code == 404

    updated = client.put(
        f'/contacts/{contact_id}',
        headers=_auth_header(alice['token']),
        json={
            'name': 'Dr. Nadia K.',
            'email': 'nadia@lab.org',
            'phone': '+33611111111',
            'company': 'INRIA',
            'notes': 'Co-directrice',
            'is_favorite': False,
        },
    )
    assert updated.status_code == 200
    assert updated.json()['name'] == 'Dr. Nadia K.'
    assert updated.json()['is_favorite'] is False

    filtered = client.get('/contacts?q=inria', headers=_auth_header(alice['token']))
    assert filtered.status_code == 200
    assert len(filtered.json()) == 1

    deleted = client.delete(
        f'/contacts/{contact_id}',
        headers=_auth_header(alice['token']),
    )
    assert deleted.status_code == 200
    assert client.get('/contacts', headers=_auth_header(alice['token'])).json() == []
