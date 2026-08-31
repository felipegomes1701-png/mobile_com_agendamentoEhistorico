import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'selecionar_profissional.dart'; // Importa a tela seguinte

class AgendamentoServicoTela extends StatefulWidget {
  final int idCliente; // <--- Variável que recebe o ID do cliente logado

  const AgendamentoServicoTela({super.key, required this.idCliente});

  @override
  _AgendamentoServicoTelaState createState() => _AgendamentoServicoTelaState();
}

class _AgendamentoServicoTelaState extends State<AgendamentoServicoTela> {
  List<dynamic> servicos = [];
  bool carregando = true;

  @override
  void initState() {
    super.initState();
    _buscarServicos();
  }

  Future<void> _buscarServicos() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost/TCC/projeto_web/api/get_servicos.php'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'sucesso') {
          setState(() {
            servicos = data['dados'];
            carregando = false;
          });
        }
      }
    } catch (e) {
      setState(() {
        carregando = false;
      });
      print("Erro ao carregar serviços: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escolha o Serviço'),
      ),
      body: carregando
          ? const Center(child: CircularProgressIndicator())
          : servicos.isEmpty
              ? const Center(child: Text('Nenhum serviço cadastrado.'))
              : ListView.builder(
                  itemCount: servicos.length,
                  itemBuilder: (context, index) {
                    final servico = servicos[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        title: Text(servico['descricao']),
                        subtitle: Text('Preço: R\$ ${servico['preco'].toStringAsFixed(2)}'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          // Repassa tanto o serviço quanto o idCliente para a próxima tela
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SelecionarProfissionalScreen(
                                servicoSelecionado: servico,
                                idCliente: widget.idCliente, // <--- Enviando o ID adiante
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}