import '../data/local/db.dart';

enum HistoryStatus { initial, loading, loaded, failure }

class HistoryState {
  final HistoryStatus status;
  final List<Sale> sales;
  final Sale? selectedSale;
  final List<SaleItem> selectedSaleItems;
  final String query;
  final String? error;

  HistoryState({
    this.status = HistoryStatus.initial,
    this.sales = const [],
    this.selectedSale,
    this.selectedSaleItems = const [],
    this.query = '',
    this.error,
  });

  HistoryState copyWith({
    HistoryStatus? status,
    List<Sale>? sales,
    Sale? selectedSale,
    List<SaleItem>? selectedSaleItems,
    String? query,
    String? error,
  }) {
    return HistoryState(
      status: status ?? this.status,
      sales: sales ?? this.sales,
      selectedSale: selectedSale ?? this.selectedSale,
      selectedSaleItems: selectedSaleItems ?? this.selectedSaleItems,
      query: query ?? this.query,
      error: error ?? this.error,
    );
  }
}
