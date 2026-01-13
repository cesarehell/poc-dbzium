-- DB1: ventas
CREATE TABLE IF NOT EXISTS public.boletos (
  id           BIGSERIAL PRIMARY KEY,
  folio        TEXT NOT NULL UNIQUE,
  pasajero     TEXT NOT NULL,
  origen       TEXT NOT NULL,
  destino      TEXT NOT NULL,
  precio_mxn   NUMERIC(12,2) NOT NULL,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Para el caso 2: data histórica (100 rows)
DO $$
DECLARE
  i INT;
BEGIN
  FOR i IN 1..100 LOOP
    INSERT INTO public.boletos (folio, pasajero, origen, destino, precio_mxn)
    VALUES (
      'FOL-' || lpad(i::text, 5, '0'),
      'Pasajero ' || i,
      'CDMX',
      'GDL',
      399.00 + i
    )
    ON CONFLICT (folio) DO NOTHING;
  END LOOP;
END $$;
