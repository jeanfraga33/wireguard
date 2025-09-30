#!/bin/bash
# Script de configuração de VPN com PiVPN (WireGuard)
# Autor: Jean 
# Esse script parte do pressuposto que o PiVPN já está instalado

# --- Função para verificar instalação ---
verificar_pivpn() {
    if ! command -v pivpn &> /dev/null; then
        echo "❌ ERRO: O PiVPN não está instalado neste servidor."
        echo "Instale primeiro com:"
        echo "    curl -L https://install.pivpn.io | bash"
        exit 1
    fi
}

# --- Função para detectar rede local ---
detectar_rede() {
    local_ip=$(hostname -I | awk '{print $1}')
    local_net=$(ip route | grep -m1 "src $local_ip" | awk '{print $1}')
    echo "$local_net"
}

# --- Início do script ---
clear
echo "======================================================"
echo "        GERENCIADOR AUTOMÁTICO DE VPN - PIVPN         "
echo "======================================================"
echo ""

verificar_pivpn

echo "O PiVPN já está instalado e pronto para ser configurado."
echo ""
echo "Escolha o modo de operação:"
echo ""
echo "1) Cliente-Servidor:"
echo "   -> O servidor VPN aceita conexões de clientes externos."
echo "   -> Ideal para acessar sua rede de qualquer lugar."
echo "   -> Exemplo: Notebook/Smartphone conecta ao servidor e acessa impressoras, arquivos, etc."
echo ""
echo "2) Site-to-Site:"
echo "   -> Conecta duas redes inteiras entre si (ex.: matriz <-> filial)."
echo "   -> Cada lado é um 'peer' (par), ou seja, dois pontos que confiam e trocam chaves."
echo "   -> Tudo que está na rede da matriz pode falar com a filial e vice-versa."
echo "   -> Útil para compartilhar arquivos, impressoras ou servidores entre redes."
echo ""
read -p "Digite a opção desejada (1=Cliente-Servidor / 2=Site-to-Site): " opcao

if [ "$opcao" == "1" ]; then
    echo ""
    echo ">>> Configuração Cliente-Servidor selecionada!"
    echo "Agora você pode criar clientes com o comando:"
    echo "   pivpn add"
    echo ""
    echo "Isso vai gerar um arquivo .conf em /home/SEU_USUARIO/configs/"
    echo "Esse arquivo pode ser importado no aplicativo WireGuard (Windows, Linux, Android, iOS)."
    echo ""

elif [ "$opcao" == "2" ]; then
    echo ""
    echo ">>> Configuração Site-to-Site selecionada!"
    minha_rede=$(detectar_rede)
    echo ">>> Sua rede local foi detectada como: $minha_rede"
    echo ""
    echo "📌 Entenda o que é um 'peer':"
    echo "   - Um peer é um participante da VPN."
    echo "   - No site-to-site, cada rede (matriz e filial) é um peer."
    echo "   - Eles trocam chaves públicas e IPs para criar o túnel seguro."
    echo ""
    echo "👉 Para configurar o peer remoto, execute no seu servidor:"
    echo "   pivpn add"
    echo ""
    echo "Depois edite o arquivo gerado (.conf) e troque as informações com o outro peer:"
    echo "   - Chave pública"
    echo "   - Endereço IP público/DynDNS"
    echo "   - Porta de conexão"
    echo "   - Rede local (a sua já foi detectada: $minha_rede)"
    echo ""
    echo "Assim, as duas redes poderão se comunicar diretamente."
    echo ""

else
    echo "❌ Opção inválida!"
    exit 1
fi

echo "======================================================"
echo ">>> FINALIZAÇÃO"
echo "======================================================"
echo ""
echo "Modo Cliente-Servidor:"
echo "   - Use 'pivpn add' para criar novos clientes."
echo "   - Arquivos .conf ficam em /home/SEU_USUARIO/configs/."
echo "   - Importe no aplicativo WireGuard e conecte."
echo ""
echo "Modo Site-to-Site:"
echo "   - Um peer é cada ponta da VPN (ex.: matriz e filial)."
echo "   - O script já detectou sua rede local: $minha_rede"
echo "   - Troque os arquivos .conf entre as duas pontas."
echo "   - Depois, basta iniciar o WireGuard com:"
echo "       sudo wg-quick up NOME_DO_CONF"
echo ""
echo "Sua VPN está pronta para uso 🚀"
