<?php
ini_set('display_errors', 0);
error_reporting(E_ALL);

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    exit(0);
}

header("Content-Type: application/json; charset=UTF-8");

try {
    $conexao_path = __DIR__ . "/../conexao.php";
    if (!file_exists($conexao_path)) {
        $conexao_path = __DIR__ . "/../../conexao.php";
    }
    include($conexao_path);

    if (!isset($pdo)) {
        echo json_encode(["status" => "erro", "mensagem" => "Erro de conexão com o banco de dados."]);
        exit;
    }

    $inputData = json_decode(file_get_contents('php://input'), true);

    $id_cliente = $inputData['id_cliente'] ?? $_POST['id_cliente'] ?? '';
    $id_funcionario = $inputData['id_funcionario'] ?? $_POST['id_funcionario'] ?? '';
    $id_servico = $inputData['id_servico'] ?? $_POST['id_servico'] ?? '';
    $data_agendamento = $inputData['data_agendamento'] ?? $_POST['data_agendamento'] ?? '';
    $horario = $inputData['horario'] ?? $_POST['horario'] ?? '';

    // Formato padrão ISO seguro para o SQL Server (Ex: 2026-06-06 09:00:00)
    $data_hora = (!empty($data_agendamento) && !empty($horario)) ? "$data_agendamento $horario:00" : '';

    if (empty($id_cliente) || empty($id_funcionario) || empty($id_servico) || empty($data_hora)) {
        echo json_encode(["status" => "erro", "mensagem" => "Preencha todos os campos obrigatórios."]);
        exit;
    }

    // 1. Verifica conflito convertendo explicitamente no SQL Server
    $sqlVerifica = "SELECT COUNT(*) as total FROM agendamento WHERE id_funcionario = ? AND data_hora = CONVERT(datetime, ?, 120) AND status != 'Cancelado'";
    $stmtVerifica = $pdo->prepare($sqlVerifica);
    $stmtVerifica->execute([$id_funcionario, $data_hora]);
    $rowVerifica = $stmtVerifica->fetch(PDO::FETCH_ASSOC);

    if ($rowVerifica['total'] > 0) {
        echo json_encode(["status" => "erro", "mensagem" => "Este horário já está ocupado com este profissional."]);
        exit;
    }

    // 2. Insere o agendamento forçando o CAST/CONVERT para datetime no SQL Server
    $sqlInsere = "INSERT INTO agendamento (data_hora, status, id_cliente, id_funcionario) VALUES (CONVERT(datetime, ?, 120), 'Agendado', ?, ?)";
    $stmtInsere = $pdo->prepare($sqlInsere);
    $sucessoInsere = $stmtInsere->execute([$data_hora, $id_cliente, $id_funcionario]);

    if (!$sucessoInsere) {
        echo json_encode(["status" => "erro", "mensagem" => "Erro ao inserir o agendamento."]);
        exit;
    }

    // 3. Recupera o ID gerado
    $id_agendamento = $pdo->lastInsertId();
    if (empty($id_agendamento) || $id_agendamento == 0) {
        $stmtId = $pdo->query("SELECT MAX(id_agendamento) as id FROM agendamento");
        $rowId = $stmtId->fetch(PDO::FETCH_ASSOC);
        $id_agendamento = $rowId['id'];
    }

    // 4. Insere na tabela de relacionamento
    $sqlServico = "INSERT INTO agendamento_servico (id_agendamento, id_servico) VALUES (?, ?)";
    $stmtServico = $pdo->prepare($sqlServico);
    $stmtServico->execute([$id_agendamento, $id_servico]);

    echo json_encode(["status" => "sucesso", "mensagem" => "Agendamento realizado com sucesso!"]);

} catch (PDOException $e) {
    echo json_encode(["status" => "erro", "mensagem" => "Erro no banco: " . $e->getMessage()]);
} catch (Exception $e) {
    echo json_encode(["status" => "erro", "mensagem" => "Erro interno no servidor."]);
}
?>