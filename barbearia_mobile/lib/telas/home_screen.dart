import 'package:flutter/material.dart';
import 'agendamento_servico.dart';
import 'meus_agendamentos.dart';

class HomeScreen extends StatelessWidget {
  final int idCliente;

  const HomeScreen({super.key, required this.idCliente});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Barbearia - Início'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              onPressed: () {
                // Passa o idCliente para a tela de novo agendamento também
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AgendamentoServicoTela(idCliente: idCliente),
                  ),
                );
              },
              icon: const Icon(Icons.cut),
              label: const Text('Novo Agendamento', style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MeusAgendamentosScreen(idCliente: idCliente),
                  ),
                );
              },
              icon: const Icon(Icons.list_alt),
              label: const Text('Meus Agendamentos', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}