"""Rebuild a local SQLite database and export SQL reports; Python standard library only."""
import csv
import datetime as dt
import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parent
DB = ROOT / "output" / "loan_risk.sqlite"
INTEGER = {"Age", "Experience", "LoanDuration", "NumberOfDependents", "NumberOfOpenCreditLines", "NumberOfCreditInquiries", "BankruptcyHistory", "PreviousLoanDefaults", "PaymentHistory", "LengthOfCreditHistory", "JobTenure", "LoanApproved"}
TEXT = {"ApplicationDate", "EmploymentStatus", "EducationLevel", "MaritalStatus", "HomeOwnershipStatus", "LoanPurpose"}
EXPECTED = ["ApplicationDate", "Age", "AnnualIncome", "CreditScore", "EmploymentStatus", "EducationLevel", "Experience", "LoanAmount", "LoanDuration", "MaritalStatus", "NumberOfDependents", "HomeOwnershipStatus", "MonthlyDebtPayments", "CreditCardUtilizationRate", "NumberOfOpenCreditLines", "NumberOfCreditInquiries", "DebtToIncomeRatio", "BankruptcyHistory", "LoanPurpose", "PreviousLoanDefaults", "PaymentHistory", "LengthOfCreditHistory", "SavingsAccountBalance", "CheckingAccountBalance", "TotalAssets", "TotalLiabilities", "MonthlyIncome", "UtilityBillsPaymentHistory", "JobTenure", "NetWorth", "BaseInterestRate", "InterestRate", "MonthlyLoanPayment", "TotalDebtToIncomeRatio", "LoanApproved", "RiskScore"]

def main():
    DB.parent.mkdir(exist_ok=True)
    # Rebuild only the project-owned database, preserving the original CSV and notebook.
    with sqlite3.connect(DB) as con, (ROOT / "Loan.csv").open(encoding="utf-8-sig", newline="") as source:
        reader = csv.DictReader(source)
        if reader.fieldnames != EXPECTED:
            raise ValueError("CSV columns differ from the expected schema")
        con.execute("DROP VIEW IF EXISTS vw_applications")
        con.execute("DROP TABLE IF EXISTS raw_loans")
        columns = [f'"{c}" ' + ("TEXT" if c in TEXT else "INTEGER" if c in INTEGER else "REAL") + " NOT NULL" for c in EXPECTED]
        con.execute('CREATE TABLE raw_loans (application_id INTEGER PRIMARY KEY, ' + ', '.join(columns) + ')')
        placeholders = ','.join('?' for _ in range(len(EXPECTED) + 1))
        batch = []
        for row_number, row in enumerate(reader, start=2):
            try:
                values = []
                for name in EXPECTED:
                    value = row[name].strip()
                    if not value:
                        raise ValueError(f"{name} is empty")
                    if name == "ApplicationDate":
                        dt.date.fromisoformat(value)
                    values.append(value if name in TEXT else int(value) if name in INTEGER else float(value))
                batch.append((row_number - 1, *values))
            except (TypeError, ValueError) as exc:
                raise ValueError(f"Invalid CSV row {row_number}: {exc}") from exc
        con.executemany(f'INSERT INTO raw_loans VALUES ({placeholders})', batch)
        con.executescript((ROOT / 'sql' / '01_views.sql').read_text(encoding='utf-8'))
        for report in sorted((ROOT / 'sql' / 'reports').glob('*.sql')):
            cursor = con.execute(report.read_text(encoding='utf-8'))
            destination = ROOT / 'output' / (report.stem + '.csv')
            with destination.open('w', encoding='utf-8-sig', newline='') as out:
                writer = csv.writer(out)
                writer.writerow([column[0] for column in cursor.description])
                writer.writerows(cursor)
            print(f'Exported {destination.relative_to(ROOT)}')
        print(f'Loaded {len(batch):,} applications into {DB.relative_to(ROOT)}')

if __name__ == '__main__':
    main()
