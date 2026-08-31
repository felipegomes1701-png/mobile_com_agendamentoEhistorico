<?php
// 1. Cabeçalhos de CORS (para o Flutter conseguir falar com o PHP)
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');
header('Content-Type: application/json');

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit(0);
}

// 2. Pega os dados enviados pelo Flutter via POST
$email = trim($_POST['email'] ?? '');
$senha = trim($_POST['senha'] ?? '');

if (empty($email) || empty($senha)) {
    echo json_encode([
        "status" => false,
        "mensagem" => "Preencha o e-mail e a senha!"
    ]);
    exit;
}

try {
    // 3. Conecta ao banco de dados SQL Server usando o novo usuário criado
    $local_server = "127.0.0.1,1433";
    $usuario_server = "app_user"; 
    $senha_server = "lunos333"; 
    $banco_de_dados = "barbearia";

    $pdo = new PDO(
        "sqlsrv:server=$local_server;database=$banco_de_dados;TrustServerCertificate=true",
        $usuario_server,
        $senha_server
    );
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

    // 4. Procura o cliente pelo e-mail
    $sql = $pdo->prepare("SELECT * FROM cliente WHERE email = :email");
    $sql->bindValue(":email", $email);
    $sql->execute();

    $cliente = $sql->fetch(PDO::FETCH_ASSOC);

    // 5. Verifica se o usuário existe e se a senha confere
    if ($cliente && $cliente['senha'] === $senha) {
        echo json_encode([
            "status" => true,
            "mensagem" => "Login realizado com sucesso!",
            "id_cliente" => $cliente['id_cliente'], // <--- ADICIONADO AQUI
            "usuario" => [
                "nome" => $cliente['nome'],
                "email" => $cliente['email'],
                "pontos" => $cliente['saldo_de_pontos']
            ]
        ]);
    } else {
        echo json_encode([
            "status" => false,
            "mensagem" => "E-mail ou senha incorretos!"
        ]);
    }

} catch (Exception $e) {
    echo json_encode([
        "status" => false,
        "mensagem" => "Erro no servidor: " . $e->getMessage()
    ]);
}
?>