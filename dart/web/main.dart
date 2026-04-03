import 'dart:convert';
import 'dart:html';

class Order {
  String item;
  String itemName;
  double price;
  String currency;
  int quantity;

  Order(this.item, this.itemName, this.price, this.currency, this.quantity);

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      json['Item'],
      json['ItemName'],
      json['Price'].toDouble(),
      json['Currency'],
      json['Quantity'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Item': item,
      'ItemName': itemName,
      'Price': price,
      'Currency': currency,
      'Quantity': quantity,
    };
  }
}

List<Order> orders = [];

String jsonString = '''
[
 {"Item":"A1000","ItemName":"Iphone 15","Price":1200,"Currency":"USD","Quantity":1},
 {"Item":"A1001","ItemName":"Iphone 16","Price":1500,"Currency":"USD","Quantity":1}
]
''';

void main() {
  loadData();

  querySelector('#addBtn')!.onClick.listen((_) {
    addOrder();
  });

  querySelector('#search')!.onInput.listen((e) {
    search((e.target as InputElement).value!);
  });
}

void loadData() {
  List data = jsonDecode(jsonString);
  orders = data.map((e) => Order.fromJson(e)).toList();
  renderTable(orders);
}

void renderTable(List<Order> list) {
  final tbody = querySelector('#tableBody')!;
  tbody.children.clear();

  for (int i = 0; i < list.length; i++) {
    final o = list[i];

    final row = TableRowElement();

    row.children.addAll([
      TableCellElement()..text = o.item,
      TableCellElement()..text = o.itemName,
      TableCellElement()..text = o.quantity.toString(),
      TableCellElement()..text = o.price.toString(),
      TableCellElement()..text = o.currency,
      TableCellElement()
        ..append(ButtonElement()
          ..text = "Delete"
          ..onClick.listen((_) {
            orders.remove(o);
            renderTable(orders);
          }))
    ]);

    tbody.children.add(row);
  }
}

void addOrder() {
  String item = (querySelector('#item') as InputElement).value!;
  String name = (querySelector('#itemName') as InputElement).value!;
  String price = (querySelector('#price') as InputElement).value!;
  String quantity = (querySelector('#quantity') as InputElement).value!;

  if (item.isEmpty || name.isEmpty || price.isEmpty || quantity.isEmpty) return;

  orders.add(Order(
    item,
    name,
    double.parse(price),
    "USD",
    int.parse(quantity),
  ));

  renderTable(orders);

  jsonString = jsonEncode(orders.map((e) => e.toJson()).toList());

  (querySelector('#item') as InputElement).value = '';
  (querySelector('#itemName') as InputElement).value = '';
  (querySelector('#price') as InputElement).value = '';
  (querySelector('#quantity') as InputElement).value = '';
}

void search(String keyword) {
  var filtered = orders.where((o) =>
      o.itemName.toLowerCase().contains(keyword.toLowerCase())).toList();

  renderTable(filtered);
}