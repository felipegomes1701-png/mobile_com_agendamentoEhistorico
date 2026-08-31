<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");

include_once '../conexao.php'; 

try {
    $sql = "SELECT id_funcionario, nome, telefone FROM funcionario";
    $stmt = $pdo->prepare($sql);
    $stmt->execute();
    
    $funcionarios = array();
    
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        $funcionarios[] = array(
            "id_funcionario" => $row['id_funcionario'],
            "nome" => $row['nome'],
            "telefone" => $row['telefone']
        );
    }
    
    echo json_encode(array("status" => "sucesso", "dados" => $funcionarios));

} catch (Exception $e) {
    echo json_encode(array("status" => "erro", "mensagem" => $e->getMessage()));
}
?>