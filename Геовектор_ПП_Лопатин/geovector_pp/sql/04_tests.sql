BEGIN;
DO $$ BEGIN
  IF (SELECT count(*) FROM services) <> 6 OR (SELECT count(*) FROM clients) <> 3
     OR (SELECT count(*) FROM requests) <> 3 OR (SELECT count(*) FROM request_services) <> 6
     OR (SELECT count(*) FROM proposals) <> 1 THEN RAISE EXCEPTION 'Unexpected demo counts'; END IF;
  RAISE NOTICE 'OK: expected row counts';
  BEGIN
    INSERT INTO request_services VALUES (1,1);
    RAISE EXCEPTION 'Duplicate unexpectedly accepted';
  EXCEPTION WHEN unique_violation THEN RAISE NOTICE 'OK: duplicate rejected'; END;
  BEGIN
    INSERT INTO request_services VALUES (1,9999);
    RAISE EXCEPTION 'Invalid reference unexpectedly accepted';
  EXCEPTION WHEN foreign_key_violation THEN RAISE NOTICE 'OK: foreign key enforced'; END;
  BEGIN
    UPDATE proposals SET estimated_cost=-10 WHERE proposal_id=1;
    RAISE EXCEPTION 'Invalid cost unexpectedly accepted';
  EXCEPTION WHEN check_violation THEN RAISE NOTICE 'OK: positive cost enforced'; END;
  BEGIN
    UPDATE requests SET status='invalid' WHERE request_id=1;
    RAISE EXCEPTION 'Invalid status unexpectedly accepted';
  EXCEPTION WHEN check_violation THEN RAISE NOTICE 'OK: status enforced'; END;
END $$;
ROLLBACK;
