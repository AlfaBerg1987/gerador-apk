# gerador-apk
Converta seus arquivos html em apk
================================================================================
MANUAL DE INSTALACAO E CONFIGURACAO — GERADOR DE APK (CORDOVA)
================================================================================

Este guia prepara um computador Windows do zero para compilar arquivos .apk
a partir de sites (HTML, CSS, JS) usando os scripts automatizados.

--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
INSTALACAO DOS 4 PROGRAMAS OBRIGATORIOS
--------------------------------------------------------------------------------
Instale os programas abaixo na ordem exata:

1. NODE.JS (Motor Base)
   - Acesse https://nodejs.org/ e baixe a versao LTS (Recomendada).
   - Abra o instalador e clique em "Next" ate o fim (mantenha marcada a opcao
     "Add to PATH").

2. APACHE CORDOVA (Empacotador)
   - Abra o Prompt de Comando (CMD) como Administrador.
   - Digite o comando abaixo e aperte Enter:
     npm install -g cordova

3. JAVA JDK 17 (Compilador)
   - Baixe o JDK 17 (instalador .msi para Windows x64) no site oficial da
     Adoptium (Eclipse Temurin): https://adoptium.net/
   - Execute o instalador e avance ate concluir.

4. ANDROID STUDIO E SDK (Ferramentas Android)
   - Baixe e instale o Android Studio: https://developer.android.com/studio
   - Abra o programa pela primeira vez e conclua o assistente inicial para
     baixar o Android SDK.
   - Na tela inicial do Android Studio, clique em "More Actions" (ou nos tres
     pontinhos) -> "SDK Manager":
     * Na aba "SDK Platforms", marque a versao mais recente do Android e
       clique em "Apply".
     * Na aba "SDK Tools", marque "Android SDK Build-Tools" e "Android SDK
       Command-line Tools", e clique em "Apply".

--------------------------------------------------------------------------------
CONFIGURACAO AUTOMATICA DAS VARIAVEIS (configurar_ambiente.bat)
--------------------------------------------------------------------------------
Agora que os programas estao no computador, use o script para conecta-los ao
Windows sem precisar editar caminhos manualmente:

1. Localize o arquivo "configurar_ambiente.bat".
2. Clique com o botao direito em cima dele e selecione "Executar como
   administrador".
3. O script vai varrer o sistema:
   - Se ja estiver tudo configurado, ele avisara que nao e necessario alterar
     nada.
   - Se faltar algo, ele localizara o Java e o Android SDK sozinho e gravara
     nas Variaveis de Ambiente do sistema.
4. Quando aparecer a mensagem [SUCESSO], feche a janela.

--------------------------------------------------------------------------------
TENTANDO SE ESTA TUDO INSTALADO.
--------------------------------------------------------------------------------
Abra o CMD e digite o código abaixo: Verifique que tudo foi instalado.

cordova create teste_temp && cd teste_temp && cordova platform add android && cordova requirements && cd .. && rmdir /s /q teste_temp


--------------------------------------------------------------------------------
O QUE OS SCRIPTS FAZEM?
--------------------------------------------------------------------------------
* configurar_ambiente.bat: Conecta os programas instalados ao sistema do
  Windows (criando automaticamente as variaveis JAVA_HOME, ANDROID_HOME e
  atualizando o Path), sem sobrescrever nada caso o PC ja esteja configurado.

* gerador_apk_automatico.bat: 
Para gerar apk automatico, crie uma pasta no desktop com nome meus_arquivos.
coloque seus arquivos dentro da pasta meus_arquivos como index.html, javascript.js, style.css , imagens.
para usar icone no apk basta colocar o arquivo icon.png na mesma pasta, o bat vai criar a pasta 'res'
e vai move-lo para ela automatico como todos os arquivos da pasta meus_arquivos para pasta 'www'. Agora é so seguir 
o que o bat pede e criar seu apk automatico.

O arquivo config.xml já vai ser se configurado automático.

