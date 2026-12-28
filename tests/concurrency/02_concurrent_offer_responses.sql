/*
=========================================================
TEST 02: CONCURRENT OFFER RESPONSES
=========================================================

Database: smart_placement_db
Offer ID: 3

Session A: Accept the offer.
Session B: Decline the same offer.

Expected:
Only one response should succeed.
The second response should fail because the offer
is no longer pending.
*/


/*
SESSION A

Run these two statements in Query Tool A.
Do NOT commit yet.
*/

BEGIN;

SELECT public.respond_to_offer(3, 'accepted');


/*
SESSION B

Open a second Query Tool connection.

Run:

BEGIN;

SELECT public.respond_to_offer(3, 'declined');

This should wait for Session A.
*/


/*
SESSION A

After Session B starts waiting, execute:

COMMIT;
*/


/*
SESSION B

Expected: An error because the offer is no longer pending.

After the error, execute:

ROLLBACK;
*/


/*
FINAL VERIFICATION

Run after both sessions finish.
*/

SELECT
    offer_id,
    application_id,
    status,
    responded_at
FROM public.offers
WHERE offer_id = 3;
