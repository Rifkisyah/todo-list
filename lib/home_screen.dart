import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _todoController = TextEditingController();
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  late bool isChecked = false;

  void _addTodoList(){
    final user = _auth.currentUser;
    if(user != null && _todoController.text.isNotEmpty){
      _firestore
        .collection('users')
        .doc(user.uid)
        .collection('to_do_list')
        .add({
          'to_do' : _todoController.text,
          'created_at' : Timestamp.now(),
          'is_checked' : isChecked
        });
        _todoController.clear();
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser!;
    return Scaffold(
      appBar: AppBar(
        title: Text('Todo List'),
        actions: [
          IconButton(
            onPressed: () => _auth.signOut(), 
            icon: Icon(Icons.logout)
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                      .collection('users')
                      .doc(user.uid)
                      .collection('to_do_list')
                      .snapshots(), 
              builder: (context, snapshot) {
                final data_list = snapshot.data!.docs;
                return ListView.builder(
                  itemCount: data_list.length,
                  itemBuilder: (context, index) {
                    final data = data_list[index];
                    return Card(
                      child: ListTile(
                        leading: Checkbox(
                          value: isChecked,
                          onChanged: (bool? value) {
                            setState(() {
                              isChecked = value!;
                              data.reference.update({
                                'is_checked' : isChecked
                              });
                            });
                          },
                          checkColor: Colors.white,
                          activeColor: Colors.grey,
                        ),
                        title: Text(data['to_do']),
                        trailing: IconButton(
                          onPressed: () => data.reference.delete(), 
                          icon: Icon(Icons.delete)
                        ),
                      ),
                    );
                  },
                );
              },
            ) 
          ),
          
          Padding(
            padding: EdgeInsets.all(20),

              child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: TextField(
                  controller: _todoController,
                  decoration: InputDecoration(
                    hintText: 'Masukan Keinginanmu...'
                  ),
                ),
                ),
                IconButton(
                  onPressed: _addTodoList, 
                  icon: Icon(Icons.send)
                )
              ],
            ),
            )
        ],
      ),
    );
  }
}