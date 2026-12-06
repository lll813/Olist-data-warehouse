import os

SECRET_KEY = os.environ.get("SUPERSET_SECRET_KEY", "change-me-in-production")

SQLALCHEMY_DATABASE_URI = "sqlite:////home/atguigu/superset/superset.db"

ROW_LIMIT = 5000

BABEL_DEFAULT_LOCALE = "zh"
LANGUAGES = {
    "zh": {"flag": "cn", "name": "Chinese"},
    "en": {"flag": "us", "name": "English"},
}
