-- DB2: ventas_replica
CREATE TABLE IF NOT EXISTS public.boletos (
  id           BIGINT PRIMARY KEY,
  folio        TEXT NOT NULL UNIQUE,
  pasajero     TEXT NOT NULL,
  origen       TEXT NOT NULL,
  destino      TEXT NOT NULL,
  precio_mxn   NUMERIC(12,2) NOT NULL,
  created_at   TIMESTAMPTZ NOT NULL
);
