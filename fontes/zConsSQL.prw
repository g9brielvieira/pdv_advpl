 //Bibliotecas
#Include "Protheus.ch"
#Include "TopConn.ch"

//Constantes
#Define STR_PULA		Chr(13)+ Chr(10)

/*/{Protheus.doc} BA99C01
Função para consulta de produto (SB1 )
@author Denis Guedes
@since 09/06/2021
@version 1.0
	//@param cConsSQLM, Caracter, Consulta SQL
	@param cRetorM, Caracter, Campo que será retornado
	@param cAgrupM, Caracter, Group By do SQL
	@param cOrderM, Caracter, Order By do SQL
	@return lRetorn, retorno se a consulta foi confirmada ou não
	@example
	lOK := u_BA99C01("SELECT B1_COD, B1_DESC FROM SB1010 WHERE D_E_L_E_T_ = ' ' ", "B1_COD", "", "B1_COD")
	...
	u_BA99C01("SELECT * FROM ZA0990", "ZA0_COD", "", "")
	...
	@obs O retorno da consulta é pública (__cRetorn) para ser usada em consultas específicas
	A consulta não pode ter ORDER BY, pois ele já é especificado em um parâmetro
	
	Ex. XB_TIPO = 1: SB1
	//Ex. XB_TIPO = 2: u_BA99C01("", "B1_COD", "", "B1_COD")
	Ex. XB_TIPO = 2: u_BA99C01("B1_COD", "", "B1_COD")
    Ex. XB_TIPO = 5: __cRetorn
/*/
//User Function BA99C01(cConsSQLM, cRetorM, cAgrupM, cOrderM)
User Function zConsSQL(cZpar1,cZpar2,cFiltroM,cRetorM, cAgrupM, cOrderM)
                      
	Local aArea   := GetArea()
	Local nTamBtn := 50
	Local oGrpPesqui1
	Local oGrpPesqui2
	Local oGrpPesqui3
	Local oGrpDados
	Local oGrpAcoes
	Local oBtnConf
	Local oBtnLimp
	Local oBtnCanc
	Local cQryAuto := ""
	Local nCountAuto := 0
	 
	//Defaults
	//Default cConsSQLM := ""
	Default cRetorM   := "B1_COD"
	Default cOrderM   := ""
	Default cFiltroM  := ""
	//Privates
	
	//Private cB1GRUPO  := FormatIn(Supergetmv("ZZ_GRPZSB1",.F.,"6004,6005"),",")
	//Private cConsSQLM   := "SELECT B1_COD, B1_DESC, B1_DESCPT, B1_ZZNUTRI, B1_VARIAT,B1_PE, B1_LD, B1_LQ, SB1.R_E_C_N_O_ SB1REC  FROM "+ RetSqlName("SB1") + " SB1 " + " WHERE SB1.D_E_L_E_T_ = ' ' AND SB1.B1_MSBLQL NOT IN ('1') AND B1_GRUPO IN "+cB1GRUPO+" "
	Private cConsSQLM   := "" //"SELECT B1_COD, B1_DESC, SB1.R_E_C_N_O_ SB1REC  FROM "+ RetSqlName("SB1") + " SB1 " + " WHERE SB1.D_E_L_E_T_ = ' ' AND SB1.B1_MSBLQL NOT IN ('1') "
	//Private cConsSQL    := //cConsSQLM
	Private cCampoRet   := cRetorM
	Private cCampoRecno := "SB1.SB1REC"
	Private cAgrup      := cAgrupM
	Private cOrder      := cOrderM
	Private nTamanRet   := TAMSX3("B1_COD")[1]
	Private aStruAux    := {}
	//Private aCampos     := {"B1_DESC", "B1_DESCPT", "B1_ZZNUTRI"}
	Private aCampos     := {"B1_COD","B1_DESC"}
	//MsNewGetDados
	Private oMsNew
	Private aHeadAux := {}
	Private aColsAux := {}
	//Tamanho da janela
	Private nJanLarg := 1200
	Private nJanAltu := 0500
	//Gets e Dialog
	Private oDlgEspe
	Private oGetPesq
	Private cTextoDigitado := ""
	Private cGetPesq1 := Space(020)
	Private cGetPesq2 := Space(100)
	Private cGetPesq3 := Space(100)
	Private cGetPesq4 := Space(100)
	Private cB1
	
	//Captura o texto digitado pelo usuário antes de abrir a consulta (F3)
	If !Empty(ReadVar())
		cTextoDigitado := AllTrim(&(ReadVar()))
		cGetPesq1 := PadR(cTextoDigitado, 20)
		
		//Verifica se existe exatamente um produto com o código digitado
		//Se existir apenas um, retorna automaticamente sem abrir a tela
		If !Empty(cTextoDigitado)
			cQryAuto := " SELECT B1_COD FROM " + RetSqlName("SB1") + " SB1 "
			cQryAuto += " WHERE SB1.D_E_L_E_T_ = ' ' "
			cQryAuto += " AND SB1.B1_MSBLQL NOT IN ('1') "
			cQryAuto += " AND UPPER(B1_COD) LIKE '%" + Upper(AllTrim(cTextoDigitado)) + "%' "
			
			TCQuery cQryAuto New Alias "QRY_AUTO"
			
			//Conta quantos registros retornaram
			While !QRY_AUTO->(EoF())
				nCountAuto++
				If nCountAuto > 1
					Exit //Mais de um registro, sai do loop
				EndIf
				QRY_AUTO->(DbSkip())
			EndDo
			
			//Se tiver exatamente 1 registro, retorna automaticamente
			If nCountAuto == 1
				QRY_AUTO->(DbGoTop())
				__cRetorn := PadR(AllTrim(QRY_AUTO->B1_COD), TAMSX3("B1_COD")[1])
				lRetorn := .T.
				QRY_AUTO->(DbCloseArea())
				RestArea(aArea)
				Return lRetorn
			EndIf
			
			QRY_AUTO->(DbCloseArea())
		EndIf
	EndIf
	
	//Retorno
	Private lRetorn := .F.
	Public  __cRetorn := ""

	cConsSQLM   := " SELECT B1_COD, B1_DESC, B1_BITOLA, B1_LARGURA, B1_COMPRIM, B1_ACABAME, B1_FURO, B1_CODCON1, B1_CODCON2, SB1.R_E_C_N_O_ SB1REC "
	cConsSQLM   += " FROM "+RetSqlName("SB1") + " SB1 "
	cConsSQLM   += " WHERE SB1.D_E_L_E_T_ = ' ' "
	cConsSQLM   += " AND SB1.B1_MSBLQL NOT IN ('1') "
	cConsSQLM   += " "+cFiltroM+" "

	//Se tiver o alias em branco ou não tiver campos
	If Empty(cConsSQLM) .Or. Empty(cRetorM)
		MsgStop("SQL e / ou retorno em branco!", "Atenção")
		Return lRetorn
	EndIf
	
	//Criando a estrutura para a MsNewGetDados
	fCriaMsNew()
	__cRetorn := Space(nTamanRet)
	
	//Criando a janela
	DEFINE MSDIALOG oDlgEspe TITLE "Consulta de Dados" FROM 000, 000  TO nJanAltu, nJanLarg COLORS 0, 16777215 PIXEL
		//Pesquisar
		@ 003, 003 GROUP oGrpPesqui TO 035, (nJanLarg/2)-3 PROMPT "Pesquisar: "	OF oDlgEspe COLOR 0, 16777215 PIXEL
		//@ 003, 003 GROUP oGrpPesqui1 TO 025, (nJanLarg/2)-260 PROMPT "B1_DESC: "	OF oDlgEspe COLOR 0, 16777215 PIXEL	
			
			@ 012, 006 Say  oSay Prompt "Código do Produto" SIZE  100, 08 Of oDlgEspe Pixel
			@ 020, 006 MSGET oGetPesq VAR cGetPesq1 SIZE 60, 010 OF oDlgEspe COLORS 0, 16777215  VALID (fVldPesq())      PIXEL
			
			@ 012, 070 Say  oSay Prompt "Descrição do Produto" SIZE  100, 08 Of oDlgEspe Pixel
			@ 020, 070 MSGET oGetPesq VAR cGetPesq2 SIZE 220, 010 OF oDlgEspe COLORS 0, 16777215  VALID (fVldPesq())      PIXEL
			
			/*@ 012, 294 Say  oSay Prompt "Grupo do produto" SIZE  100, 08 Of oDlgEspe Pixel
			@ 020, 294 MSGET oGetPesq VAR cGetPesq3 SIZE 140, 010 OF oDlgEspe COLORS 0, 16777215  VALID (fVldPesq())      PIXEL
			
			@ 012, 440 Say  oSay Prompt "Descrição do Serviço" SIZE  100, 08 Of oDlgEspe Pixel
			@ 020, 440 MSGET oGetPesq VAR cGetPesq4 SIZE 150, 010 OF oDlgEspe COLORS 0, 16777215  VALID (fVldPesq())*/      PIXEL

		//@ 003, 133 GROUP oGrpPesqui2 TO 025, (nJanLarg/2)-260 PROMPT "B1_DESCPT: "	OF oDlgEspe COLOR 0, 16777215 PIXEL	
			//@ 010, 136 MSGET oGetPesq VAR cGetPesq2 SIZE (nJanLarg/2)-280, 010 OF oDlgEspe COLORS 0, 16777215  VALID (fVldPesq())      PIXEL


		
	//	@ 003, 003 GROUP oGrpPesqui TO 025, (nJanLarg/2)-3 PROMPT "Pesquisar: "	OF oDlgEspe COLOR 0, 16777215 PIXEL
			//@ 010, 056 MSGET oGetPesq VAR cGetPesq2 SIZE (nJanLarg/2)-12, 010 OF oDlgEspe COLORS 0, 16777215  VALID (fVldPesq())      PIXEL
		
		//Dados
		//@ 028, 003 GROUP oGrpDados TO (nJanAltu/2)-28, (nJanLarg/2)-3 PROMPT "Dados: "	OF oDlgEspe COLOR 0, 16777215 PIXEL
		@ 036, 003 GROUP oGrpDados TO (nJanAltu/2)-28, (nJanLarg/2)-3 PROMPT "Dados: "	OF oDlgEspe COLOR 0, 16777215 PIXEL
			oMsNew := MsNewGetDados():New(	045,;										//nTop
    											006,;										//nLeft
    											(nJanAltu/2)-31,;							//nBottom
    											(nJanLarg/2)-6,;							//nRight
    											GD_INSERT+GD_DELETE+GD_UPDATE,;			//nStyle
    											"AllwaysTrue()",;							//cLinhaOk
    											,;											//cTudoOk
    											"",;										//cIniCpos
    											,;											//aAlter
    											,;											//nFreeze
    											999,;										//nMax
    											,;											//cFieldOK
    											,;											//cSuperDel
    											,;											//cDelOk
    											oDlgEspe,;									//oWnd
    											aHeadAux,;									//aHeader
    											aColsAux)									//aCols                                    
			oMsNew:lActive := .F.
			oMsNew:oBrowse:blDblClick := {|| fConfirm()}
		
			//Populando os dados da MsNewGetDados
			fPopula()
		
		//Ações
		@ (nJanAltu/2)-25, 003 GROUP oGrpAcoes TO (nJanAltu/2)-3, (nJanLarg/2)-3 PROMPT "Ações: "	OF oDlgEspe COLOR 0, 16777215 PIXEL
		@ (nJanAltu/2)-19, (nJanLarg/2)-((nTamBtn*1)+06) BUTTON oBtnConf PROMPT "Confirmar" SIZE nTamBtn, 013 OF oDlgEspe ACTION(fConfirm())     PIXEL
		@ (nJanAltu/2)-19, (nJanLarg/2)-((nTamBtn*2)+09) BUTTON oBtnLimp PROMPT "Limpar" SIZE nTamBtn, 013 OF oDlgEspe ACTION(fLimpar())     PIXEL
		@ (nJanAltu/2)-19, (nJanLarg/2)-((nTamBtn*3)+12) BUTTON oBtnCanc PROMPT "Cancelar" SIZE nTamBtn, 013 OF oDlgEspe ACTION(fCancela())     PIXEL
		@ (nJanAltu/2)-19, (nJanLarg/2)-((nTamBtn*4)+15) BUTTON oBtnConf PROMPT "Visualizar" SIZE nTamBtn, 013 OF oDlgEspe ACTION(fVisualiza())     PIXEL
			//nOpcA:=AxVisual( cAlias, nReg, nOpc,IIF(Len(aCpos)>0,aCpos,Nil),,,,aButtons)
			//ACTIVATE MSDIALOG oDlgFTR ON INIT EnchoiceBar( oDlgFTR, { || FTR->(DbGoTo(aRecnos[n])), AxVisual("FTR",,4) }
			
			//AxVisual('DTX',DTX->(Recno()),2),.F.)
		
		oMsNew:oBrowse:SetFocus()
	//Ativando a janela
	ACTIVATE MSDIALOG oDlgEspe CENTERED
	
	RestArea(aArea)

