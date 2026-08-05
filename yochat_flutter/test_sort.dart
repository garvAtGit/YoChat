void main() {
  final a = DateTime.now().subtract(Duration(days: 1)); // Older
  final b = DateTime.now(); // Newer

  final list = [{'time': a, 'name': 'old'}, {'time': b, 'name': 'new'}];
  
  // My logic from earlier: docs.sort((a, b) => (b['time'] as DateTime).compareTo(a['time'] as DateTime));
  list.sort((a, b) => (b['time'] as DateTime).compareTo(a['time'] as DateTime));
  
  print("Index 0 (should be newest): ${list[0]['name']}");
  print("Index 1 (should be old): ${list[1]['name']}");
}
