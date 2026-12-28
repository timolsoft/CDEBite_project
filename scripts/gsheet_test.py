import json
import sys

import boto3
import gspread

SCOPES = [
    "https://www.googleapis.com/auth/spreadsheets.readonly",
    "https://www.googleapis.com/auth/drive.readonly",
]


def get_param(ssm, env: str, name: str, decrypt: bool = False) -> str:
    """Read /cdebite/<env>/gsheet/<name> from SSM Parameter Store."""
    resp = ssm.get_parameter(Name=f"/cdebite/{env}/gsheet/{name}", WithDecryption=decrypt)
    return resp["Parameter"]["Value"]


def main(env: str) -> None:
    ssm = boto3.client("ssm", region_name="eu-west-2")

    creds = json.loads(get_param(ssm, env, "service_account_json", decrypt=True))
    folder_id = get_param(ssm, env, "folder_id")

    gc = gspread.service_account_from_dict(creds, scopes=SCOPES)

    files = gc.list_spreadsheet_files(folder_id=folder_id)
    print(f"Found {len(files)} spreadsheet(s) in the folder")
    for f in files:
        sh = gc.open_by_key(f["id"])
        tabs = [(ws.title, ws.row_count) for ws in sh.worksheets()]
        print(f"  {f['name']} -> {tabs}")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "dev")