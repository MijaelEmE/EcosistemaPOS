# Specification: pos-payments-and-sharing (UI Delta)

## 3. PDF Receipt Spec

### Requirement: Receipt Visual Layout
The `ReceiptService` MUST generate a minimalist PDF (A4 or 80mm width) with the following structure:

- **Header**:
    - Business Logo (centered, optional)
    - Business Name (Large, Bold)
    - Date and Time
    - Ticket ID / Sale Number
- **Items Table**:
    - Columns: [Item Name] [Qty] [Price] [Subtotal]
    - Alignment: Name (Left), others (Right).
- **Totals Section**:
    - **Total**: Big and Bold.
- **Payment Breakdown**:
    - List of payments: [Method Name] - [Amount]
- **Footer**:
    - "Gracias por su compra" (Centered)

#### Scenario: PDF Generation
- GIVEN a confirmed sale with 3 items and 2 payment methods
- WHEN the user requests the receipt
- THEN the system MUST produce a PDF file containing all items, the total, and the breakdown of how it was paid.

---

## 4. Share Flow Spec

### Requirement: Native File Sharing
The system MUST allow sharing the generated PDF receipt using the device's native sharing dialog via `share_plus`.

#### Logic Flow:
1. User taps "Compartir Comprobante".
2. System triggers `ReceiptService` to generate the PDF.
3. System saves the PDF to a temporary directory.
4. System calls `Share.shareXFiles` with the temporary file.

#### Scenario: Sharing to WhatsApp
- GIVEN a generated PDF receipt
- WHEN the user taps "Compartir" and selects WhatsApp
- THEN the PDF file MUST be attached to the message.
- AND the temporary file SHOULD be cleaned up after the sharing session ends (or on next app start).
