import os
import pandas as pd
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

# Data source configuration
data_source = {
    "marketing_promos": os.getenv("MARKETING_PROMOS"),
    "support_dispute": os.getenv("SUPPORT_DISPUTE"),
    "shifts_incentives": os.getenv("SHIFTS_INCENTIVES"),
    "restaurant_contracts": os.getenv("RESTAURANT_CONTRACTS")
}


def load_data(source_name):
    url = data_source[source_name]

    if not url:
        raise ValueError(f"Missing data source: {source_name}")

    url = url.split("/edit")[0] + "/export?format=csv&gid=0"

    return pd.read_csv(url, index_col=0)


marketing_promos_df = load_data("marketing_promos")
support_dispute_df = load_data("support_dispute")
shifts_incentives_df = load_data("shifts_incentives")
restaurant_contracts_df = load_data("restaurant_contracts")

print(restaurant_contracts_df.head())