import 'package:http/http.dart' as http;
import 'dart:io';
import 'dart:convert';

int? loggedInUserId;

void main() async {
  bool loggedIn = await login();
  if (!loggedIn) {
    print("Login failed. Exiting.");
    return;
  }

  while (true) {
    print("\n===== Menu =====");
    print("1. Show all expenses");
    print("2. Show today's expenses");
    print("3. search expense");
    print("4. add new expense");
    print("5. delete expense");
    print("6. Exit");
    stdout.write("Choose option: ");
    String? choice = stdin.readLineSync()?.trim();

    if (choice == '1') {
      await showExpenses();
    } else if (choice == '2') {
      await showTodayExpenses();
    } else if (choice == '3') {
      await searchExpense();
    } else if (choice == '4') {
      await addExpense();
    } else if (choice == '5') {
      await deleteExpense();
    } else if (choice == '6.') {
      print("Logging out. Good bye.");
      break;
    } else {
      print("Invalid choice.");
    }
  }
}

Future<bool> login() async {
  print("===== Login =====");
  stdout.write("Username: ");
  String? username = stdin.readLineSync()?.trim();
  stdout.write("Password: ");
  String? password = stdin.readLineSync()?.trim();
  if (username == null || password == null) {
    print("Incomplete input");
    return false;
  }

  final body = {"username": username, "password": password};
  final url = Uri.parse('http://localhost:3000/login');
  final response = await http.post(url, body: body);
  if (response.statusCode == 200) {
    final result = json.decode(response.body) as Map<String, dynamic>;
    print(result['message']);
    loggedInUserId = result['userId'];
    return true;
  } else {
    print("Error: Status code ${response.statusCode}");
    print("Response body: ${response.body}");
    return false;
  }
}

Future<void> showExpenses() async {
  if (loggedInUserId == null) {
    print("User not logged in.");
    return;
  }
  final url = Uri.parse(
    'http://localhost:3000/expense?user_id=$loggedInUserId',
  );
  final response = await http.get(url);
  if (response.statusCode != 200) {
    print('Failed to fetch expenses: ${response.body}');
    return;
  }
  final jsonResult = json.decode(response.body) as List;

  int total = 0;
  print("------------- My expenses ----------");
  for (var exp in jsonResult) {
    final dt = DateTime.parse(exp['date']);
    final dtLocal = dt.toLocal();
    print(
      "${exp['id']}. ${exp['item']} : ${exp['paid']}฿ @ ${dtLocal.toString()}",
    );
    total += exp['paid'] as int;
  }
  print("Total expenses = $total฿");
}

Future<void> showTodayExpenses() async {
  if (loggedInUserId == null) {
    print("User not logged in.");
    return;
  }
  final url = Uri.parse(
    'http://localhost:3000/expense/today?user_id=$loggedInUserId',
  );
  final response = await http.get(url);
  if (response.statusCode != 200) {
    print('Failed to fetch today\'s expenses: ${response.body}');
    return;
  }
  final jsonResult = json.decode(response.body) as List;

  int total = 0;
  print("------------- Today's expenses (2025-08-17) ----------");
  if (jsonResult.isEmpty) {
    print("No expenses for today.");
    return;
  }
  for (var exp in jsonResult) {
    final dt = DateTime.parse(exp['date']);
    final dtLocal = dt.toLocal();
    print(
      "${exp['id']}. ${exp['item']} : ${exp['paid']}฿ @ ${dtLocal.toString()}",
    );
    total += exp['paid'] as int;
  }
  print("Total today expenses = $total฿");
}

Future<void> searchExpense() async {
  if (loggedInUserId == null) {
    print("User not logged in.");
    return;
  }
  stdout.write("Enter search term: ");
  String? searchTerm = stdin.readLineSync()?.trim();
  if (searchTerm == null || searchTerm.isEmpty) {
    print("Search term cannot be empty.");
    return;
  }
  final url = Uri.parse(
    'http://localhost:3000/expense/search?user_id=$loggedInUserId&term=$searchTerm',
  );
  final response = await http.get(url);
  if (response.statusCode != 200) {
    print('Failed to search expenses: ${response.body}');
    return;
  }
  final jsonResult = json.decode(response.body) as List;

  if (jsonResult.isEmpty) {
    print("No expenses found matching '$searchTerm'.");
    return;
  }

  int total = 0;
  print("------------- Search results for '$searchTerm' ----------");
  for (var exp in jsonResult) {
    final dt = DateTime.parse(exp['date']);
    final dtLocal = dt.toLocal();
    print(
      "${exp['id']}. ${exp['item']} : ${exp['paid']}฿ @ ${dtLocal.toString()}",
    );
    total += exp['paid'] as int;
  }
  print("Total matching expenses = $total฿");
}

Future<void> addExpense() async {
  if (loggedInUserId == null) {
    print("User not logged in.");
    return;
  }
  stdout.write("Enter item name: ");
  String? item = stdin.readLineSync()?.trim();
  stdout.write("Enter amount paid: ");
  String? paidStr = stdin.readLineSync()?.trim();
  int? paid = int.tryParse(paidStr ?? '');
  if (item == null || item.isEmpty || paid == null) {
    print("Invalid input.");
    return;
  }
  final body = {
    "user_id": loggedInUserId.toString(),
    "item": item,
    "paid": paid.toString(),
  };
  final url = Uri.parse('http://localhost:3000/expense');
  final response = await http.post(url, body: body);
  if (response.statusCode == 201) {
    print("Expense added successfully.");
  } else {
    print("Failed to add expense: ${response.body}");
  }
}

Future<void> deleteExpense() async {
  if (loggedInUserId == null) {
    print("User not logged in.");
    return;
  }
  stdout.write("Enter expense ID to delete: ");
  String? idStr = stdin.readLineSync()?.trim();
  int? id = int.tryParse(idStr ?? '');
  if (id == null) {
    print("Invalid ID.");
    return;
  }
  final url = Uri.parse(
    'http://localhost:3000/expense/$id?user_id=$loggedInUserId',
  );
  final response = await http.delete(url);
  if (response.statusCode == 200) {
    print("Expense deleted successfully.");
  } else {
    print("Failed to delete expense: ${response.body}");
  }
}