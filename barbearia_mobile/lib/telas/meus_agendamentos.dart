import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class MeusAgendamentosScreen extends StatefulWidget {
  final int idCliente; // <--- Recebe o ID do cliente logado

  const MeusAgendamentosScreen({super.key, required this.idCliente});

  @override
  _MeusAgendamentosScreenState createState() => _MeusAgendamentosScreenState();
}

class _MeusAgendamentosScreenState extends State<MeusAgendamentosScreen> {
  List<dynamic> agendamentos = [];
  bool carregando = true;

  @override
  void initState() {
    super.initState();
    _buscarAgendamentos();
  }

  Future<void> _buscarAgendamentos() async {
    try {
      // Utiliza o idCliente recebido dinamicamente da tela anterior
      final response = await http.get(
        Uri.parse('http://localhost/TCC/projeto_web/api/get_agendamentos.php?id_cliente=${widget.idCliente}'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'sucesso') {
          setState(() {
            agendamentos = data['dados'];
            carregando = false;
          });
        }
      }
    } catch (e) {
      setState(() {
        carregando = false;
      });
      print("Erro ao carregar agendamentos: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus Agendamentos'),
      ),
      body: carregando
          ? const Center(child: CircularProgressIndicator())
          : agendamentos.isEmpty
              ? const Center(
                  child: Text(
                    'Você ainda não possui agendamentos.',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  itemCount: agendamentos.length,
                  itemBuilder: (context, index) {
                    final agendamento = agendamentos[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Profissional: ${agendamento['nome_funcionario']}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Chip(
                                  label: Text(
                                    agendamento['status'] ?? 'Agendado',
                                    style: const TextStyle(color: Colors.white, fontSize: 12),
                                  ),
                                  backgroundColor: Colors.green,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                                const SizedBox(width: 8),
                                Text(
                                  'Data e Hora: ${agendamento['data_hora']}',
                                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}