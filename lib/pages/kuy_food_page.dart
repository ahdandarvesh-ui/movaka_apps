import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class KuyFoodPage extends StatefulWidget {
  const KuyFoodPage({super.key});

  @override
  State<KuyFoodPage> createState() => _KuyFoodPageState();
}

class _KuyFoodPageState extends State<KuyFoodPage> {
  List<Map<String, dynamic>> foods = [];
  List<Map<String, dynamic>> cart = [];

  @override
  void initState() {
    super.initState();
    fetchFoods();
  }

  Future<void> fetchFoods() async {
    try {
      final snapshot = await FirebaseFirestore.instance.collection('makanan').get();
      setState(() {
        foods = snapshot.docs.map((doc) {
          final data = doc.data();
          return {
            "id": doc.id,
            "nm_makanan": data["nm_makanan"] ?? "",
            "image": data["image"] ?? "",
            "harga": data["harga"] ?? 0,
          };
        }).toList();
      });
    } catch (e) {
      setState(() {
        foods = [];
      });
    }
  }

  void addToCart(Map<String, dynamic> food) {
    setState(() {
      cart.add(food);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${food["nm_makanan"]} ditambahkan ke keranjang!'))
    );
  }

  void showCart() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Keranjang', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              if (cart.isEmpty)
                const Text('Keranjang kosong', style: TextStyle(fontSize: 16))
              else
                ...cart.map((food) => ListTile(
                  leading: CircleAvatar(
                    backgroundImage: NetworkImage(food['image']),
                  ),
                  title: Text(food['nm_makanan']),
                  subtitle: Text('Rp ${food['harga']}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      setState(() {
                        cart.remove(food);
                      });
                      Navigator.pop(context);
                      showCart();
                    },
                  ),
                )),
              const SizedBox(height: 10),
              if (cart.isNotEmpty)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total: Rp ${cart.fold<int>(0, (sum, item) => sum + (item['harga'] as int))}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        // Checkout logic here
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Checkout berhasil!'))
                        );
                        setState(() {
                          cart.clear();
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Checkout'),
                    ),
                  ],
                ),
            ],
          ),
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KuyFood'),
        backgroundColor: Colors.red[400],
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: showCart,
              ),
              if (cart.isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.yellow[700],
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${cart.length}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: foods.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: foods.length,
              itemBuilder: (context, idx) {
                final food = foods[idx];
                return Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  elevation: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                        child: Image.network(
                          food['image'],
                          height: 110,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              food['nm_makanan'],
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Rp ${food['harga']}',
                              style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton.icon(
                              onPressed: () => addToCart(food),
                              icon: const Icon(Icons.add_shopping_cart),
                              label: const Text('Cart'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red[400],
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                minimumSize: const Size(double.infinity, 36),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}