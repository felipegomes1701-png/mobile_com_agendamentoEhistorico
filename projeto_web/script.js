
const cadastroForm = document.getElementById("cadastroForm");

if (cadastroForm)
{
    cadastroForm.addEventListener("submit", function(event)
    {
        event.preventDefault();

        const nome = document.getElementById("nome");
        const telefone = document.getElementById("telefone");
        const cpf = document.getElementById("cpf");
        const dataNascimento = document.getElementById("dataNascimento");
        const email = document.getElementById("email");
        const senha = document.getElementById("senha");
        const confirmarSenha = document.getElementById("confirmar-senha");
        const termos = document.getElementById("termosepoliticas");

        

        const erroNome = document.getElementById("erro-nome");
        const erroTelefone = document.getElementById("erro-telefone");
        const erroCpf = document.getElementById("erro-cpf");
        const erroData = document.getElementById("erro-data");
        const erroEmail = document.getElementById("erro-email");
        const erroSenha = document.getElementById("erro-senha");
        const erroConfirmar = document.getElementById("erro-confirmar");
        const erroTermos = document.getElementById("erro-termosepoliticas");

        erroNome.textContent = "";
        erroTelefone.textContent = "";
        erroCpf.textContent = "";
        erroData.textContent = "";
        erroEmail.textContent = "";
        erroSenha.textContent = "";
        erroConfirmar.textContent = "";
        erroTermos.textContent = "";

        let formularioValido = true;

        const nomeTrim = nome.value.trim();
        //Verificando Nome
        if (nomeTrim === "")
        {
            erroNome.textContent = "Preencha o nome.";
            formularioValido = false;
        }
        else if (nomeTrim.length < 3)
        {
            erroNome.textContent = "O nome deve ter pelo menos 3 caracteres.";
            formularioValido = false;
        }
        //Verificando Telefone
        if (telefone.value.trim() === "")
        {
            erroTelefone.textContent = "Preencha o telefone.";
            formularioValido = false;
        }
        else if (telefone.value.length < 11)
        {
            erroTelefone.textContent = "Telefone inválido.";
            formularioValido = false;
        }
        //Verificando CPF
        if (cpf.value.trim() === "")
        {
            erroCpf.textContent = "Preencha o CPF.";
            formularioValido = false;
        }
        else if (cpf.value.length < 11)
        {
            erroCpf.textContent = "CPF inválido.";
            formularioValido = false;
        }

        //Verificando Data de nacimento
        if (dataNascimento.value === "")
        {
            erroData.textContent = "Preencha a data.";
            formularioValido = false;
        }

        //Verificando Email
        if (!email.value.includes("@"))
        {
            erroEmail.textContent = "E-mail inválido.";
            formularioValido = false;
        }

        //Verificando Senha
        if (senha.value.length < 6)
        {
            erroSenha.textContent = "A senha deve ter no mínimo 6 caracteres.";
            formularioValido = false;
        }

        //Verificando Senha confirma
        if (senha.value !== confirmarSenha.value)
        {
            erroConfirmar.textContent = "As senhas não coincidem.";
            formularioValido = false;
        }

        if (!termos.checked)
        {
            erroTermos.textContent = "Aceite os termos.";
            formularioValido = false;
        }

        if (formularioValido)
        {
            cadastroForm.submit();
        }
    });
}


const parametros = new URLSearchParams(window.location.search);

if (parametros.get("login") === "sucesso")
{
    const popup = document.createElement("div");

    popup.textContent = "Cadastro realizado com sucesso!";
    popup.style.position = "fixed";
    popup.style.left = "50%";
    popup.style.top = "20px";
    // translateX(-50%)
    // move metade do tamanho do próprio elemento,
    // deixando perfeitamente centralizado.
    popup.style.transform = "translateX(-50%)";
    popup.style.background = "#0b6b3a";
    popup.style.color = "#fff";
    popup.style.padding = "12px 18px";
    popup.style.borderRadius = "8px";
    popup.style.boxShadow = "0 4px 14px rgba(0,0,0,0.25)";
    // Mantém acima de outros elementos.
    popup.style.zIndex = "9999";
    popup.style.fontFamily = "Arial, sans-serif";
    // Adiciona o popup dentro do body da página.
    document.body.appendChild(popup);

    setTimeout(() => {
        popup.remove();

    }, 3500);
}

const loginForm = document.getElementById("loginForm");

if (loginForm)
{
    loginForm.addEventListener("submit", function(event)
    {
        const email = document.getElementById("email");
        const senha = document.getElementById("senha");

        if (!email || !senha) return;

        if (email.value === "" || senha.value === "")
        {
            event.preventDefault();
            alert("Preencha todos os campos!");
        }
    });
}