If Alltrim(FunName()) == "zConsEsp"
	Return(__cRetorn)
Else
	Return lRetorn
EndIf

/*---------------------------------------------------------------------*
 | Func:  fCriaMsNew                                                   |
 | Autor: Denis Guedes                                                |
 | Data: 10/07/2017                                                   |
 | Desc:  Função para criar a estrutura da MsNewGetDados               |
 | Obs.:  /                                                            |
 *---------------------------------------------------------------------*/
Static Function fCriaMsNew()
	Local aAreaX3 := SX3->(GetArea())
	Local cQuery  := ""
	Local nAtual  := 0
	//Zerando o cabeçalho e a estrutura
	aHeadAux := {}
	aColsAux := {}
	
	//Monta a consulta e pega a estrutura
	//cQuery := cConsSQL
	cQuery := cCONSSQLM
	
	//Group By - Somente se for uma cláusula GROUP BY válida (deve conter nome de campo)
	//Ignora se for apenas um código de produto digitado pelo usuário
	If !Empty(cAgrup) .And. ("_" $ cAgrup .Or. Upper(cAgrup) == "GROUP BY")
		If !("GROUP BY" $ Upper(cAgrup))
			cQuery += " GROUP BY " + cAgrup + STR_PULA
		Else
			cQuery += cAgrup + STR_PULA
		EndIf
	EndIf
	
	//Order By
	cQuery += " ORDER BY "	+ STR_PULA
	If !Empty(cOrder)
		cQuery += "   "+cOrder
	Else
		cQuery += "   "+cCampoRet
	EndIf
	TCQuery cQuery New Alias "QRY_DAD"
	aStruAux := QRY_DAD->(DbStruct())
	QRY_DAD->(DbCloseArea())
	
	//Percorrendo os campos
	For nAtual := 1 To Len(aStruAux)
		cCampoAtu := aStruAux[nAtual][1]
	
		//Se o campo existir
		If FWSX3Util():GetDescription(AllTrim(cCampoAtu)) <> ''
			//Cabeçalho ...	Titulo									Campo		Mask														Tamanho									Dec										Valid	Usado	Tip									F3	CBOX
			aAdd(aHeadAux,{	GetSX3Cache(cCampoAtu, "X3_TITULO"),	cCampoAtu,	PesqPict(GetSX3Cache(cCampoAtu, "X3_ARQUIVO"), cCampoAtu),	GetSX3Cache(cCampoAtu, "X3_TAMANHO"),	GetSX3Cache(cCampoAtu, "X3_DECIMAL"),	".F.",	".F.",	GetSX3Cache(cCampoAtu, "X3_TIPO"),	"",	""})
			
			//Se o campo atual for retornar, aumenta o tamanho do retorno
			If cCampoAtu $ cCampoRet
				nTamanRet += GetSX3Cache(cCampoAtu, "X3_TAMANHO")
			EndIf
		Else
			//Cabeçalho ...	Titulo									Campo		Mask	Tamanho					Dec						Valid	Usado	Tip						F3	CBOX
			aAdd(aHeadAux,{	Capital(StrTran(cCampoAtu, '_', ' ')),	cCampoAtu,	"",		aStruAux[nAtual][3],	aStruAux[nAtual][4],	".F.",	".F.",	aStruAux[nAtual][2],	"",	""})
			
			//Se o campo atual for retornar, aumenta o tamanho do retorno
			If cCampoAtu $ cCampoRet
				nTamanRet += aStruAux[nAtual][3]
			EndIf
		EndIf
	Next
	
	RestArea(aAreaX3)
