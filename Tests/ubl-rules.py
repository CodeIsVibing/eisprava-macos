# Checks a subset of EN 16931 business rules (UBL binding) that apply to a paušalac's documents.
import sys, xml.etree.ElementTree as ET
ns = {"cac": "urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2",
      "cbc": "urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2"}
for path in sys.argv[1:]:
    r = ET.parse(path).getroot(); bad = []
    f = lambda x: float(r.findtext(x, namespaces=ns) or 0)
    credit = r.tag.endswith("CreditNote")
    lines = r.findall("cac:CreditNoteLine" if credit else "cac:InvoiceLine", ns)
    tot = "cac:LegalMonetaryTotal/cbc:"
    sumlines = round(sum(float(l.findtext("cbc:LineExtensionAmount", namespaces=ns)) for l in lines), 2)
    if round(f(tot + "LineExtensionAmount"), 2) != sumlines: bad.append("BR-CO-10 line sum")
    if round(f(tot + "TaxExclusiveAmount") - (f(tot + "LineExtensionAmount") - f(tot + "AllowanceTotalAmount") + f(tot + "ChargeTotalAmount")), 2): bad.append("BR-CO-13")
    if round(f(tot + "TaxInclusiveAmount") - f(tot + "TaxExclusiveAmount") - f("cac:TaxTotal/cbc:TaxAmount"), 2): bad.append("BR-CO-15")
    if round(f(tot + "PayableAmount") - (f(tot + "TaxInclusiveAmount") - f(tot + "PrepaidAmount") + f(tot + "PayableRoundingAmount")), 2): bad.append("BR-CO-16")
    if round(f("cac:TaxTotal/cac:TaxSubtotal/cbc:TaxableAmount") - f(tot + "TaxExclusiveAmount"), 2): bad.append("BR-CO-? taxable = tax exclusive")
    due = r.find("cbc:DueDate", ns) is not None or r.find("cac:PaymentMeans/cbc:PaymentDueDate", ns) is not None or r.find("cac:PaymentTerms", ns) is not None
    if f(tot + "PayableAmount") > 0 and not due: bad.append("BR-CO-25 no due date")
    for i, l in enumerate(lines, 1):
        q = float((l.find("cbc:CreditedQuantity", ns) if credit else l.find("cbc:InvoicedQuantity", ns)).text)
        price = float(l.findtext("cac:Price/cbc:PriceAmount", namespaces=ns))
        allow = sum(float(a.findtext("cbc:Amount", namespaces=ns)) for a in l.findall("cac:AllowanceCharge", ns))
        for a in l.findall("cac:AllowanceCharge", ns):
            if a.find("cbc:AllowanceChargeReason", ns) is None and a.find("cbc:AllowanceChargeReasonCode", ns) is None: bad.append(f"BR-42 line {i}")
        if round(q * price - allow, 2) != float(l.findtext("cbc:LineExtensionAmount", namespaces=ns)): bad.append(f"BR-CO? line {i} amount")
        if price < 0: bad.append(f"BR-27 line {i}")
    for e in r.iter():
        if len(e) == 0 and not (e.text or "").strip(): bad.append("empty " + e.tag.split("}")[1])
    if r.find("cac:AccountingCustomerParty/cac:Party/cac:PostalAddress/cac:Country/cbc:IdentificationCode", ns) is None: bad.append("BR-11")
    if r.findtext("cac:PaymentMeans/cbc:PaymentMeansCode", namespaces=ns) in ("30", "58") and r.find("cac:PaymentMeans/cac:PayeeFinancialAccount/cbc:ID", ns) is None: bad.append("BR-61")
    print(path.split("/")[-1], "OK" if not bad else bad)
