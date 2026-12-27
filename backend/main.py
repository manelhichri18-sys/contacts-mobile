from __future__ import annotations

from contextlib import asynccontextmanager, contextmanager
from datetime import datetime, timedelta, timezone
import hashlib
import hmac
import os
from pathlib import Path
import secrets
import sqlite3
from typing import Annotated, Generator

from fastapi import Depends, FastAPI, Header, HTTPException, Query, status
from starlette.middleware.cors import CORSMiddleware
import jwt
from pydantic import BaseModel, Field

DEFAULT_DB_PATH = Path(__file__).resolve().parent / 'contacts.db'
JWT_ALGORITHM = 'HS256'
JWT_EXP_HOURS = 24


def _jwt_secret() -> str:
    return os.environ.get('JWT_SECRET', 'dev-contacts-secret-change-in-prod-32bytes!')


def _db_path() -> Path:
    return Path(os.environ.get('CONTACTS_DB_PATH', str(DEFAULT_DB_PATH)))


def _utc_now() -> datetime:
    return datetime.now(timezone.utc)


def _utc_now_iso() -> str:
    return _utc_now().isoformat()


@contextmanager
def _get_connection() -> Generator[sqlite3.Connection, None, None]:
    path = _db_path()
    path.parent.mkdir(parents=True, exist_ok=True)
    conn = sqlite3.connect(path, check_same_thread=False)
    conn.row_factory = sqlite3.Row
    conn.execute('PRAGMA foreign_keys = ON')
    try:
        yield conn
    finally:
        conn.close()


def init_db() -> None:
    """Create SQLite tables and apply lightweight column migrations."""
    with _get_connection() as conn:
        conn.executescript(
            """
            CREATE TABLE IF NOT EXISTS users (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                email TEXT NOT NULL UNIQUE,
                password_hash TEXT NOT NULL,
                created_at TEXT NOT NULL
            );

            CREATE TABLE IF NOT EXISTS contacts (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                user_id INTEGER NOT NULL,
                name TEXT NOT NULL,
                email TEXT NOT NULL,
                phone TEXT NOT NULL DEFAULT '',
                company TEXT NOT NULL DEFAULT '',
                notes TEXT NOT NULL DEFAULT '',
                is_favorite INTEGER NOT NULL DEFAULT 0,
                updated_at TEXT NOT NULL,
                FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
            );
            """
        )
        existing_cols = {
            row['name']
            for row in conn.execute('PRAGMA table_info(contacts)').fetchall()
        }
        if 'company' not in existing_cols:
            conn.execute(
                "ALTER TABLE contacts ADD COLUMN company TEXT NOT NULL DEFAULT ''"
            )
        if 'notes' not in existing_cols:
            conn.execute(
                "ALTER TABLE contacts ADD COLUMN notes TEXT NOT NULL DEFAULT ''"
            )
        if 'is_favorite' not in existing_cols:
            conn.execute(
                'ALTER TABLE contacts ADD COLUMN is_favorite INTEGER NOT NULL DEFAULT 0'
            )
        conn.commit()


def _hash_password(password: str, salt_hex: str | None = None) -> str:
    salt = bytes.fromhex(salt_hex) if salt_hex else secrets.token_bytes(16)
    digest = hashlib.pbkdf2_hmac('sha256', password.encode('utf-8'), salt, 100_000)
    return f'{salt.hex()}${digest.hex()}'


def _verify_password(password: str, stored_hash: str) -> bool:
    if '$' not in stored_hash:
        return False
    salt_hex, expected_hex = stored_hash.split('$', 1)
    candidate = _hash_password(password, salt_hex=salt_hex)
    _, candidate_hex = candidate.split('$', 1)
    return hmac.compare_digest(candidate_hex, expected_hex)


def _create_jwt_token(user: UserOut) -> str:
    now = _utc_now()
    payload = {
        'sub': str(user.id),
        'email': user.email,
        'name': user.name,
        'iat': int(now.timestamp()),
        'exp': int((now + timedelta(hours=JWT_EXP_HOURS)).timestamp()),
    }
    return jwt.encode(payload, _jwt_secret(), algorithm=JWT_ALGORITHM)


class SignUpRequest(BaseModel):
    name: str = Field(min_length=1)
    email: str = Field(min_length=3)
    password: str = Field(min_length=6)


class LoginRequest(BaseModel):
    email: str = Field(min_length=3)
    password: str = Field(min_length=1)


class UserOut(BaseModel):
    id: int
    name: str
    email: str


