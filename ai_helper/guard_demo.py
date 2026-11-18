"""
Guard-check demo: shows the helper rejecting invented tables/columns.
Run from the dbt project folder (where target/manifest.json is):
  python ai_helper\\guard_demo.py
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import ai_doc_helper as h

facts = h.extract_facts("target")

# Pretend an AI wrote these. One is valid, one invents a table, one invents a column.
fake_ai_output = {
    "segment": "Customer segment: a text column of dim_customer.",
    "customer_id": "Unique ID of the customer, linked to `loyalty_card`.`points`.",
    "email": "Email address of the customer.",
}

clean, rejected = h.guard(fake_ai_output, "dim_customer", facts)

print("AI OUTPUT  :", fake_ai_output)
print()
print("KEPT       :", clean)
print("REJECTED   :", rejected)