Return
/*---------------------------------------------------------------------*
 | Func:  fPopula                                                      |
 | Autor: Denis Guedes                                                |
 | Data:  10/07/2017                                                   |
 | Desc:  Função que popula a tabela auxiliar da MsNewGetDados         |
 | Obs.:  /                                                            |
 *---------------------------------------------------------------------*/

Static Function fPopula()

	Local cQuery := ""
	Local nAtual := 0
	Local nAtual2 := 0
	aColsAux :={}
	nCampAux := 1
	//Faz a consulta
	//cQuery := cConsSQL + STR_PULA
	cQuery := cConsSQLM + STR_PULA
	
	//Se tiver Filtro
	
	If !Empty(cGetPesq1) .Or. !Empty(cGetPesq2) .Or. !Empty(cGetPesq3) .Or. !Empty(cGetPesq4)
		If 'WHERE' $ cQuery
			cQuery += "   AND "
			lPrimeiro := .T.
		Else
			cQuery += "   WHERE "
		EndIf
		cQuery += " ( "
		
			
		//For nAtual := 2 To Len(aStruAux)-2 // -2 para Desconsiderar o Recno
		For nAtual := 1 To Len(aCampos)
			
			//cCampoAtu := aStruAux[nAtual][1] 
			cCampoAtu := aCampos[nAtual]
			
			//cGetPesq := "cGetPesq"+STRZERO(nAtual-1,1)
			cGetPesq := "cGetPesq"+STRZERO(nAtual,1)
			
			aStruAux2 := StrTokArr(&(cGetPesq)," ")
			
			If Len(aStruAux2) >0
				//If nAtual < Len(aStruAux) .And. lPrimeiro
				If /*nAtual <= Len(aCampos) .And.*/ lPrimeiro
					lPrimeiro := .F.
				Else
					cQuery += 	" AND  "
				EndIf
			EndIf
				
			For nAtual2 := 1 To Len(aStruAux2)
				cPesq1 := aStruAux2[nAtual2]
					
					//If aStruAux[nAtual][2] == 'C'
						cQuery += " UPPER("+cCampoAtu+") LIKE  "
					//EndIf
					cQuery += " '%" + Upper(Alltrim(cPesq1)) + "%'   "
				
				If nAtual2 < Len(aStruAux2)
					cQuery += 	" AND  "
				EndIf
			
			Next
				
		
		Next
	Endif	
		
	If !Empty(cGetPesq1) .Or. !Empty(cGetPesq2) .Or. !Empty(cGetPesq3) .Or. !Empty(cGetPesq4)
		cQuery := SubStr(cQuery, 1, Len(cQuery)-2)
		cQuery += ")"+STR_PULA
	EndIf
	
	//Group By
	If !Empty(cAgrup)
		cQuery += cAgrup + STR_PULA
	EndIf
	
	//Order By
	cQuery += " ORDER BY "	+ STR_PULA
	If !Empty(cOrder)
		cQuery += "   "+cOrder
	Else
		cQuery += "   "+cCampoRet
	EndIf

	TCQuery cQuery New Alias "QRY_DAD"
	
	//Percorrendo a estrutura, procurando campos de data
	For nAtual := 1 To Len(aHeadAux)
		//Se for data
		If aHeadAux[nAtual][8] == "D"
			TCSetField('QRY_DAD', aHeadAux[nAtual][2], 'D')
		//Se for data
		ElseIf aHeadAux[nAtual][8] == "N"
			TCSetField('QRY_DAD', aHeadAux[nAtual][2], 'N', aHeadAux[nAtual][4], aHeadAux[nAtual][5])
		EndIf
	Next
	
	//Enquanto tiver dados
	While ! QRY_DAD->(EoF())
		nCampAux := 1
		aAux := {}
		//Percorrendo os campos e adicionando no acols e com o delet
		For nAtual := 1 To Len(aStruAux)
			cCampoAtu := aStruAux[nAtual][1]
			
			If aStruAux[nAtual][2] $ "N;D"
				aAdd(aAux,  &("QRY_DAD->"+cCampoAtu) )
			Else
				aAdd(aAux, cValToChar( &("QRY_DAD->"+cCampoAtu) ))
			EndIf
		Next
		aAdd(aAux, .F.)
	
		aAdd(aColsAux, aClone(aAux))
		QRY_DAD->(DbSkip())
	EndDo
	QRY_DAD->(DbCloseArea())
	
	//Se não tiver dados, adiciona linha em branco
	If Len(aColsAux) == 0
		aAux := {}
		
		//Percorrendo os campos e adicionando no acols e com o delet
		For nAtual := 1 To Len(aStruAux)
			aAdd(aAux, '')
		Next
		aAdd(aAux, .F.)
	
		aAdd(aColsAux, aClone(aAux))
	EndIf
	
	//Posiciona no topo e atualiza grid
	oMsNew:SetArray(aColsAux)
	oMsNew:oBrowse:Refresh()
