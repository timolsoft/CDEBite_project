import sys

import boto3
from dotenv import dotenv_values

PORT = "6543"   # Supabase transaction pooler


def main(env_name, env_file):
    env = dotenv_values(env_file)

    # Stop early if any key is missing from the .env file
    required = ["host", "database_name", "username", "password"]
    missing = [key for key in required if not env.get(key)]
    if missing:
        sys.exit(f"Missing in {env_file}: {', '.join(missing)}")

    params = {
        "host":     (env["host"],          "String"),
        "port":     (PORT,                 "String"),
        "database": (env["database_name"], "String"),
        "username": (env["username"],      "String"),
        "password": (env["password"],      "SecureString"),
    }

    ssm = boto3.client("ssm", region_name="eu-west-2")
    for name, (value, kind) in params.items():
        path = f"/cdebite/{env_name}/source_db/{name}"
        ssm.put_parameter(Name=path, Value=value.strip(), Type=kind, Overwrite=True)
        print(f"saved {path}  ({kind})")


if __name__ == "__main__":
    env_name = sys.argv[1] if len(sys.argv) > 1 else "dev"
    env_file = sys.argv[2] if len(sys.argv) > 2 else ".env"
    main(env_name, env_file)