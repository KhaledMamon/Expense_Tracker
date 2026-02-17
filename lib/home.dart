import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:expense_tracker/sqlite.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  DateTime? selectedDate;

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime(2030),
    );

    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  DateTime now = DateTime.now();
  String nowDate = DateFormat('EEEE, d MMM, yyyy').format(DateTime.now());
  List<String> months = ["Apr", "May", "Jun", "Jul", "Aug", "Sep"];
  int _currentMonth = 0;

  double _currentMoney = 0.0;

  String? selectedValue;
  List<String> myCatego = ['Food', 'Drinks', 'Transportation', 'Entertainment'];

  Sqliteme sqlite = Sqliteme();
  TextEditingController name = TextEditingController();
  TextEditingController cost = TextEditingController();

  Future<List<Map>> readData() async {
    List<Map> list = await sqlite.readData('''SELECT * FROM orders''');
    _updateTotalMoney(list);
    return list;
  }

  void _updateTotalMoney(List<Map> expenses) {
    double total = 0.0;
    for (var expense in expenses) {
      setState(() {
        total += double.tryParse(expense['cost'].toString()) ?? 0.0;
      });
    }
    _currentMoney = total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      endDrawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color.fromRGBO(75, 195, 85, 1)),
              child: Text(
                'Drawer Header',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.account_circle),
              title: const Text('Profile'),
              onTap: () {
                // Handle the tap event
              },
            ),
          ],
        ),
      ),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 255, 255, 255),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "My Expenses",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(nowDate, style: TextStyle(fontSize: 13, color: Colors.grey)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF4CAF50),
        onPressed: () {
          _addExpense(context);
        },
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,

      body: SafeArea(
        child: Column(
          children: [
            Column(
              children: [
                Center(
                  child: Text(
                    '$_currentMoney',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4CAF50),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 35,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: months.length,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    itemBuilder: (context, index) {
                      bool isSelected = (_currentMonth == index);
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF4CAF50)
                              : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: TextButton(
                          onPressed: () {
                            // print(index);
                            setState(() => _currentMonth = index);
                          },
                          child: Text(
                            months[index],
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildExpensesList(),
          ],
        ),
      ),
    );
  }

  Widget _buildExpensesList() {
    return Expanded(
      child: FutureBuilder(
        future: readData(),
        builder: (context, snapshot) {
          // if (snapshot.connectionState == ConnectionState.waiting) {
          //   return const Center(child: CircularProgressIndicator());
          // }
          if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                var order = snapshot.data![index];
                return Card(
                  child: ListTile(
                    title: Text(order['name']),
                    subtitle: Text(order['cost']),
                    trailing: IconButton(
                      icon: Icon(Icons.delete),
                      onPressed: () async {
                        setState(() {
                          _currentMoney -=
                              double.tryParse(order['cost'].toString()) ?? 0.0;
                        });
                        await sqlite.deleteData(
                          '''DELETE FROM orders WHERE id = ${order['id']}''',
                        );
                        setState(() {});
                      },
                    ),
                  ),
                );
              },
            );
          } else {
            return _buildEmptyState();
          }
        },
      ),
    );
  }

  void _addExpense(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _buildTextField("Title", "What did you spend on?", name),
              _buildTextField("Amount", "0.00", cost, isNumber: true),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      "Category",
                      textAlign: TextAlign.left,
                      style: const TextStyle(fontSize: 15),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        hint: Text(
                          "Select Category",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                        ),
                        value: selectedValue,
                        items: myCatego.map((String val) {
                          return DropdownMenuItem<String>(
                            value: val,
                            child: Text(val),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            selectedValue = newValue;
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      "Date",
                      textAlign: TextAlign.left,
                      style: const TextStyle(fontSize: 15),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _selectDate(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      height: 50,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            selectedDate == null
                                ? "Select Date"
                                : DateFormat(
                                    'EEEE d MMMM',
                                  ).format(selectedDate!),
                            style: TextStyle(
                              color: selectedDate == null
                                  ? Colors.grey
                                  : Colors.black,
                              fontSize: 14,
                            ),
                          ),
                          Icon(
                            Icons.calendar_today,
                            color: Colors.grey,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  double costAmount = double.tryParse(cost.text) ?? 0.0;
                  int result = await sqlite.insertData('''
                  INSERT INTO orders (name, cost) VALUES ("${name.text}", "${cost.text}")
                  ''');
                  if (result > 0) {
                    setState(() {
                      _currentMoney += costAmount;
                    });
                    name.clear();
                    cost.clear();
                    selectedValue = null;
                    selectedDate = null;
                    Navigator.pop(context);
                    setState(() {});
                  }
                },
                child: const Text(
                  "Add",
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
              const SizedBox(height: 15),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Center(
                  child: Text("Cancel", style: TextStyle(color: Colors.grey)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    String hint,
    TextEditingController control, {
    bool isNumber = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            label,
            textAlign: TextAlign.left,
            style: const TextStyle(fontSize: 15),
          ),
        ),

        TextFormField(
          controller: control,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 15),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.green.shade50,
            child: const Text(
              "??",
              style: TextStyle(fontSize: 30, color: Color(0xFF4CAF50)),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "You don't have any expense at the moment.",
            style: TextStyle(color: Colors.grey),
          ),
          const Text(
            "Try clicking the button above,\nor click here to create a new one.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