Return
/*---------------------------------------------------------------------*
 | Func:  fConfirm                                                     |
 | Autor: Denis Guedes                                                |
 | Data: 10/07/2017                                                   |
 | Desc:  Função de confirmação da rotina                              |
 | Obs.:  /                                                            |
 *---------------------------------------------------------------------*/
Static Function fConfirm()
	Local aAreaX3 := SX3->(GetArea())
	Local cAux := ""
	Local aColsNov := oMsNew:aCols
	Local nLinAtu  := oMsNew:nAt
	Local nAtual
	//Percorrendo os campos
	For nAtual := 1 To Len(aHeadAux)
		cCampoAtu := aHeadAux[nAtual][2]
	
		//Se o campo atual for retornar, soma com o auxiliar
		If cCampoAtu $ cCampoRet
			cAux += aColsNov[nLinAtu][nAtual]
		EndIf
	Next
	//Setando o retorno conforme auxiliar e finalizando a tela
	lRetorn := .T.
	__cRetorn := cAux
	
	//Se tiver retorno
	If Len(__cRetorn) != 0
		//Se o tamanho for menor, adiciona
		If Len(__cRetorn) < nTamanRet
			__cRetorn += Space(nTamanRet - Len(__cRetorn))
		
		//Senão se for maior, diminui
		ElseIf Len(__cRetorn) > nTamanRet
			__cRetorn := SubStr(__cRetorn, 1, nTamanRet)
		EndIf
	EndIf
	
	oDlgEspe:End()
	RestArea(aAreaX3)
