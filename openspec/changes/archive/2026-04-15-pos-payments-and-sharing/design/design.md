# Design: pos-payments-and-sharing

## Technical Approach

Vamos a implementar un sistema de pagos divididos (split payments) y generación de comprobantes PDF con capacidades de compartido nativo. Esto requiere una refactorización de cómo manejamos los `PaymentMethod` para que sean dinámicos y persistentes, una actualización del `SaleBloc` para acumular pagos, y nuevos servicios de impresión y compartido.

## Architecture Decisions

### Decision: Dynamic Payment Methods
**Choice**: Refactorizar `PaymentMethod` de `enum` a `class` con persistencia en Drift.
**Rationale**: Necesitamos soportar tipos de pago personalizados desde el backend sin recompilar la app. El backend proveerá la lista oficial.

### Decision: Cash Overpayment Logic
**Choice**: Solo el método "Efectivo" permite ingresar un monto mayor al saldo pendiente, generando un "vuelto" (change). Otros métodos se limitan al `remaining_amount`.
**Rationale**: Es la convención estándar en POS. Evita errores de carga en tarjetas/transferencias donde el monto debe ser exacto.

### Decision: PDF Layout Engine
**Choice**: Usar el paquete `pdf` con un sistema de widgets similar a Flutter.
**Rationale**: Facilita el mantenimiento y permite generar layouts vectoriales precisos para térmicas de 80mm y hojas A4 standard.

---

## Data Flow

1. **Sync de Métodos**: `Backend API` -> `PaymentMethodRepository` -> `Drift DB` -> `Sale UI`.
2. **Checkout Flow**: `SaleBloc` inicia checkout -> Usuario agrega N pagos -> `SaleBloc` valida total -> Confirmación -> `PDFService` genera binario -> `ShareService` dispara diálogo nativo.

---

## File Changes

### Backend (Go)
| File | Action | Description |
|------|--------|-------------|
| `backend/internal/infrastructure/api/handlers.go` | Modify | Agregar `GetPaymentMethodsHandler`. |
| `backend/internal/infrastructure/api/router.go` | Modify | Registrar ruta `/api/v1/payment-methods`. |

### Flutter (Dart)
| File | Action | Description |
|------|--------|-------------|
| `pos_flutter/pubspec.yaml` | Modify | Agregar `pdf`, `printing`, `share_plus`, `path_provider`. |
| `pos_flutter/lib/data/local/db.dart` | Modify | Nueva tabla `PaymentMethods` y migración v4. |
| `pos_flutter/lib/logic/models/payment_method.dart` | Modify | Cambio de `enum` a `class`. |
| `pos_flutter/lib/data/repository/payment_method_repository.dart` | Create | Gestión de métodos de pago (local + sync). |
| `pos_flutter/lib/core/services/pdf_service.dart` | Create | Generación de layouts Thermal/Standard. |
| `pos_flutter/lib/core/services/share_service.dart` | Create | Integración con `share_plus` y `printing`. |
| `pos_flutter/lib/ui/features/checkout/amount_entry_dialog.dart` | Create | Teclado numérico para ingresar monto por método. |
| `pos_flutter/lib/ui/features/checkout/payment_list.dart` | Create | Visualización de pagos acumulados y saldos. |

---

## Interfaces / Contracts

### PaymentMethod Model (Dart)
```dart
class PaymentMethod {
  final String id;
  final String name;
  final String? icon;
  final bool isDefault;

  PaymentMethod({
    required this.id,
    required this.name,
    this.icon,
    this.isDefault = false,
  });

  Map<String, dynamic> toJson() => ...;
  factory PaymentMethod.fromJson(Map<String, dynamic> json) => ...;
}
```

### PDFService Interface (Dart)
```dart
enum ReceiptMode { thermal, standard }

class PDFService {
  Future<Uint8List> generateReceipt({
    required Sale sale,
    required List<SaleItem> items,
    ReceiptMode mode = ReceiptMode.thermal,
  });
}
```

### ShareService Interface (Dart)
```dart
class ShareService {
  Future<void> shareFile(Uint8List data, String name);
  Future<void> printFile(Uint8List data, String name);
}
```

### PaymentMethod Endpoint (Go)
```go
// GET /api/v1/payment-methods
type PaymentMethod struct {
    ID        string `json:"id"`
    Name      string `json:"name"`
    Icon      string `json:"icon"`
    IsDefault bool   `json:"is_default"`
}
```

---

## Testing Strategy

| Layer | What to Test | Approach |
|-------|-------------|----------|
| Unit | `SaleBloc` payment accumulation | Test various split payment scenarios (cash overpayment, mixed methods). |
| Unit | `PaymentMethod` serialization | Ensure it correctly handles JSON from backend and Drift. |
| Integration | `PaymentMethodRepository` | Verify Drift persistence and caching. |
| Widget | `AmountEntryDialog` | Verify keypad input and validation. |
| Integration | `PDFService` | Verify PDF structure. |

## Migration / Rollout

- **Database**: Drift migration (v3 to v4) is required to add `payment_methods` table.
- **Backend**: New endpoint is non-breaking.

---

## Open Questions

- [ ] ¿El logo del negocio se descarga de una URL o se embebe como asset? (Sugerido: Asset por ahora, URL en futura iteración).
- [ ] ¿Soportamos propinas (tips) en esta etapa? (Fuera de scope por ahora).
