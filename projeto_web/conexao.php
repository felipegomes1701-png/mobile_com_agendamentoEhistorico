<?php
// Configurações de acesso ao SQL Server no seu computador
$local_server = "127.0.0.1,1433"; // ou o nome do seu PC (ex: DESKTOP-NBPV819)
$usuario_server = "app_user";       // Usuário administrador do banco
$senha_server = "lunos333";        // Sua senha atual do SSMS
$banco_de_dados = "barbearia";

try {
    $pdo = new PDO(
        "sqlsrv:server=$local_server;database=$banco_de_dados;TrustServerCertificate=true",
        $usuario_server,
        $senha_server
    );
    // Ativa os erros do PDO para facilitar o diagnóstico caso algo falhe
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
} catch (PDOException $e) {
    echo json_encode(array("status" => "erro", "mensagem" => "Erro na conexão: " . $e->getMessage()));
    exit();
}
?>