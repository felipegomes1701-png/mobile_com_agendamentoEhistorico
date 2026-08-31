<?php

if ($_SERVER["REQUEST_METHOD"] !== "POST")
{

    die("Acesso inválido!");
}



function erroCadastro(string $codigo)
{
    // Redireciona para cadastro.html
    // enviando um parâmetro de erro na URL.
    //
    // urlencode evita problemas com caracteres especiais.
    header("Location: cadastro.html?erro=" . urlencode($codigo));

    exit();
}


$nome = trim($_POST["nome"] ?? "");
$telefone = trim($_POST["telefone"] ?? "");
$cpf = trim($_POST["cpf"] ?? "");
$dataNascimento = trim($_POST["dataNascimento"] ?? "");
$email = trim($_POST["email"] ?? "");
$senha = trim($_POST["senha"] ?? "");
$confirmarSenha = trim($_POST["confirmar-senha"] ?? "");
$termos = isset($_POST["termosepoliticas"]);



if (
    empty($nome) ||
    empty($telefone) ||
    empty($cpf) ||
    empty($dataNascimento) ||
    empty($email) ||
    empty($senha) ||
    empty($confirmarSenha)
)
{
    erroCadastro("campos");
}


if (!$termos)
{
    echo "<script>
             window.location.href='cadastro.html';
            alert('Clique nos termos');
          </script>";
    exit();
}


$telefoneLimpo = preg_replace('/\D/', '', $telefone);

if (strlen($telefoneLimpo) != 11)
{
   echo "<script>
             window.location.href='cadastro.html';
            alert('Verifique o Telefone');
          </script>";
    exit();
}


$cpfLimpo = preg_replace('/\D/', '', $cpf);

if (strlen($cpfLimpo) != 11)
{
    echo "<script>
             window.location.href='cadastro.html';
            alert('Verifique o Cpf');
          </script>";
    exit();
}

if (!filter_var($email, FILTER_VALIDATE_EMAIL))
{
    
    echo "<script>
             window.location.href='cadastro.html';
            alert('Coloque o email Corretamente');
          </script>";
    exit();
}

if (strlen($senha) < 6)
{
    echo "<script>
             window.location.href='cadastro.html';
            alert('Coloque a senha com 6 digitos');
          </script>";
    exit();
}

if ($senha !== $confirmarSenha)
{
    echo "<script>
             window.location.href='cadastro.html';
            alert('Verifique a senha');
          </script>";
    exit();
}

// ======================================================
// BANCO DE DADOS
// ======================================================

try {

$local_server = "DESKTOP-NBPV819";
$usuario_server = "sa";
$senha_server = "123";
$banco_de_dados = "barbearia";

$pdo = new PDO(
    "sqlsrv:server=$local_server;database=$banco_de_dados",
    $usuario_server,
    $senha_server
);

// Verifica se CPF já existe

$sqlVerificaCpf = $pdo->prepare(
    "SELECT COUNT(*) FROM cliente
     WHERE cpf = :cpf"
);

$sqlVerificaCpf->bindValue(":cpf", $cpfLimpo);
$sqlVerificaCpf->execute();

if ($sqlVerificaCpf->fetchColumn() > 0)
{
    echo "<script>
            alert('Este CPF já está cadastrado!');
            window.location.href='cadastro.html';
          </script>";
    exit();
}

// Verifica se email já existe

$sqlVerificaEmail = $pdo->prepare(
    "SELECT COUNT(*) FROM cliente
     WHERE email = :email"
);

$sqlVerificaEmail->bindValue(":email", $email);
$sqlVerificaEmail->execute();

if ($sqlVerificaEmail->fetchColumn() > 0)
{
    echo "<script>
             window.location.href='cadastro.html';
            alert('Este e-mail já está cadastrado!');
          </script>";
    exit();
}

// Insere o cliente

$sql = $pdo->prepare(
    "INSERT INTO cliente
    (
        nome,
        cpf,
        telefone,
        email,
        senha,
        data_nascimento
    )
    VALUES
    (
        :nome,
        :cpf,
        :telefone,
        :email,
        :senha,
        :data_nascimento
    )"
);


$sql->bindValue(":nome", $nome);
$sql->bindValue(":cpf", $cpfLimpo);
$sql->bindValue(":telefone", $telefoneLimpo);
$sql->bindValue(":email", $email);
$sql->bindValue(":senha", $senha);
$sql->bindValue(":data_nascimento", $dataNascimento);

$sql->execute();

}
catch(Exception $erro)
{
die("Erro ao gravar cliente: " . $erro->getMessage());
}

            
header("Location: login.html?login=sucesso");

exit();