Return()
/*---------------------------------------------------------------------*
 | Func:  fLimpar                                                      |
 | Autor: Denis Guedes                                                |
 | Data: 10/07/2017                                                   |
 | Desc:  Função que limpa os dados da rotina                          |
 | Obs.:  /                                                            |
 *---------------------------------------------------------------------*/
Static Function fLimpar()
	//Zerando gets
	cGetPesq1 := Space(100)
	cGetPesq2 := Space(100)
	cGetPesq3 := Space(100)
	cGetPesq4 := Space(100)
	oGetPesq:Refresh()
	//Atualiza grid
	fPopula()
	
	//Setando o foco na pesquisa
	oGetPesq:SetFocus()
Return
/*---------------------------------------------------------------------*
 | Func:  fCancela                                                     |
 | Autor: Denis Guedes                                                |
 | Data: 10/07/2017                                                   |
 | Desc:  Função de cancelamento da rotina                             |
 | Obs.:  /                                                            |
 *---------------------------------------------------------------------*/
Static Function fCancela()
	//Setando o retorno em branco e finalizando a tela
	lRetorn := .F.
	__cRetorn := Space(nTamanRet)
	oDlgEspe:End()
Return
/*---------------------------------------------------------------------*
 | Func:  fVldPesq                                                     |
 | Autor: Denis Guedes                                                |
 | Data: 10/07/2017                                                   |
 | Desc:  Função que valida o campo digitado                           |
 | Obs.:  /                                                            |
 *---------------------------------------------------------------------*/
