extends RefCounted
const ITENS = ["Doca","Porta-paletes","Esteira","Empilhadeira","Escritório","Computador","Segurança","Sistema fiscal","Ampliação"]
const CUSTOS = [5300,950,1700,3700,2200,600,1200,1500,4500]
const ESPACO = [28,6,10,8,12,1,1,0,20]
const CARGOS = ["Auxiliar","Conferente","Separador","Operador de empilhadeira","Motorista","Supervisor","Gerente","Administrativo","Assistente fiscal","Manutenção","Operador de paleteira","Motociclista","Estoquista","Analista financeiro"]
const SALARIOS = [1750,2080,1900,2450,2740,3150,3900,2050,3200,2460,2180,2160,1920,2950]
const NOMES = ["Lia","Márcia","Téo","Davi","Caio","Joana","Nina","Bia","Zeca","Luz","Raul","Sofia","Gil","Elisa"]
const SERVICOS = ["Comércio eletrônico","Correspondência","Pequenas encomendas","Varejo","Carga comercial","Carga industrial","Contrato empresarial","Armazenagem","Transferência"]
const CLIENTES = ["Vela Boreal","Papel do Estuário","Girassol Azul","Bazar Coralim","Atlante Sul","Aço da Lua","Ribeira Sete","Baía Norte","Cais do Sol"]
const VALOR = [34,22,29,37,45,59,46,31,38]
const DIAS = [0,0,1,5,7,15,30,5,0]
var unidades:Dictionary={}
var equipe:Array=[]
var envios:Array=[]
var contrato:=0
var reputacao:=55
var mercado:=1.0

func _init():
	unidades[0]=nova(false,0)
	for k in [0,1,2,3,4,5,7]:
		contratar(k)

func nova(propria:bool,dia:int)->Dictionary:
	return {"planta":[],"propria":propria,"inicio":dia,"equip":[0,0,0,0,0,0,0,0,0],"ocupado":0,"volume":[],"producao":0.0,"valor":0,"estado":100,"receita":0}

func contratar(k:int):
	equipe.append({"andar":0,"prioridade":1,"habilitado":true,"tarefas":0,"qualificacoes":([0,1,2,12] if k==0 else ([4,11] if k==4 else [k])),"nome":NOMES[k]+(" "+str(equipe.size()) if tem(k) else ""),"cargo":k,"salario":SALARIOS[k],"jornada":8,"xp":0.0,"nivel":1,"fadiga":0.0,"satisfacao":88.0,"afastado":0,"vivo":true,"curso":0})

func tem(k:int)->bool:
	for e in equipe:
		if e.cargo==k and e.vivo and e.afastado<=0: return true
	return false

func folha()->int:
	var v:=0
	for e in equipe:
		if e.vivo: v+=e.salario
	return v

func capacidade(g:Dictionary,i:int)->int:
	var e:Array=unidades[i].equip
	return g.capacidade+e[1]*64+e[8]*40

func limite(g:Dictionary,i:int,k:int)->bool:
	var s:Dictionary=unidades[i]
	if k==8: return (s.equip[8]+1)*20<=g.expansao and s.propria and not g.bloqueado
	if k in [6,7] and s.equip[k]>0: return false
	if k==0 and s.equip[k]>=maxi(1,g.docas):return false
	return s.ocupado+ESPACO[k]<=area_util(g,i)+s.equip[8]*20

func ritmo()->float:
	var eq:Array=unidades[0].equip
	var taxa:=0.0
	for e in equipe:
		if e.vivo and e.afastado<=0:
			taxa+=(1.0+0.045*(e.nivel-1))*(0.8+0.0025*e.satisfacao-e.fadiga*0.0016)
	return clampf(taxa/7.14,0.5,1.32)*(1+0.05*eq[0]+0.03*eq[1]+0.09*eq[2]+0.08*eq[3]+0.03*eq[4]+0.02*eq[5])*maxf(0.6,unidades[0].estado*0.01)

func atualizar(dia:int):
	mercado=1+0.08*sin(dia*1.4)+0.001*(reputacao-50)-(0.015 if dia%2 else 0.035)
	for e in equipe:
		if not e.vivo: continue
		if e.afastado>0:
			e.afastado-=1
			continue
		e.xp+=e.jornada
		e.fadiga=clampf(e.fadiga+e.jornada*1.4-10,0,100)
		e.satisfacao=clampf(e.satisfacao+1.0-e.fadiga*0.03,30,100)
		e.nivel=mini(5,1+int(e.xp/100)+e.curso)
	for s in unidades.values():
		s.estado=maxi(50,s.estado-(0 if tem(9) or dia%3 else 1))

func valor(g:Dictionary,i:int,dia:int)->int:
	var s:Dictionary=unidades[i]
	return roundi((g.compra*(1.0+0.0002*(dia-s.inicio)) if s.propria else 0)+s.valor*maxf(0.35,1-(dia-s.inicio)*0.00055)*s.estado/100.0)

func area_util(g:Dictionary,i:int)->int:
	return int(g.area*(0.23 if i==0 else 0.48))

