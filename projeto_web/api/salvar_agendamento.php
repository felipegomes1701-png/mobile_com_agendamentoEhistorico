<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    http_response_code(200);
    exit();
}

include_once '../conexao.php'; 

$data_input = json_decode(file_get_contents("php://input"), true);

if (
    !empty($data_input['id_cliente']) &&
    !empty($data_input['id_funcionario']) &&
    !empty($data_input['data_agendamento']) &&
    !empty($data_input['horario'])
) {
    $id_cliente = $data_input['id_cliente'];
    $id_funcionario = $data_input['id_funcionario'];
    
    // O Flutter envia a data como YYYY-MM-DD. Vamos remover os traços para virar YYYYMMDD (formato seguro do SQL Server)
    $data_limpa = str_replace('-', '', $data_input['data_agendamento']);
    $horario = $data_input['horario'] . ':00'; // Ex: 14:00:00
    
    // Monta a string no formato padrão seguro: 'YYYYMMDD HH:mm:ss'
    $data_hora_sql = $data_limpa . ' ' . $horario;
    $status = 'Agendado';

    try {
        // Usamos CAST para garantir que o SQL Server entenda perfeitamente como datetime
        $sql = "INSERT INTO agendamento (data_hora, status, id_cliente, id_funcionario) 
                VALUES (CAST(:data_hora AS DATETIME), :status, :cliente, :funcionario)";
        
        $stmt = $pdo->prepare($sql);
        $stmt->bindParam(':data_hora', $data_hora_sql);
        $stmt->bindParam(':status', $status);
        $stmt->bindParam(':cliente', $id_cliente);
        $stmt->bindParam(':funcionario', $id_funcionario);

        if ($stmt->execute()) {
            echo json_encode(array("status" => "sucesso", "mensagem" => "Agendamento realizado com sucesso!"));
        } else {
            echo json_encode(array("status" => "erro", "mensagem" => "Não foi possível salvar o agendamento."));
        }

    } catch (Exception $e) {
        echo json_encode(array("status" => "erro", "mensagem" => "Erro no banco: " . $e->getMessage()));
    }
} else {
    echo json_encode(array("status" => "erro", "mensagem" => "Dados incompletos enviados."));
}
?>