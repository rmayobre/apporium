CREATE TABLE "accounts" ("id" TEXT NOT NULL, "username" TEXT NOT NULL UNIQUE, "role" TEXT NOT NULL, "created_at" INTEGER NOT NULL, PRIMARY KEY ("id"));
CREATE TABLE "sign_in_methods" ("account_id" TEXT NOT NULL REFERENCES accounts (id) ON DELETE CASCADE, "kind" TEXT NOT NULL, "secret" TEXT NOT NULL, PRIMARY KEY ("account_id", "kind"));
CREATE TABLE "sessions" ("id" TEXT NOT NULL, "account_id" TEXT NOT NULL REFERENCES accounts (id) ON DELETE CASCADE, "token_hash" TEXT NOT NULL UNIQUE, "client" TEXT NOT NULL, "created_at" INTEGER NOT NULL, "last_used_at" INTEGER NOT NULL, PRIMARY KEY ("id"));
CREATE TABLE "invites" ("code_hash" TEXT NOT NULL, "expires_at" INTEGER NOT NULL, PRIMARY KEY ("code_hash"));
CREATE TABLE "settings" ("name" TEXT NOT NULL, "value" TEXT NOT NULL, PRIMARY KEY ("name"));
PRAGMA user_version = 1;
