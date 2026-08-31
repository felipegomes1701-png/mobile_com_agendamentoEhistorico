import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'cadastro.dart';
import 'home_screen.dart'; // Importa a tela inicial com os botões

class login extends StatefulWidget {
  const login({super.key});

  @override
  State<login> createState() => _loginState();
}

class _loginState extends State<login> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _senhaController = TextEditingController();
  
  bool _carregando = false;

  Future<void> _fazerLogin() async {
    setState(() {
      _carregando = true;
    });

    var url = Uri.parse('http://localhost/TCC/projeto_web/api/login.php');

    try {
      var resposta = await http.post(
        url,
        body: {
          'email': _emailController.text,
          'senha': _senhaController.text,
        },
      );

      var dados = json.decode(resposta.body);

      // Aceita tanto booleano (true) quanto string ('sucesso') dependendo do seu PHP
      if (dados['status'] == true || dados['status'] == 'sucesso') {
        if (!mounted) return;
        
        // Converte o ID com segurança para inteiro, prevenindo erros caso venha como String
        int idClienteLogado = int.parse(
          dados['id_cliente']?.toString() ?? dados['idCliente']?.toString() ?? '1'
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(dados['mensagem'] ?? 'Login realizado com sucesso!'), 
            backgroundColor: Colors.green,
          ),
        );

        // Redireciona para a HomeScreen repassando o ID do cliente logado
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomeScreen(idCliente: idClienteLogado),
          ),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(dados['mensagem'] ?? 'Erro ao fazer login'), 
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print("Erro: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível conectar com o servidor'), 
          backgroundColor: Colors.red,
        ),
      );
    }

    if (!mounted) return;
    setState(() {
      _carregando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.content_cut, size: 80, color: Colors.black),
            const SizedBox(height: 20),
            
            const Text(
              'Bem-vindo de volta',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),

            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'E-mail ou Telefone',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: _senhaController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Senha',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
            ),
            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: _carregando ? null : _fazerLogin,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: _carregando 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('ENTRAR', style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 15),

            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TelaCadastro()),
                );
              },
              child: const Text('Não tem uma conta? Cadastre-se aqui'),
            ),
          ],
        ),
      ),
    );
  }
}