# Prompts

- `system_<condition>.txt`: the system prompt for each condition, shown with the clean warehouse's live schema. On a faulted warehouse the live-schema block lists that warehouse's tables and columns.
- `auto_profile_first_message_combined_Q01.txt`: the first user message in the auto-profile condition, for Q01 on the combined warehouse.
- In every other condition the first user message is the question text alone (see `sql/02_questions.sql`).
- After each action the harness replies with the query result (up to 30 rows), the profile output, or an error.
