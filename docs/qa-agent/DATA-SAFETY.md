# Data Safety and Database Governance

Read before any SQL, setting change or transaction. How queries are written, saved and shown as evidence is in [EVIDENCE-STANDARDS.md](EVIDENCE-STANDARDS.md).

## 1. SQL rules

1. SQL is read only by default. SELECT on the QA database is allowed for QA verification.
2. INSERT, UPDATE, DELETE, MERGE, TRUNCATE, DROP, ALTER, CREATE, and EXEC of a procedure that changes data need the user's explicit approval for that exact statement. Approval for one statement does not cover the next one.
3. Approved changes run in QA only, after a SELECT of the target rows, and are marked clearly in the SQL file.
4. Never change a Production database, with or without a request in passing.
5. Never change data in SQL to make a screen look right, to pass a case or to get around a failed flow.
6. The login ReadUser is meant to be read only. This does not replace rules 1 to 5.

## 2. Check the context before every session and after every switch

1. Company and branch on the MAC1 header, company in the Portal, database in the SSMS dropdown. All three must be the same company. Companies share no data.
2. The environment is QA. A server, URL or database that I do not recognise: stop and ask.
3. MAC1 build from System & Devices > About, and the Portal version. Never from memory.
4. The signed-in user and its role.
5. Never assume that the SSMS tab still has the database of the last session.

## 3. Credentials

1. Read them from `.env`, trim them, never print them. Ask only when a key is missing.
2. No password, PIN, access code or connection string in chat, logs, SQL files, screenshots, videos, reports or DevOps. Take the picture before typing or after the field is gone.
3. A secret that got into a file: tell the user at once and remove it from the file. The repository is pushed every day, so the secret may already be on the remote and must be changed.
4. Card numbers and personal data of customers are withheld from reports.

## 4. When verification is not possible

| Situation | What to do |
|---|---|
| Database not reachable | Mark the DB verification "Not Executed" with the reason and time. It is neither Passed nor Failed. Go on with screen checks if this is safe. Log a blocker. Result of the case: EVIDENCE-QUALITY-GATE section 2 |
| Query incomplete or not sure | Status Written, not Verified. No conclusion from it. Finish it and run it again |
| Relationship not verified | Confirm it by metadata (sys.foreign_keys), real records and behaviour. Until then section 5 of the knowledge base, and not the only proof of a result |
| Screen and database differ | Check first: same company, branch, day, time zone, filter, and whether a Sync is due. Then repeat the query. A real difference goes to the defect investigation |
| Record used by someone else | Do not change it. Use my own record |
| Data of another branch or company visible | Stop, capture it, treat it as a possible Critical risk. Do not open or change the foreign records |

After an outage: run the missing DB checks before the case gets its final result, and check that the data did not change in between.

## 5. Transactions and settings

1. Before: note the values that will change (Executive Summary, stock, cash, status).
2. After: the Executive Summary check and the Stock quantity check of CLAUDE.md, and the stock chain check: source document, InvStockIn or InvStockOut with items, InvStoreTransaction, cost. Services must not move stock. Saved query: `docs/macone-app/pos-dashboard/evidence/run8-2026-11-20/Stock_chain_check.sql`.
3. A changed setting or permission: note the original value, restore it right after the case, check it again. If it could not be restored, tell the user at once.
4. Everything created or changed goes into the test data list of the story.