Static Function fVldPesq()
	Local lRet := .T.
	
	//Se tiver apóstrofo ou porcentagem, a pesquisa não pode prosseguir
	If "'" $ cGetPesq1 .Or. "%" $ cGetPesq1 .Or. "'" $ cGetPesq2 .Or. "%" $ cGetPesq2 .Or. "'" $ cGetPesq3 .Or. "%" $ cGetPesq3 .Or. "'" $ cGetPesq4 .Or. "%" $ cGetPesq4
		lRet := .F.
		MsgAlert("<b>Pesquisa inválida!</b><br>A pesquisa não pode ter <b>'</b> ou <b>%</b>.", "Atenção")
	EndIf
	
	//Se houver retorno, atualiza grid
	If lRet
		fPopula()
	EndIf
Return lRet

Static Function fVisualiza()
	Local aAreaX3 := SX3->(GetArea())
	Local nRecno := 0
	Local aColsNov := oMsNew:aCols
	Local nLinAtu  := oMsNew:nAt
	Local nAtual
	//Percorrendo os campos
	For nAtual := 1 To Len(aHeadAux)
		cCampoAtu := aHeadAux[nAtual][2]
	
		If cCampoAtu $ cCampoRecno
			nRecno := aColsNov[nLinAtu][nAtual]
		EndIf
	Next
	
	If nRecno > 0
			
		A010Visul('SB1',SB1->(DbGoTo(nRecno)),2)
				
	EndIf
	
	oDlgEspe:End()
	RestArea(aAreaX3)
