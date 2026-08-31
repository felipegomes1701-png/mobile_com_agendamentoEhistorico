import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class TelaCadastro extends StatefulWidget {
  const TelaCadastro({super.key});

  @override
  State<TelaCadastro> createState() => _TelaCadastroState();
}

class _TelaCadastroState extends State<TelaCadastro> {
  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _telefoneController = TextEditingController();
  final TextEditingController _cpfController = TextEditingController();
  final TextEditingController _dataNascController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _senhaController = TextEditingController();

  bool _carregando = false;

  Future<void> _fazerCadastro() async {
    setState(() => _carregando = true);

    try {
      var url = Uri.parse('http://localhost/TCC/projeto_web/api/cadastro_app.php');
      var resposta = await http.post(
        url,
        body: {
          'nome': _nomeController.text,
          'telefone': _telefoneController.text,
          'cpf': _cpfController.text,
          'data_nascimento': _dataNascController.text,
          'email': _emailController.text,
          'senha': _senhaController.text,
        },
      );

      var dados = json.decode(resposta.body);

      if (dados['status'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(dados['mensagem']), backgroundColor: Colors.green),
        );
        Navigator.pop(context); // Volta para a tela de login
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(dados['mensagem']), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro de conexão com o servidor'), backgroundColor: Colors.red),
      );
    }

    setState(() => _carregando = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Criar Conta na Barbearia'), backgroundColor: Colors.black, foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: ListView(
          children: [
            TextField(controller: _nomeController, decoration: const InputDecoration(labelText: 'Nome Completo', border: OutlineInputBorder())),
            const SizedBox(height: 15),
            TextField(controller: _telefoneController, decoration: const InputDecoration(labelText: 'Telefone', border: OutlineInputBorder())),
            const SizedBox(height: 15),
            TextField(controller: _cpfController, decoration: const InputDecoration(labelText: 'CPF', border: OutlineInputBorder())),
            const SizedBox(height: 15),
            TextField(controller: _dataNascController, decoration: const InputDecoration(labelText: 'Data de Nascimento (AAAA-MM-DD)', border: OutlineInputBorder())),
            const SizedBox(height: 15),
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'E-mail', border: OutlineInputBorder())),
            const SizedBox(height: 15),
            TextField(controller: _senhaController, obscureText: true, decoration: const InputDecoration(labelText: 'Senha (mínimo 6 dígitos)', border: OutlineInputBorder())),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _carregando ? null : _fazerCadastro,
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15)),
              child: _carregando 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('CADASTRAR', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}