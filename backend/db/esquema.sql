-- Esquema de CuentaClara. Se puede ejecutar varias veces sin borrar datos.

CREATE TABLE IF NOT EXISTS usuarios (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nombre          VARCHAR(60)  NOT NULL,
  correo          VARCHAR(120) NOT NULL UNIQUE,
  contrasena_hash TEXT         NOT NULL, -- Nunca se guarda la contraseña original.
  creado_en       TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS pagos (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  usuario_id        UUID        NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
  concepto          VARCHAR(60) NOT NULL,
  categoria         VARCHAR(20) NOT NULL
    CHECK (categoria IN ('vivienda', 'servicios', 'transporte', 'educacion', 'otros')),
  monto             INTEGER     NOT NULL CHECK (monto > 0), -- Pesos colombianos.
  fecha_vencimiento DATE        NOT NULL,
  pagado            BOOLEAN     NOT NULL DEFAULT false,
  nota              VARCHAR(120) NOT NULL DEFAULT '',
  creado_en         TIMESTAMPTZ NOT NULL DEFAULT now(),
  actualizado_en    TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Casi todas las consultas filtran por usuario y ordenan por fecha.
CREATE INDEX IF NOT EXISTS idx_pagos_usuario_fecha
  ON pagos (usuario_id, fecha_vencimiento);

-- Límite mensual por categoría: uno por usuario y categoría.
CREATE TABLE IF NOT EXISTS presupuestos (
  usuario_id UUID        NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
  categoria  VARCHAR(20) NOT NULL
    CHECK (categoria IN ('vivienda', 'servicios', 'transporte', 'educacion', 'otros')),
  limite     INTEGER     NOT NULL CHECK (limite > 0),
  PRIMARY KEY (usuario_id, categoria)
);
