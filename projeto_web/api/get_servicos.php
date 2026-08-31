<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");

// Inclui a conexão com o banco de dados
include_once '../conexao.php'; 

try {
    // Consulta para buscar todos os serviços cadastrados (usando $pdo)
    $sql = "SELECT id_servico, descricao, preco, pontos FROM servico";
    $stmt = $pdo->prepare($sql);
    $stmt->execute();
    
    $servicos = array();
    
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        $servicos[] = array(
            "id_servico" => $row['id_servico'],
            "descricao" => $row['descricao'],
            "preco" => floatval($row['preco']),
            "pontos" => intval($row['pontos'])
        );
    }
    
    // Retorna os dados em formato JSON com sucesso
    echo json_encode(array("status" => "sucesso", "dados" => $servicos));

} catch (Exception $e) {
    echo json_encode(array("status" => "erro", "mensagem" => $e->getMessage()));
}
?>