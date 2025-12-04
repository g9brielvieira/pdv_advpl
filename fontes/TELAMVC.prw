/* O que preciso entender para fazer uma tela em MVC no ADVPL
1 - Dentro do fonte, so pode ter uma vez cada funcao (ModelDef, ViewDef, MenuDef)

2 - A ModelDef contem as regras de negocio, ou seja, o que o sistema deve fazer. Exemplo: buscar dados no banco, validar campos, salvar dados, etc.
3 - A ViewDef seria basicamente o UI, oq o usuario ve (tipo um front end). Exemplo: formularios, botoes, campos de texto, etc.
4 - A MenuDef contem a definicao do menu, ou seja, como o usuario acessa as funcionalidades do sistema. 
-- uma funcao que se deve usar na MenuDef eh o ADD OPTION que adiciona uma opcao no menu do sistema.
5 - A comunicacao entre ModelDef e ViewDef eh feita atraves de eventos. 
Exemplo: quando o usuario clica em um botao na ViewDef, um evento eh disparado que chama uma funcao na ModelDef.
Uma grid eh um componente que pode ser usado na ViewDef para exibir dados em formato tabular.

ModelDef usa se AddFields, ViewDef usa se AddField 
*/
#include "protheus.ch"
#include "FWMVCDef.ch"

User Function TELAMVC()
Local oBrowse := FwLoadBrw("TELAMVC")

oBrowse:Activate()

Return

Static Function BrowseDef()
Local oBrowse := FWMBrowse():New() // Cria uma nova instancia do FWMBrowse, que eh a base para criar telas em MVC
oBrowse:SetAlias("SA1") 
oBrowse:SetDescription("Cadastro de Clientes")

//oBrowse:AddLegend("SA1->A1_MSBLQL == '1'","RED","Inativo")
//oBrowse:AddLegend("SA1->A1_MSBLQL == '2'","GREEN","Ativo")

oBrowse:SetOnlyFields({"A1_COD", "A1_NOME", "A1_ESTCIV"})

oBrowse:Activate()


Return oBrowse

Static Function MenuDef()
/* 1 para Pesquisar
? 2 para Visualizar
? 3 para Incluir
? 4 para Alterar
? 5 para Excluir
? 6 para Imprimir
? 7 para Copiar
? 5. Nível de acesso;
? 6. Habilita Menu Funcional; */
Local aMenu := {}

ADD OPTION aMenu TITLE "Pesquisar"  ACTION 'PesqBrw' OPERATION 1 ACCESS 0 
ADD OPTION aMenu TITLE "Visualizar"  ACTION 'VIEWDEF.TELAMVC' OPERATION 2 ACCESS 0 
ADD OPTION aMenu TITLE "Incluir"  ACTION 'VIEWDEF.TELAMVC' OPERATION 3 ACCESS 0 
ADD OPTION aMenu TITLE "Alterar"  ACTION 'VIEWDEF.TELAMVC' OPERATION 4 ACCESS 0
ADD OPTION aMenu TITLE "Excluir"  ACTION 'VIEWDEF.TELAMVC' OPERATION 5 ACCESS 0
ADD OPTION aMenu TITLE "Copiar"  ACTION 'VIEWDEF.TELAMVC' OPERATION 7 ACCESS 0
ADD OPTION aMenu TITLE "Legenda"  ACTION 'U_SA1Leg' OPERATION 6 ACCESS 0
ADD OPTION aMenu TITLE "Sobre"  ACTION 'U_SA1Sob' OPERATION 6 ACCESS 0

Return aMenu


Static Function ModelDef()
Local oModel 
Local oStructSA1 := FWFormStruct(1, "SA1")

oModel := MPFormModel():New("TELAMVCM",,,,)
oModel:AddFields("FORMSA1",, oStructSA1)  

oModel:SetPrimaryKey({"A1_FILIAl","A1_COD"})

oModel:SetDescription("Modelo tela MVC")
oModel:GetModel("FORMSA1"):SetDescription("Modelo SA1")


Return oModel

Static Function ViewDef()
Local oView

Local oModel := FWLoadModel("TELAMVC")

Local oStructSA1 := FWFormStruct(2, "SA1")

oView := FWFormView():New()

oView:SetModel(oModel)

oView:AddField("VIEWSA1", oStructSA1, "FORMSA1")

oView:CreateHorizontalBox("TELASA1",100)
oView:EnableTitleView("VIEWSA1","Visualizacao de Clientes")    

oView:SetCloseOnOk({|| .T. })
oView:SetOwnerView("VIEWSA1","TELASA1")


Return oView

User Function SA1Leg()
Local aLegenda := {}

aAdd(aLegenda, {"BR_VERDE", "Ativo"})
aAdd(aLegenda, {"BR_VERMELHO", "Inativo"})

BrwLegenda("Legenda","Status Ativos/Inativos", aLegenda)

Return

User Function SA1Sob()

Local cSobre := ""

cSobre := "<b> Meu primeiro fonte em mvc <br> Este fonte foi desenvolvido por <strong>Gabriel Vieira Nobre</strong> <br>:"

MsgInfo(cSobre, "Sobre o fonte TELAMVC")
return
