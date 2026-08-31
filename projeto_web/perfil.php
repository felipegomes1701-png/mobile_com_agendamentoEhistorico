<?php
session_start();
require_once 'conexao.php';

if (!isset($_SESSION['email'])) {
    header('Location: login.php');
    exit();
}

$email = $_SESSION['email'];

$sqlPerfil = $pdo->prepare(
    "SELECT * FROM cliente WHERE email = :email"
);

$sqlPerfil->bindValue(":email", $email);
$sqlPerfil->execute();

$cliente = $sqlPerfil->fetch(PDO::FETCH_ASSOC);

if (!$cliente) {
    die("Usuário não encontrado.");
}

$nome = $cliente['nome'];
$email = $cliente['email'];
$telefone = $cliente['telefone'];
$pontos= $cliente['saldo_de_pontos'];
$dataCadastro = $cliente['data_cadastro'];

?>

<!DOCTYPE html>
<html lang="pt-br">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <link rel="stylesheet" href="./CSS/style1.css">
    <link rel="shortcut icon" href="./img/o grande oráculo.png" type="image/x-icon">

    <script src="script.js" defer></script>
    <script src="mobile.js" defer></script>

    <title>Perfil</title>
</head>

<body class="perfil">

    <div>
        <a href="#">
            <img src="./img/ZAPZAP.png" class="zap" alt="WhatsApp">
        </a>
    </div>

    <header>
        <nav class="nav">

            <img src="./img/o grande oráculo.png" alt="Logo" class="logo">

            <div class="mobile-menu">
                <div class="line1"></div>
                <div class="line2"></div>
                <div class="line3"></div>
            </div>

            <ul class="menu">
                <a href="index_login.html"><li>Home</li></a>
                <a href="servicos.html"><li>Serviços</li></a>
                <a href="perfil.php"><li>Perfil</li></a>
                <a href="index.html"><li>Sair</li></a>
            </ul>

        </nav>
    </header>

    <main class="perfil-container">

        <section class="perfil-card">

            <img src="./img/Sample_User_Icon.png" alt="Foto Perfil" class="perfil-foto">

            <?php echo "<h1>$nome</h1>" ?>

            <div class="perfil-info">


                <?php echo "<p><strong>Email:</strong> $email</p>"?>
                <?php echo "<p><strong>Telefone:</strong> $telefone</p>"?>
               <?php echo "<p><strong>Cliente desde:</strong> $dataCadastro</p>"?>
            </div>


            <div class="pontos">
                <p><strong>Pontos</strong></p>
                <?php echo "$pontos"?>
            </div>

        </section>

        <section class="historico-card">

            <h2>Histórico de Serviços</h2>

            <table>

                <thead>
                    <tr>
                        <th>Data</th>
                        <th>Serviço</th>
                        <th>Valor</th>
                    </tr>
                </thead>

                <tbody>

                    <tr>
                        <td>15/06/2026</td>
                        <td>Corte Degradê</td>
                        <td>R$ 40,00</td>
                    </tr>

                    <tr>
                        <td>02/06/2026</td>
                        <td>Corte Social</td>
                        <td>R$ 35,00</td>
                    </tr>

                    <tr>
                        <td>20/05/2026</td>
                        <td>Barba Completa</td>
                        <td>R$ 25,00</td>
                    </tr>

                    <tr>
                        <td>05/05/2026</td>
                        <td>Corte + Barba</td>
                        <td>R$ 55,00</td>
                    </tr>

                    <tr>
                        <td>18/04/2026</td>
                        <td>Corte Americano</td>
                        <td>R$ 45,00</td>
                    </tr>

                </tbody>

            </table>


        </section>

    </main>

</body>
</html>