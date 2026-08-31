<?php
// Permite que o Flutter acesse a API (CORS)
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');
header('Content-Type: application/json');

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit(0);
}

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    echo json_encode(["status" => false, "mensagem" => "Acesso inválido!"]);
    exit();
}

// Recebe os dados enviados pelo Flutter
$nome = trim($_POST["nome"] ?? "");
$telefone = trim($_POST["telefone"] ?? "");
$cpf = trim($_POST["cpf"] ?? "");
$dataNascimento = trim($_POST["data_nascimento"] ?? "");
$email = trim($_POST["email"] ?? "");
$senha = trim($_POST["senha"] ?? "");

// Validações básicas
if (empty($nome) || empty($telefone) || empty($cpf) || empty($dataNascimento) || empty($email) || empty($senha)) {
    echo json_encode(["status" => false, "mensagem" => "Preencha todos os campos!"]);
    exit();
}

$telefoneLimpo = preg_replace('/\D/', '', $telefone);
$cpfLimpo = preg_replace('/\D/', '', $cpf);

if (strlen($telefoneLimpo) != 11) {
    echo json_encode(["status" => false, "mensagem" => "Telefone inválido (deve ter 11 dígitos)"]);
    exit();
}

if (strlen($cpfLimpo) != 11) {
    echo json_encode(["status" => false, "mensagem" => "CPF inválido!"]);
    exit();
}

if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    echo json_encode(["status" => false, "mensagem" => "E-mail inválido!"]);
    exit();
}

if (strlen($senha) < 6) {
    echo json_encode(["status" => false, "mensagem" => "A senha deve ter pelo menos 6 dígitos!"]);
    exit();
}

try {
    // Conecta ao banco de dados SQL Server usando o novo usuário criado
   $local_server = "127.0.0.1,1433";
    $usuario_server = "app_user"; // Substitua pelo nome do usuário que você criou no SSMS
    $senha_server = "lunos333"; // Substitua pela senha que você cadastrou
    $banco_de_dados = "barbearia";

    $pdo = new PDO(
        "sqlsrv:server=$local_server;database=$banco_de_dados;TrustServerCertificate=true",
        $usuario_server,
        $senha_server
    );
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

    // Verifica se CPF já existe
    $sqlVerificaCpf = $pdo->prepare("SELECT COUNT(*) FROM cliente WHERE cpf = :cpf");
    $sqlVerificaCpf->bindValue(":cpf", $cpfLimpo);
    $sqlVerificaCpf->execute();
    if ($sqlVerificaCpf->fetchColumn() > 0) {
        echo json_encode(["status" => false, "mensagem" => "Este CPF já está cadastrado!"]);
        exit();
    }

    // Verifica se email já existe
    $sqlVerificaEmail = $pdo->prepare("SELECT COUNT(*) FROM cliente WHERE email = :email");
    $sqlVerificaEmail->bindValue(":email", $email);
    $sqlVerificaEmail->execute();
    if ($sqlVerificaEmail->fetchColumn() > 0) {
        echo json_encode(["status" => false, "mensagem" => "Este e-mail já está cadastrado!"]);
        exit();
    }

    // Insere o cliente
    $sql = $pdo->prepare(
        "INSERT INTO cliente (nome, cpf, telefone, email, senha, data_nascimento) 
         VALUES (:nome, :cpf, :telefone, :email, :senha, :data_nascimento)"
    );

    $sql->bindValue(":nome", $nome);
    $sql->bindValue(":cpf", $cpfLimpo);
    $sql->bindValue(":telefone", $telefoneLimpo);
    $sql->bindValue(":email", $email);
    $sql->bindValue(":senha", $senha);
    $sql->bindValue(":data_nascimento", $dataNascimento);

    $sql->execute();

    echo json_encode(["status" => true, "mensagem" => "Cadastro realizado com sucesso!"]);

} catch (Exception $erro) {
    echo json_encode(["status" => false, "mensagem" => "Erro no servidor: " . $erro->getMessage()]);
}
?>