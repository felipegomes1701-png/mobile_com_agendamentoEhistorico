<?php
session_start();
//print_r ($_REQUEST);
    if(isset($_POST['submit']) && !empty($_POST['email']) && !empty($_POST['senha']))
        {

        $local_server = "DESKTOP-NBPV819";
        $usuario_server = "sa";
        $senha_server = "123";
        $banco_de_dados = "barbearia";

        $pdo = new PDO(
            "sqlsrv:server=$local_server;database=$banco_de_dados",
            $usuario_server,
            $senha_server
        );
       
        $email = $_POST['email'];
        $senha = $_POST['senha'];

        //print_r('Email: ' . $email );
        //print_r('<br>');
       // print_r('Senha: ' . $senha );

       $sqlLogin = $pdo->prepare(
        "SELECT COUNT(*) FROM cliente
        WHERE email = :email and senha = :senha"
        );

        $sqlLogin->bindValue(":email", $email);
        $sqlLogin->bindValue(":senha", $senha);
        $sqlLogin->execute();

        if ($sqlLogin->fetchColumn() < 1)
        {

            echo "<script>
                    window.location.href='login.html';
                    alert('Não existe esse cadastrado!');
                </script>";
            exit();
        }
        else{
            $_SESSION['email'] = $email;
            $_SESSION['senha'] = $senha;
             header('Location: index_login.html');
        };
    }

       /* print_r($usuario);
       // print_r($result);

        if ($usuario->rowCount() < 1) {
            echo "Usuário não encontrado";
        } else {
            header('Location: login.php');
        }


    }
    else{
        header('Location: login.php');
            
    };*/
?>