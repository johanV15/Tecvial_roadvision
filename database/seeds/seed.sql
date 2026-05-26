-- Tecvial Roadvision — Datos de prueba
-- Usuario de prueba: admin@tecvial.com / admin123

INSERT INTO users (email, hashed_password, full_name, role)
VALUES (
    'admin@tecvial.com',
    -- Hash de 'admin123' con bcrypt
    '$2b$12$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lW',
    'Admin Tecvial',
    'admin'
) ON CONFLICT (email) DO NOTHING;
