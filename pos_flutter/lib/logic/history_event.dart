import '../data/local/db.dart';

abstract class HistoryEvent {}

class LoadHistory extends HistoryEvent {}

class SearchHistory extends HistoryEvent {
  final String query;
  SearchHistory(this.query);
}

class SelectSale extends HistoryEvent {
  final String saleId;
  SelectSale(this.saleId);
}

class UpdateHistory extends HistoryEvent {
  final List<Sale> sales;
  UpdateHistory(this.sales);
}
