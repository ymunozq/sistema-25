# Ficha técnica del sistema (evidencia E1)

| Dato | Respuesta |
|---|---|
| Número y nombre del sistema | Sistema 25: Guía turística de Los Ríos (base `guia_turistica`) |
| Propósito | Reunir atractivos, rutas, guías, establecimientos y eventos de la provincia, y registrar reservas de tours, reseñas y favoritos. Usa datos ficticios |
| Usuarios típicos | Turistas (consultan, reservan y opinan), guías (conducen tours) y administradores (gestionan el contenido) |
| SGBD principal | PostgreSQL 18.7, en Windows 10 |
| SGBD secundario | SQL Server 2025 (17.0.5065.9), en Ubuntu 26.04.1 |
| Justificación por modelo de datos | Relacional en ambos: hay 19 tablas con 23 claves foráneas, y una reserva solo tiene sentido si existen su usuario y su ruta. El motor garantiza esas relaciones y los CHECK |
| Justificación por arquitectura (centralizada o distribuida) | Centralizada: el volumen es de una provincia (13 624 filas de prueba) y cabe en un servidor, con transacciones ACID y sin coordinar nodos. SQL Server es una instancia aparte, no una réplica |
| CAP y PACELC (solo si uno es distribuido) | No aplica: ninguno está distribuido ni replicado, así que no hay particiones entre nodos |

| MV | IP | SGBD | Puerto | Quién debe conectarse |
|---|---|---|---|---|
| VM2-Windows10-PostgreSQL | 192.168.56.102 | PostgreSQL 18.7 | 5432 | `guia_s4`, desde Ubuntu y desde el anfitrión (192.168.56.1) |
| VM1-Ubuntu-SQLServer | 192.168.56.101 | SQL Server 2025 | 1433 | El administrador, con `sqlcmd` desde la propia MV |
