# Archivo de ejemplo de configuración
# Copiar este archivo como 'config.py' y completar con tus credenciales

# Configuración de la base de datos
DB_CONFIG = {
    'host': 'MYSQL8002.site4now.net',  # O 'localhost' para desarrollo local
    'user': 'ac5f8d_piloto',            # Tu usuario de base de datos
    'password': 'TU_CONTRASEÑA_AQUI',   # Tu contraseña de base de datos
    'database': 'db_ac5f8d_piloto',     # Nombre de tu base de datos
    'port': 3306                         # Puerto de MySQL (por defecto 3306)
}

# Clave secreta de Flask
# IMPORTANTE: Cambiar esto en producción por una clave aleatoria y segura
SECRET_KEY = 'tu_clave_secreta_aqui_cambiar_en_produccion'
