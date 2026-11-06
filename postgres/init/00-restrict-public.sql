-- By default every role may connect to the maintenance database.
-- Project users must reach only their own database.
REVOKE CONNECT ON DATABASE postgres FROM PUBLIC;
