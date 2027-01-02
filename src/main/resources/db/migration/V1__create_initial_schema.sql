CREATE TABLE court(
    id      BIGSERIAL PRIMARY KEY,
    name    VARCHAR(50) NOT NULL UNIQUE,
    active  BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE pricing_rule(
    id          BIGSERIAL PRIMARY KEY,
    start_hour  SMALLINT NOT NULL CHECK (start_hour BETWEEN 0 AND 23),
    end_hour    SMALLINT NOT NULL CHECK (end_hour BETWEEN 1 AND 24),
    rate_cents  INTEGER NOT NULL CHECK (rate_cents > 0),
    CHECK (start_hour < end_hour)
);

CREATE TABLE app_user(
    id          BIGSERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    email       VARCHAR(255) NOT NULL UNIQUE,
    role        VARCHAR(20) NOT NULL DEFAULT 'RENTER' CHECK(role IN ('RENTER', 'MANAGER')),
    created_at  TIMESTAMP   NOT NULL DEFAULT now()
);

CREATE TABLE booking(
    id          BIGSERIAL PRIMARY KEY,
    court_id    BIGINT NOT NULL REFERENCES court(id),
    user_id     BIGINT NOT NULL REFERENCES app_user(id),
    start_time  TIMESTAMP NOT NULL,
    end_time    TIMESTAMP NOT NULL,
    status      VARCHAR(20) NOT NULL DEFAULT 'BOOKED' CHECK (status IN ('BOOKED', 'CANCELLED')),
    price_cents INTEGER NOT NULL CHECK (price_cents >= 0),
    created_at  TIMESTAMP NOT NULL DEFAULT now(),
    CHECK (start_time = date_trunc('hour', start_time)),
    CHECK (end_time = start_time + INTERVAL '1 hour')
);

CREATE UNIQUE INDEX one_active_booking_per_slot
    ON booking (court_id, start_time)
    WHERE status = 'BOOKED';

   INSERT INTO court (name) VALUES ('Court 1'), ('Court 2');
   INSERT INTO pricing_rule (start_hour, end_hour, rate_cents) VALUES (7,21,24000), (21, 23, 20000);