class AuthResponse(BaseModel):
    token: str
    token_type: str = 'bearer'
    user: UserOut


class ContactPayload(BaseModel):
    name: str = Field(min_length=1)
    email: str = Field(min_length=3)
    phone: str = ''
    company: str = ''
    notes: str = ''
    is_favorite: bool = False


class ContactOut(BaseModel):
    id: int
    name: str
    email: str
    phone: str
    company: str
    notes: str
    is_favorite: bool
    updated_at: str


def _validate_email(email: str) -> str:
    normalized = email.strip().lower()
    if '@' not in normalized or normalized.startswith('@') or normalized.endswith('@'):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail='Adresse email invalide',
        )
    return normalized


def _extract_bearer_token(authorization: str | None) -> str:
    if not authorization or not authorization.lower().startswith('bearer '):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail='Connectez-vous pour accéder à vos contacts',
        )
    token = authorization[7:].strip()
    if not token:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail='Connectez-vous pour accéder à vos contacts',
        )
    return token


def get_current_user(
    authorization: Annotated[str | None, Header()] = None,
) -> UserOut:
    init_db()
    token = _extract_bearer_token(authorization)
    try:
        payload = jwt.decode(
            token,
            _jwt_secret(),
            algorithms=[JWT_ALGORITHM],
        )
        user_id = int(payload['sub'])
    except (jwt.PyJWTError, KeyError, ValueError) as exc:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail='Session JWT expirée ou invalide',
        ) from exc

    with _get_connection() as conn:
        row = conn.execute(
            'SELECT id, name, email FROM users WHERE id = ?',
            (user_id,),
        ).fetchone()
    if row is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail='Utilisateur introuvable',
        )
    return UserOut(id=int(row['id']), name=row['name'], email=row['email'])


@asynccontextmanager
async def lifespan(_: FastAPI):
    init_db()
    yield


app = FastAPI(title='Mon Répertoire API (JWT + SQLite)', lifespan=lifespan)

app.add_middleware(
    CORSMiddleware,
    allow_origins=['*'],
    allow_credentials=False,
    allow_methods=['*'],
    allow_headers=['*'],
)


@app.get('/health')
def health() -> dict[str, str]:
    return {'status': 'ok'}


@app.post(
    '/auth/signup',
    response_model=AuthResponse,
    status_code=status.HTTP_201_CREATED,
)
def signup(payload: SignUpRequest) -> AuthResponse:
    init_db()
    name = payload.name.strip()
    if not name:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail='Veuillez remplir tous les champs',
        )
    email = _validate_email(payload.email)
    if len(payload.password) < 6:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail='Le mot de passe doit contenir au moins 6 caractères',
        )

    password_hash = _hash_password(payload.password)
    created_at = _utc_now_iso()

    with _get_connection() as conn:
        existing = conn.execute(
            'SELECT id FROM users WHERE email = ?',
            (email,),
        ).fetchone()
        if existing is not None:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail='Cette adresse email a déjà un compte',
            )
        cursor = conn.execute(
            'INSERT INTO users (name, email, password_hash, created_at) VALUES (?, ?, ?, ?)',
            (name, email, password_hash, created_at),
        )
        if cursor.lastrowid is None:
            raise RuntimeError('SQLite did not return an ID for the new user')
        user_id = cursor.lastrowid
        conn.commit()

    user = UserOut(id=user_id, name=name, email=email)
    return AuthResponse(token=_create_jwt_token(user), user=user)


@app.post('/auth/login', response_model=AuthResponse)
def login(payload: LoginRequest) -> AuthResponse:
    init_db()
    email = _validate_email(payload.email)
    with _get_connection() as conn:
        row = conn.execute(
            'SELECT id, name, email, password_hash FROM users WHERE email = ?',
            (email,),
        ).fetchone()
        if row is None or not _verify_password(payload.password, row['password_hash']):
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail='Email ou mot de passe incorrect',
            )

    user = UserOut(id=int(row['id']), name=row['name'], email=row['email'])
    return AuthResponse(token=_create_jwt_token(user), user=user)


@app.post('/auth/logout')
def logout(
    _: Annotated[UserOut, Depends(get_current_user)],
) -> dict[str, bool]:
    return {'ok': True}


@app.get('/auth/me', response_model=UserOut)
def me(
    user: Annotated[UserOut, Depends(get_current_user)],
) -> UserOut:
    return user