Return

Static Function fConsulta()
	Local aAreaX3 := SX3->(GetArea())
	Local nRecno := 0
	Local aColsNov := oMsNew:aCols
	Local nLinAtu  := oMsNew:nAt
	Local nAtual
	//Percorrendo os campos
	For nAtual := 1 To Len(aHeadAux)
		cCampoAtu := aHeadAux[nAtual][2]
	
		If cCampoAtu $ cCampoRecno
			nRecno := aColsNov[nLinAtu][nAtual]
		EndIf
	Next
	
	If nRecno > 0
			
		//SB1->(DbGoTo(nRecno))

		U_TM99C02(nRecno)
				
	EndIf
	
	//oDlgEspe:End()
	//RestArea(aAreaX3)
Return



Static Function fPesqGoogle()
Local oDlg
	Local oWebChannel
	Local oWebEngine
	Local aSize			:=    {}
	Local aOpc			:= {"Visualizar no Navegador", "Visualizar no Sistema", "Cancelar"} // "Visualizar no Navegador" ## "Visualizar no Sistema" ## "Cancelar"
	Local cPathLoc		:= GetTempPath(.T.)
	Local cPesq			:= cGetPesq1 + " " + cGetPesq2 + " " + cGetPesq3 + " " + cGetPesq4
	Local cPath			:= "https://www.google.com.br/search?q="+cPesq+"&hl=pt-BR&tbm=isch" 
	Local lConnected	:= .T.
	Local nPort			:= 00000
	Local nOpc			:= 1
	Local lRet			:= .T.
	

	nOpc := Aviso("Atenção", "Como deseja visualizar sua pesquisa?", aOpc, 2) //"Atenção" ## "Como deseja visualizar o arquivo gerado?"

	
	// CASO O ARQUIVO NÃO TENHA SIDO GERADO TENTA GERAR NOVAMENTE.	
	If nOpc <> Len(aOpc)
	
		

		
	
		If nOpc == 1
			ShellExecute( 'Open', cPath, "", "", 2 )
		ElseIf nOpc == 2
			oWebChannel := TWebChannel():New()
			nPort       := oWebChannel:connect() // Efetua conexão e retorna a porta do WebSocket
			lConnected  := oWebChannel:lConnected
			
			If lConnected
				
				aSize := FWGetDialogSize( oMainWnd )
				
				DEFINE MSDIALOG oDlg TITLE "Google" FROM aSize[1], aSize[2] TO aSize[3], aSize[4] PIXEL 	//"Punição"
				
				oWebEngine := TWebEngine():New(oDlg, 0, 0, 100, 100,, nPort)
				oWebEngine:navigate(cPath)
				oWebEngine:Align := CONTROL_ALIGN_ALLCLIENT
				
				ACTIVATE DIALOG oDlg CENTERED 
				FreeObj(oWebEngine)
				FreeObj(oWebChannel)
			Else
				AtShowLog("Erro de conexão" + CRLF + cPath ,"AT440VisForm",,,,.F.) //"Erro na conexão do WebSocket, porta não encontrada, arquivo gerado. Para visualizar entre no caminho: "
				FreeObj(oWebChannel)
			EndIf
		EndIf

	EndIf




Return 
