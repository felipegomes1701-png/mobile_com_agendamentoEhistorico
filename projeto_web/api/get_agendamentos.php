<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");

include_once '../conexao.php'; 

// Opcional: podemos receber o id_cliente via GET para filtrar (ex: get_agendamentos.php?id_cliente=1)
$id_cliente = isset($_GET['id_cliente']) ? $_GET['id_cliente'] : 1; 

try {
    // Fazemos um JOIN com a tabela de funcionários para trazer o nome do barbeiro junto
    $sql = "SELECT a.id_agendamento, a.data_hora, a.status, f.nome AS nome_funcionario 
            FROM agendamento a
            INNER JOIN funcionario f ON a.id_funcionario = f.id_funcionario
            WHERE a.id_cliente = :id_cliente
            ORDER BY a.data_hora DESC";
            
    $stmt = $pdo->prepare($sql);
    $stmt->bindParam(':id_cliente', $id_cliente);
    $stmt->execute();
    
    $agendamentos = array();
    
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        $agendamentos[] = array(
            "id_agendamento" => $row['id_agendamento'],
            "data_hora" => $row['data_hora'],
            "status" => $row['status'],
            "nome_funcionario" => $row['nome_funcionario']
        );
    }
    
    echo json_encode(array("status" => "sucesso", "dados" => $agendamentos));

} catch (Exception $e) {
    echo json_encode(array("status" => "erro", "mensagem" => $e->getMessage()));
}
?>