def _row_to_contact(row: sqlite3.Row) -> ContactOut:
    return ContactOut(
        id=int(row['id']),
        name=row['name'],
        email=row['email'],
        phone=row['phone'],
        company=row['company'],
        notes=row['notes'],
        is_favorite=bool(row['is_favorite']),
        updated_at=row['updated_at'],
    )


@app.get('/contacts', response_model=list[ContactOut])
def list_contacts(
    user: Annotated[UserOut, Depends(get_current_user)],
    q: Annotated[str | None, Query()] = None,
) -> list[ContactOut]:
    search = (q or '').strip().lower()
    with _get_connection() as conn:
        if search:
            like_pattern = f'%{search}%'
            rows = conn.execute(
                """
                SELECT id, name, email, phone, company, notes, is_favorite, updated_at
                FROM contacts
                WHERE user_id = ?
                  AND (
                    LOWER(name) LIKE ?
                    OR LOWER(email) LIKE ?
                    OR LOWER(phone) LIKE ?
                    OR LOWER(company) LIKE ?
                  )
                ORDER BY is_favorite DESC, updated_at DESC, id DESC
                """,
                (user.id, like_pattern, like_pattern, like_pattern, like_pattern),
            ).fetchall()
        else:
            rows = conn.execute(
                """
                SELECT id, name, email, phone, company, notes, is_favorite, updated_at
                FROM contacts
                WHERE user_id = ?
                ORDER BY is_favorite DESC, updated_at DESC, id DESC
                """,
                (user.id,),
            ).fetchall()
    return [_row_to_contact(row) for row in rows]


@app.post(
    '/contacts',
    response_model=ContactOut,
    status_code=status.HTTP_201_CREATED,
)
def create_contact(
    payload: ContactPayload,
    user: Annotated[UserOut, Depends(get_current_user)],
) -> ContactOut:
    name = payload.name.strip()
    if not name:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail='Champ obligatoire',
        )
    email = _validate_email(payload.email)
    phone = payload.phone.strip()
    company = payload.company.strip()
    notes = payload.notes.strip()
    updated_at = _utc_now_iso()

    with _get_connection() as conn:
        cursor = conn.execute(
            """
            INSERT INTO contacts (
                user_id, name, email, phone, company, notes, is_favorite, updated_at
            )
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            """,
            (
                user.id,
                name,
                email,
                phone,
                company,
                notes,
                int(payload.is_favorite),
                updated_at,
            ),
        )
        if cursor.lastrowid is None:
            raise RuntimeError('SQLite did not return an ID for the new contact')
        contact_id = cursor.lastrowid
        conn.commit()
        row = conn.execute(
            """
            SELECT id, name, email, phone, company, notes, is_favorite, updated_at
            FROM contacts
            WHERE id = ?
            """,
            (contact_id,),
        ).fetchone()
    return _row_to_contact(row)


@app.put('/contacts/{contact_id}', response_model=ContactOut)
def update_contact(
    contact_id: int,
    payload: ContactPayload,
    user: Annotated[UserOut, Depends(get_current_user)],
) -> ContactOut:
    name = payload.name.strip()
    if not name:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail='Champ obligatoire',
        )
    email = _validate_email(payload.email)
    phone = payload.phone.strip()
    company = payload.company.strip()
    notes = payload.notes.strip()
    updated_at = _utc_now_iso()

    with _get_connection() as conn:
        cursor = conn.execute(
            """
            UPDATE contacts
            SET name = ?, email = ?, phone = ?, company = ?, notes = ?,
                is_favorite = ?, updated_at = ?
            WHERE id = ? AND user_id = ?
            """,
            (
                name,
                email,
                phone,
                company,
                notes,
                int(payload.is_favorite),
                updated_at,
                contact_id,
                user.id,
            ),
        )
        if cursor.rowcount == 0:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail='Contact introuvable',
            )
        conn.commit()
        row = conn.execute(
            """
            SELECT id, name, email, phone, company, notes, is_favorite, updated_at
            FROM contacts
            WHERE id = ?
            """,
            (contact_id,),
        ).fetchone()
    return _row_to_contact(row)


@app.delete('/contacts/{contact_id}')
def delete_contact(
    contact_id: int,
    user: Annotated[UserOut, Depends(get_current_user)],
) -> dict[str, bool]:
    with _get_connection() as conn:
        cursor = conn.execute(
            'DELETE FROM contacts WHERE id = ? AND user_id = ?',
            (contact_id, user.id),
        )
        if cursor.rowcount == 0:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail='Contact introuvable',
            )
        conn.commit()
    return {'ok': True}
