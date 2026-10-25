HA$PBExportHeader$w_middleman_report_card.srw
forward
global type w_middleman_report_card from w_sheet
end type
type cb_1 from commandbutton within w_middleman_report_card
end type
type pb_load_percent from u_pb within w_middleman_report_card
end type
type pb_sum_plan from u_pb within w_middleman_report_card
end type
type sle_load_percent from singlelineedit within w_middleman_report_card
end type
type st_load_percent from statictext within w_middleman_report_card
end type
type sle_sum_plan from singlelineedit within w_middleman_report_card
end type
type st_sum_plan from statictext within w_middleman_report_card
end type
type sle_add_ag from singlelineedit within w_middleman_report_card
end type
type st_add_ag from statictext within w_middleman_report_card
end type
type p_show_agr from picture within w_middleman_report_card
end type
type p_10 from picture within w_middleman_report_card
end type
type cb_delete_list from u_cb within w_middleman_report_card
end type
type p_6 from picture within w_middleman_report_card
end type
type p_5 from picture within w_middleman_report_card
end type
type p_4 from picture within w_middleman_report_card
end type
type p_3 from picture within w_middleman_report_card
end type
type p_2 from picture within w_middleman_report_card
end type
type p_1 from picture within w_middleman_report_card
end type
type cbx_test from checkbox within w_middleman_report_card
end type
type cb_summ from u_cb within w_middleman_report_card
end type
type cbx_report_new from checkbox within w_middleman_report_card
end type
type cbx_group from checkbox within w_middleman_report_card
end type
type cb_find from u_cb within w_middleman_report_card
end type
type cb_delete from u_cb within w_middleman_report_card
end type
type cb_save from u_cb_save within w_middleman_report_card
end type
type cb_email from u_cb within w_middleman_report_card
end type
type cb_file from u_cb within w_middleman_report_card
end type
type cb_close from u_cb_cancel within w_middleman_report_card
end type
type dw_list from u_dw within w_middleman_report_card
end type
type p_7 from picture within w_middleman_report_card
end type
type p_9 from picture within w_middleman_report_card
end type
type cbx_dvou from checkbox within w_middleman_report_card
end type
type dw_set_stamp from u_dw within w_middleman_report_card
end type
type cbx_wp from checkbox within w_middleman_report_card
end type
type dw_card from u_dw within w_middleman_report_card
end type
type rb_direktor from radiobutton within w_middleman_report_card
end type
type rb_detail_policy from radiobutton within w_middleman_report_card
end type
type dw_audit from u_dw within w_middleman_report_card
end type
type dw_cdp_list from u_dw within w_middleman_report_card
end type
type cb_show_agr from u_cb within w_middleman_report_card
end type
type gb_osago from groupbox within w_middleman_report_card
end type
type dw_1 from u_dw within w_middleman_report_card
end type
end forward

global type w_middleman_report_card from w_sheet
boolean visible = false
integer x = 214
integer y = 221
integer width = 4384
integer height = 2512
boolean ib_disableclosequery = true
event type integer ue_change_for_cb ( )
cb_1 cb_1
pb_load_percent pb_load_percent
pb_sum_plan pb_sum_plan
sle_load_percent sle_load_percent
st_load_percent st_load_percent
sle_sum_plan sle_sum_plan
st_sum_plan st_sum_plan
sle_add_ag sle_add_ag
st_add_ag st_add_ag
p_show_agr p_show_agr
p_10 p_10
cb_delete_list cb_delete_list
p_6 p_6
p_5 p_5
p_4 p_4
p_3 p_3
p_2 p_2
p_1 p_1
cbx_test cbx_test
cb_summ cb_summ
cbx_report_new cbx_report_new
cbx_group cbx_group
cb_find cb_find
cb_delete cb_delete
cb_save cb_save
cb_email cb_email
cb_file cb_file
cb_close cb_close
dw_list dw_list
p_7 p_7
p_9 p_9
cbx_dvou cbx_dvou
dw_set_stamp dw_set_stamp
cbx_wp cbx_wp
dw_card dw_card
rb_direktor rb_direktor
rb_detail_policy rb_detail_policy
dw_audit dw_audit
dw_cdp_list dw_cdp_list
cb_show_agr cb_show_agr
gb_osago gb_osago
dw_1 dw_1
end type
global w_middleman_report_card w_middleman_report_card

type variables
BOOLEAN								ib_dvou
Boolean			ib_ar				// SYBASE-17691  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 11.02.2026
//SoapConnection 					conn 
//dj_documentupdateservice		ws_acc
string is_rawFilter='macrotype > 0'
boolean ib_need_save=false
decimal{0} idec_add_ag, idec_repid
dec{3}     idec_load_percent=0
dec{2}     idec_sum_plan=0

datastore ids_payments	// SYBASE-17221
window iw_paiments

u_dw  idw_Parent

end variables

forward prototypes
public subroutine of_fill_edo ()
public function integer of_fill_confirm (decimal ad_rep_id)
public function integer uf_get_sign (decimal adec_dover_id)
public function integer uf_get_sign_ao (decimal adec_dover_id)
public function integer uf_updateentityrequest (integer del)
public subroutine of_audit ()
public function long uf_get_stamp ()
public function integer uf_set_stamp ()
public function boolean uf_is_dvou ()
public function long uf_extract_dvou ()
public subroutine uf_save_as_excel (datastore ads)
public function integer uf_check_spetial_right ()
public function string uf_get_filter_ag ()
public subroutine uf_analise_commissions ()
public function integer uf_refresh_parentwindow (decimal ad_plan, decimal ad_load_percent, decimal ad_rep_sum, decimal ad_premium_sum)
public subroutine uf_set_sum_plan_backcolor (decimal adec_sum_plan, decimal adec_pp_sum)
public function integer uf_check_rep_state (string a_action, ref string ar_rep_state_new)
end prototypes

event type integer ue_change_for_cb();//SYBASE-19051 $$HEX15$$1f0440043e043204350440043a0430042000260411042000200424042000$$ENDHEX$$2026 04.2026 20260317 Gronskiy
int li_res = 0

If gnv_app.ib_change_for_cb Then li_res = 1
If li_res = 0 Then return li_res

If dw_card.dataobject = "d_ais_report_card" Then	//$$HEX9$$1504410442044c0420003504490435042000$$ENDHEX$$d_ais_report_card_ar?
	dw_card.dataobject = "d_ais_report_card_cb"
End If
dw_card.settransobject(sqlca)

//$$HEX22$$120438043404200030043a044204300420000900090009000900090009000900090009000900090009000900$$ENDHEX$$- footer
//$$HEX3$$470435043a04$$ENDHEX$$-$$HEX5$$31043e043a0441042000$$ENDHEX$$"$$HEX32$$1f0435044704300442044c042000410420003304400443043f043f04380440043e0432043a043e04390420003f043e0420003f043e043b043804410430043c04$$ENDHEX$$"
cbx_group.visible = false
//$$HEX4$$2004300441044704$$ENDHEX$$. $$HEX18$$3f043504400438043e043404200009000900090009000900090009000900090009000900$$ENDHEX$$- footer
//$$HEX23$$220438043f0420003e04420447043504420430042000090009000900090009000900090009000900090009000900$$ENDHEX$$- footer
//$$HEX1$$2104$$ENDHEX$$/F $$HEX17$$3a043e04340420000900090009000900090009000900090009000900090009000900$$ENDHEX$$- footer
//$$HEX26$$21044204300442044c044f04200031044e0434043604350442043004200009000900090009000900090009000900090009000900$$ENDHEX$$- footer
//$$HEX23$$220438043f0420003e043f043b04300442044b042000090009000900090009000900090009000900090009000900$$ENDHEX$$- footer
//$$HEX20$$1f0411041e042e041b04200009000900090009000900090009000900090009000900090009000900$$ENDHEX$$- footer
//$$HEX3$$470435043a04$$ENDHEX$$-$$HEX5$$31043e043a0441042000$$ENDHEX$$"$$HEX11$$1504410442044c0420003f0435044704300442044c04$$ENDHEX$$"
dw_set_stamp.visible = false
//$$HEX3$$470435043a04$$ENDHEX$$-$$HEX5$$31043e043a0441042000$$ENDHEX$$"$$HEX41$$1e0442043e043104400430043604300442044c0420003a043e043b043e043d043a0438042000410420003d0430044704380441043b0435043d043d043e04390420003f04400435043c043804350439042000$$ENDHEX$$/ $$HEX9$$3a043e043c04380441044104380435043904$$ENDHEX$$
cbx_wp.visible = false
//$$HEX39$$14043e0432043504400435043d043d043e04410442044c04200034043504390441044204320443043504420420003204200038043d04420435044004320430043b04350420000900090009000900$$ENDHEX$$- footer
//$$HEX24$$1004430434043804420420003e0442044704350442043004200009000900090009000900090009000900090009000900$$ENDHEX$$- footer
//$$HEX30$$1b043e04330438043d0420003f043e04340442043204350440043404380432044804350433043e042000090009000900090009000900090009000900$$ENDHEX$$- footer
//$$HEX7$$3a043d043e043f043a0430042000$$ENDHEX$$"$$HEX5$$1d043004390442043804$$ENDHEX$$" 											- footer
p_7.visible = false
p_9.visible = false
cbx_dvou.visible = false

//$$HEX19$$21043f043e0441043e04310420003f043504400435044704380441043b0435043d0438044f04$$ENDHEX$$
dw_list.object.sale_accept.visible = false
dw_list.object.sale_accept_t.visible = false
//$$HEX6$$1a0432043804420420001004$$ENDHEX$$7
dw_list.object.coll_info.visible = false
dw_list.object.coll_info_t.visible = false
//$$HEX6$$1f043b043004420435043604$$ENDHEX$$
dw_list.object.paym_info.visible = false
dw_list.object.paym_info_t.visible = false
//$$HEX14$$21044204300442044c044f04200031044e0434043604350442043004$$ENDHEX$$
dw_list.object.department_code.visible = false
dw_list.object.department_code_t.visible = false
//mis_ag_id
dw_list.object.ais_commission_ag_id.visible = false
dw_list.object.ais_commission_ag_id_t.visible = false
//$$HEX6$$220438043f04200010041404$$ENDHEX$$
dw_list.object.ais_entity_basis_basis_type_id.visible = false
dw_list.object.ais_entity_basis_basis_type_id_t.visible = false
//Com Type
dw_list.object.com_type.visible = false
dw_list.object.com_type_t.visible = false
//Flag Official
dw_list.object.flag_official.visible = false
dw_list.object.flag_official_t.visible = false
//Insure Kind
dw_list.object.cf_dvou.visible = false
dw_list.object.cf_dvou_t.visible = false
//DVOU
dw_list.object.cf_dvou.visible = false
dw_list.object.cf_dvou_t.visible = false

return li_res
end event

public subroutine of_fill_edo ();Any									al_CdpDocument[]
Long									ll_ii, ll_rows, ll_new_row			

CdpSimpleDocument				luo_document[]

CdpEntityBuilderCutRequest		luo_request

Pointer 								OldPointer 
n_cst_cdp_ws 						lo_cdp_ws

//$$HEX26$$1e0431044a0435043a04420420003f043004400430043c043504420440043e0432042000370430043f0440043e04410430042000$$ENDHEX$$WebService
luo_request = CREATE CdpEntityBuilderCutRequest
	
luo_request.entitykey 	= dw_card.GetItemstring( 1, 'cdp_key')

//WebService $$HEX11$$34043b044f0420004704420435043d0438044f042000$$ENDHEX$$CDP
lo_cdp_ws = CREATE n_cst_cdp_ws

OldPointer = SetPointer(HourGlass!)
	
If ( lo_cdp_ws.of_init(  gnv_app.of_getappinifile( ) ) = 1 ) Then
	// $$HEX6$$12044b0437043e0432042000$$ENDHEX$$WebService CDP
	al_CdpDocument = lo_cdp_ws.of_cdp( luo_request )
	If ( Not ( IsNull( al_CdpDocument ) ) ) Then 
		luo_document	= al_CdpDocument
		ll_rows = UpperBound( luo_document )			
			
		dw_cdp_list.SetRedraw( False )
		dw_cdp_list.Reset( )

		For ll_ii = 1 to ll_rows
			ll_new_row = dw_cdp_list.InsertRow( 0 )
			dw_cdp_list.Setitem( ll_new_row, 	'entitytype',  				luo_document[ll_ii].entitytype  				)
			dw_cdp_list.Setitem( ll_new_row, 	'documenttype',  			luo_document[ll_ii].documenttype  		)
			dw_cdp_list.Setitem( ll_new_row, 	'documentkey',  			luo_document[ll_ii].documentkey  			)
			dw_cdp_list.Setitem( ll_new_row, 	'documentlink',  			luo_document[ll_ii].documentlink  			)
			dw_cdp_list.Setitem( ll_new_row, 	'documentnumber',		luo_document[ll_ii].documentnumber  	)
			dw_cdp_list.Setitem( ll_new_row, 	'creationdate',				luo_document[ll_ii].creationdate  			)
			dw_cdp_list.Setitem( ll_new_row, 	'processedstatus',			luo_document[ll_ii].processedstatus 		)
			dw_cdp_list.Setitem( ll_new_row, 	'processeddate',			luo_document[ll_ii].processeddate 		)
			dw_cdp_list.Setitem( ll_new_row, 	'incomedate',				luo_document[ll_ii].incomedate 			)
		Next	
		
		dw_cdp_list.X 			= 338
		dw_cdp_list.Y 			= 220
		dw_cdp_list.Width 	= 3506
		dw_cdp_list.Height 	= 928

		dw_cdp_list.Visible 	= True
		dw_cdp_list.SetSort("documentkey A")
		dw_cdp_list.Sort()
		dw_cdp_list.SetRedraw(true)

	End If			
End If	

DESTROY lo_cdp_ws	
DESTROY luo_request
SetPointer( OldPointer)

end subroutine

public function integer of_fill_confirm (decimal ad_rep_id);datastore	lds

if nvl(ad_rep_id, 0 ) = 0 Then return -1

lds = create datastore

lds.DataObject = "d_confirm"
lds.Settransobject( sqlca )
lds.Retrieve(ad_rep_id)

if lds.RowCount() > 0 Then
	dw_card.SetItem( 1,"confirm_name", lds.GetItemString(1,"login") )
	dw_card.SetItem( 1,"confirm_date", lds.GetItemDateTime(1,"log_date") )
end if	

destroy lds

Return 1
end function

public function integer uf_get_sign (decimal adec_dover_id);//$$HEX43$$240443043d043a04460438044f0420003e0431043d043e0432043b044f0435044204200041043f04380441043e043a0420003f043e0434043f043804410430043d0442043e04320420003e0442044704350442043004$$ENDHEX$$
//$$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 26.12.2011 $$HEX1$$3304$$ENDHEX$$. Sybase - 722
//Mod: Balabanov R.V. 23.05.2012 -- SYBASE-1032
//adec_dover_id = -1 - c$$HEX18$$44043e0440043c04380440043e043204300442044c04200041043f04380441043e043a04$$ENDHEX$$, $$HEX20$$3a043e043d043a044004350442043d043e043504200037043d043004470435043d04380435042000$$ENDHEX$$- $$HEX30$$3204350440043d04430442044c042000340430043d043d044b04350420003f043e04200034043e0432043504400435043d043d043e04410442043804$$ENDHEX$$
long ll_ret, ll_col
datetime ldt_date_from, ldt_date_to, ldt_date_sign
string ls_budget
decimal{0} ldec_company //$$HEX20$$1f043e0420003f04380441044c043c0443042000370430043a0430043704470438043a0430042000$$ENDHEX$$- $$HEX61$$43044704350442042000440438043b04380430043b04300420003a043e043c043f0430043d043804380420003f044004380420003f043e04380441043a04350420003f043e043a0430042000380441043f043e043b044c0437043e043204300442044c0441044f0420003d043504200031044304340435044204$$ENDHEX$$
decimal{0} ldec_fix_poln // $$HEX24$$17043d043004470435043d0438043504200038043704200041043f044004300432043e0447043d0438043a0430042000$$ENDHEX$$ref_fixed_polnomoch, $$HEX39$$3f043e0420003a0430043a043e043c04430420003f043e043b043d043e043c043e04470438044e04200044043e0440043c043804400443043504420441044f04200041043f04380441043e043a04$$ENDHEX$$. $$HEX4$$10043a0442044b04$$ENDHEX$$-$$HEX7$$1e0442044704350442044b042000$$ENDHEX$$= 1
datawindowchild ldwc
if dw_card.rowcount( ) < 1 then return -1
dw_card.accepttext( )
ll_col = dw_card.getcolumn( )
dw_card.setcolumn( 1)
dw_card.setcolumn( ll_col)
ldec_company = -1 //$$HEX11$$1204410435042000440438043b04380430043b044b04$$ENDHEX$$
ldt_date_from = nvl(dw_card.object.find_date_from[1], datetime(today()))
ldt_date_to = nvl(dw_card.object.find_date_to[1], datetime(today()))
ls_budget = nvl(dw_card.object.department_code[1],'')
SetNull(ldt_date_sign)
ldec_fix_poln = 1
if ldt_date_from > ldt_date_to then
	MessageBox('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$','$$HEX40$$1d0435043204350440043d044b04390420003404380430043f04300437043e043d04200034043004420420003f043e04380441043a04300420003f043e0434043f043804410430043d0442043e043204$$ENDHEX$$')
return -1
end if
ll_ret = dw_card.getchild( 'id_dover', ldwc)
if ll_ret < 0 then return -1
ldwc.settransobject(sqlca)
ldwc.reset( )
ll_ret = ldwc.retrieve(adec_dover_id, ldec_company, ldec_fix_poln, ldt_date_sign, ls_budget, ldt_date_from, ldt_date_to) //ls_budget,ldt_date_from, ldt_date_to, ldec_company, adec_dover_id - $$HEX19$$380437043c0435043d0435043d04300420003f0440043e044604350434044304400430042000$$ENDHEX$$- $$HEX33$$380437043c0435043d0435043d0420003d04300431043e0440042000320445043e0434043d044b04450420003f043004400430043c043504420440043e0432042000$$ENDHEX$$// Balabanov R.V. 23.05.2012 -- SYBASE-1032
dw_card.Object.id_dover.DDDW.Lines='10'

	
	
return 0
end function

public function integer uf_get_sign_ao (decimal adec_dover_id);//$$HEX43$$240443043d043a04460438044f0420003e0431043d043e0432043b044f0435044204200041043f04380441043e043a0420003f043e0434043f043804410430043d0442043e04320420003e0442044704350442043004$$ENDHEX$$
//$$HEX28$$170430043c0435043d044f043504420420004304410442043004400435043204480443044e042000440443043d043a04460438044e042000$$ENDHEX$$uf_get_sign_ao
//$$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 31.03.2016 $$HEX1$$3304$$ENDHEX$$. Sybase - 3417
//adec_dover_id = -1 - c$$HEX18$$44043e0440043c04380440043e043204300442044c04200041043f04380441043e043a04$$ENDHEX$$, $$HEX20$$3a043e043d043a044004350442043d043e043504200037043d043004470435043d04380435042000$$ENDHEX$$- $$HEX30$$3204350440043d04430442044c042000340430043d043d044b04350420003f043e04200034043e0432043504400435043d043d043e04410442043804$$ENDHEX$$
//$$HEX19$$1f043004400430043c043504420440044b0420003f0440043e04460435043404430440044b04$$ENDHEX$$
//@id_dover numeric(10,0) = -1, --$$HEX18$$1204350440043d04430442044c042000340430043d043d044b04350420003f043e042000$$ENDHEX$$id $$HEX13$$34043e0432043504400435043d043d043e044104420438042000$$ENDHEX$$-1 -$$HEX18$$44043e0440043c04380440043e043204300442044c04200041043f04380441043e043a04$$ENDHEX$$
//@filial_id numeric(10,0) = -1, --$$HEX7$$240438043b04380430043b042000$$ENDHEX$$-1 - $$HEX3$$320441043504$$ENDHEX$$
//@date_sign_from datetime = '1900-01-01', --$$HEX41$$140430044204300420003d04300420003a043e0442043e04400443044e04200034043e043b04360435043d0420003404350439044104420432043e043204300442044c04200041043f04380441043e043a04$$ENDHEX$$, $$HEX41$$3f043e04200043043c043e043b04470430043d0438044e0420003d04300434043e0420003f043e0434044104420430043204380442044c042000420435043a044304490443044e0420003404300442044304$$ENDHEX$$
//@date_sign_to datetime = '1900-01-01', --$$HEX41$$140430044204300420003d04300420003a043e0442043e04400443044e04200034043e043b04360435043d0420003404350439044104420432043e043204300442044c04200041043f04380441043e043a04$$ENDHEX$$, $$HEX41$$3f043e04200043043c043e043b04470430043d0438044e0420003d04300434043e0420003f043e0434044104420430043204380442044c042000420435043a044304490443044e0420003404300442044304$$ENDHEX$$
//@recep_id numeric(10,0) = -1, --$$HEX13$$1a0430043d0430043b0420003f0440043e043404300436042000$$ENDHEX$$-1 - $$HEX3$$320441043504$$ENDHEX$$
//@fiz_ur varchar(1) = '%', -- $$HEX18$$1f044004380437043d0430043a0420003e04420431043e04400430042000440438043704$$ENDHEX$$/$$HEX7$$4e04400420003b04380446042000$$ENDHEX$$%-$$HEX4$$3204410435042000$$ENDHEX$$P - $$HEX11$$44043804370438044704350441043a04380435042000$$ENDHEX$$C - $$HEX11$$4e0440043804340438044704350441043a0438043504$$ENDHEX$$
//@ind_keeper varchar(1) = 'N', -- N - $$HEX3$$320441043504$$ENDHEX$$, Y - $$HEX10$$4104420440043e0433043e04200018041f042000$$ENDHEX$$($$HEX27$$370430043204380441043804420420003e0442042000370430043f043e043b043d0435043d0438044f0420003f043e043b044f042000$$ENDHEX$$fiz_ur, $$HEX1$$4204$$ENDHEX$$.$$HEX1$$3504$$ENDHEX$$. $$HEX43$$430420003f043e0434043f043804410430043d0442043004200034043e043b0436043d044b04200031044b0442044c0420003f04400430043204300420003b04380431043e0420003d04300420003204410435044504$$ENDHEX$$, $$HEX20$$3b04380431043e0420003d043004200044043804370438043a043e04320420004104200018041f04$$ENDHEX$$)
//@macrotype int = 1, --$$HEX47$$1c0430043a0440043e04420438043f04200032044104350433043404300420004704350442043a043e042000410432044f04370430043d04200041042000420438043f0430043c043804200034043e0433043e0432043e0440043e043204$$ENDHEX$$, $$HEX51$$350441043b04380420003f043e0434043f04380441044b043204300435043c044b043904200034043e0433043e0432043e04400420003e0442043d043e0441043804420441044f0420003a0420003a043e043d04410443043b044c04420430043d0442044304$$ENDHEX$$, $$HEX27$$42043e04200041043e043e04420432043504420441044204320435043d043d043e0420003804490435043c042000350433043e042000$$ENDHEX$$1- $$HEX5$$3004330435043d044204$$ENDHEX$$/$$HEX7$$310440043e043a04350440042000$$ENDHEX$$3 - $$HEX11$$3a043e043d04410443043b044c04420430043d044204$$ENDHEX$$
//@basis_type_id numeric(10,0) = -1, --$$HEX12$$220438043f04200034043e0433043e0432043e0440043004$$ENDHEX$$,  -1 - $$HEX37$$1f043e0434043f043804410430043d044204200041043e0420003204410435043c0438042000420438043f0430043c0438042000370430043204380441043804420420003e0442042000$$ENDHEX$$@id_type_poln  $$HEX20$$1f044004380420003f043e0434043f043804410430043d0438043804200030043a0442043e043204$$ENDHEX$$-$$HEX18$$3e0442044704350442043e04320420003d04300420003e043f043b043004420443042000$$ENDHEX$$($$HEX2$$10041e04$$ENDHEX$$) $$HEX21$$34043e043b04360435043d042000380433043d043e044004380440043e043204300442044c0441044f04$$ENDHEX$$
//@typntyp int = -1, -- $$HEX7$$220438043f043e0432044b043504$$ENDHEX$$/$$HEX19$$3d043504420438043f043e0432044b043504200034043e0433043e0432043e0440044b042000$$ENDHEX$$-1 - $$HEX6$$1b044e0431044b0435042000$$ENDHEX$$1-$$HEX8$$220438043f043e0432044b0435042000$$ENDHEX$$2-$$HEX30$$3d043504420438043f043e0432044b04350420001f044004380420003f043e0434043f043804410430043d0438043804200030043a0442043e043204$$ENDHEX$$-$$HEX18$$3e0442044704350442043e04320420003d04300420003e043f043b043004420443042000$$ENDHEX$$($$HEX2$$10041e04$$ENDHEX$$) $$HEX21$$34043e043b04360435043d042000380433043d043e044004380440043e043204300442044c0441044f04$$ENDHEX$$
//@is_insure_kind varchar(200) ='%', --$$HEX16$$1204380434042000410442044004300445043e04320430043d0438044f042000$$ENDHEX$$% - $$HEX47$$32044104350420002104420440043e043a04300420003c043e04360435044204200041043e0434043504400436043404300442044c0420003f043504400435044704380441043b0435043d043804350420003204380434043e0432042000$$ENDHEX$$'TIM, LIS' $$HEX36$$180433043d043e0440043804400443043504420441044f0420003f0440043804200043043a043004370430043d043804380420003f043004400430043c0435044204400430042000$$ENDHEX$$@ag_id $$HEX4$$3f04400438042000$$ENDHEX$$@id_type_poln = 1 ($$HEX13$$1f043e0434043f043804410430043d0438043504200010041404$$ENDHEX$$) $$HEX68$$120420004d0442043e043c04200041043b04430447043004350420003c044b04200031043504400435043c0420003204380434042000410442044004300445043e04320430043d0438044f0420004104200010041404200038043b043804200014042104200041043e04200032043a043b04300434043a0438042000420430044004380444044b04$$ENDHEX$$.
//@id_type_poln numeric(10,0) = 2, --$$HEX15$$220438043f0420003f043e043b043d043e043c043e044704380439042000$$ENDHEX$$2- $$HEX24$$1f043e0434043f043804410430043d04380435042000100414042000380420001404210420003a0420003d0438043c04$$ENDHEX$$, 1 - $$HEX13$$1f043e0434043f043804410430043d0438043504200010041e04$$ENDHEX$$
//@id_poln int = -1, --$$HEX15$$12043804340420003f043e043b043d043e043c043e044704380439042000$$ENDHEX$$-1 -$$HEX4$$3204410435042000$$ENDHEX$$1 - $$HEX10$$170430043a043b044e04470435043d0438043504$$ENDHEX$$/$$HEX10$$380437043c0435043d0435043d04380435042000$$ENDHEX$$3 - $$HEX56$$42043e043b044c043a043e04200040043004410442043e044004360435043d04380435042000180433043d043e0440043804400443043504420441044f0420003f0440043804200043043a043004370430043d043804380420003f043004400430043c04350442044004300420002000$$ENDHEX$$@id_type_poln = 2 ($$HEX12$$1f043e0434043f043804410430043d043804350420001004$$ENDHEX$$O)
//@ag_id numeric(10,0) = -1 --id $$HEX70$$3f043e0434043f04380441044b043204300435043c043e0433043e04200034043e0433043e0432043e04400430042000180441043f043e043b044c04370443043504420441044f04200034043b044f0420003a043e043d04420440043e043b044f0420003f043e04200032043804340430043c042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$, $$HEX65$$3f0440043804200043043a043004370430043d043804380420003204380434044b042000410442044004300445043e04320430043d0438044f0420003104350440044304420441044f0420003804370420004204300431043b04380446044b042000420430044004380444043e043204200034043e0433043e0432043e0440043004$$ENDHEX$$
long ll_ret, ll_col, ll_recep_id, ll_basis_type_id, ll_macrotype, ll_id_type_poln, ll_id_poln, ll_typntyp, ll_find 
datetime ldt_date_from, ldt_date_to
string ls_budget, ls_fiz_ur, ls_ind_keeper, ls_is_insure_kind, ls_find
decimal{0} ldec_company, ldec_mis_ag_id, ldec_ag_id //$$HEX20$$1f043e0420003f04380441044c043c0443042000370430043a0430043704470438043a0430042000$$ENDHEX$$- $$HEX61$$43044704350442042000440438043b04380430043b04300420003a043e043c043f0430043d043804380420003f044004380420003f043e04380441043a04350420003f043e043a0430042000380441043f043e043b044c0437043e043204300442044c0441044f0420003d043504200031044304340435044204$$ENDHEX$$
boolean lb_autocommit
datawindowchild ldwc, ldwc_agreeement
//date ld_date_from, ld_date_to

if dw_card.rowcount( ) < 1 then return -1
dw_card.accepttext( )
ll_col = dw_card.getcolumn( )
dw_card.setcolumn( 1)
dw_card.setcolumn( ll_col)

//$$HEX66$$12044b0441044204300432043b044f0435043c0420003f043004400430043c043504420440044b04200034043b044f0420003f043e04380441043a043004200034043e0432043504400435043d043d043e044104420435043904200034043b044f0420003f043e0434043f043804410430043d0438044f04200010043a0442043e043204$$ENDHEX$$-$$HEX7$$1e0442044704510442043e043204$$ENDHEX$$
ldec_company = nvl(dw_card.object.our_subj_id[1],-1)
//SUPRT-7449 $$HEX61$$21043a043e044004400435043a044204380440043e043204300442044c0420003f0440043e04460435043404430440044304200041043e0441044204300432043b0435043d0438044f04200041043f04380441043a04300420003f043e0434043f043804410430043d0442043e043204200030043a0442043004$$ENDHEX$$. 2023-09-18 SerdyAn
//$$HEX74$$21043f04380441043e043a0420003f043e0434043f043804410430043d0442043e04320420003d04300434043e04200031044b042000380441043a04300442044c0420003d04300420003404300442044304200030043a0442043004200038043b04380420003d04300420003404300442044304200041043e043704340430043d0438044f0420003e0442044704510442043004$$ENDHEX$$, $$HEX18$$350441043b04380420003d043504420420003404300442044b04200030043a0442043004$$ENDHEX$$. $$HEX23$$1f043e04200043043c043e043b04470430043d0438044e0420003404300442043004200030043a04420430042000$$ENDHEX$$= $$HEX11$$340430044204350420003e0442044704510442043004$$ENDHEX$$.
//ldt_date_from = nvl(dw_card.object.find_date_from[1], datetime(today()))
//ldt_date_to = nvl(dw_card.object.find_date_to[1], datetime(today()))

//$$HEX17$$18043704200037043d043004470435043d04380439042000420438043f0430042000$$ENDHEX$$DateTime $$HEX17$$31043504400451043c04200042043e043b044c043a043e0420001404300442044304$$ENDHEX$$.
//ldt_date_from = (nvl(dw_card.object.external_date[1], dw_card.object.create_date[1]))
//ldt_date_to = (nvl(dw_card.object.external_date[1], dw_card.object.create_date[1]))

ldt_date_from = DateTime(Date(nvl(dw_card.object.external_date[1], dw_card.object.create_date[1])))
ldt_date_to = DateTime(Date(nvl(dw_card.object.external_date[1], dw_card.object.create_date[1])))
//ldt_date_from = ld_date_from
//ldt_date_to = ld_date_to
//$$HEX25$$1f043504400438043e04340420003f043e04380441043a04300420003f043e0434043f043804410430043d0442043e043204$$ENDHEX$$/$$HEX52$$34043e0432043504400435043d043d043e04410442043504390420003c043e0436043d043e042000370430043404300442044c04200032044004430447043d0443044e042000320420003a043004400442043e0447043a04350420003e0442044704510442043004$$ENDHEX$$.

ll_recep_id = -1		//$$HEX17$$12044104350420001a0430043d0430043b044b0420003f0440043e04340430043604$$ENDHEX$$
ll_id_type_poln = 1	//$$HEX15$$220438043f0420003f043e043b043d043e043c043e044704380439042000$$ENDHEX$$1 - $$HEX14$$1f043e0434043f043804410430043d0438043504200010041e042000$$ENDHEX$$(-1 $$HEX3$$320441045104$$ENDHEX$$, $$HEX19$$3e043d043e042000420430043c04200038042000420430043a04200031044304340435044204$$ENDHEX$$)
ll_id_poln = 1			//$$HEX15$$12043804340420003f043e043b043d043e043c043e044704380439042000$$ENDHEX$$-1 -$$HEX4$$3204410435042000$$ENDHEX$$1 - $$HEX10$$170430043a043b044e04470435043d0438043504$$ENDHEX$$/$$HEX9$$380437043c0435043d0435043d0438043504$$ENDHEX$$
ldec_ag_id = -1
ls_ind_keeper = 'N'
ls_is_insure_kind ='%'
ls_fiz_ur ='%'
ll_typntyp = -1		//$$HEX7$$220438043f043e0432044b043504$$ENDHEX$$/$$HEX19$$3d043504420438043f043e0432044b043504200034043e0433043e0432043e0440044b042000$$ENDHEX$$-1 - $$HEX5$$1b044e0431044b043504$$ENDHEX$$
//$$HEX29$$1e043f0440043504340435043b044f0435043c0420003f043004400430043c043504420440044b04200034043e0433043e0432043e0440043004$$ENDHEX$$
ldec_mis_ag_id =  nvl(dw_card.object.ag_id[1], -1)		//ldec_mis_ag_id - $$HEX4$$4d0442043e042000$$ENDHEX$$ID $$HEX17$$34043e0433043e0432043e04400430042000320420003e0442044704510442043504$$ENDHEX$$, $$HEX21$$34043b044f0420003f043e04380441043a04300420003f043e0434043f043804410430043d0442043004$$ENDHEX$$, $$HEX17$$3d0430043c0420003d044304360435043d04200034044004430433043e0439042000$$ENDHEX$$ID $$HEX9$$34043e0433043e0432043e04400430042000$$ENDHEX$$= ag_id
ll_ret = dw_card.getchild( 'ag_id', ldwc_agreeement)
if ll_ret < 0 then return -1
ls_find = 'mis_ag_id = '+string(ldec_mis_ag_id) 
ll_find = ldwc_agreeement.find( ls_find, 1, ldwc_agreeement.rowcount())
if ll_find > 0 then
	ll_basis_type_id = nvl(ldwc_agreeement.getitemdecimal( ll_find, 'basis_type_id'),-1)
	ll_macrotype = nvl(ldwc_agreeement.getitemdecimal( ll_find, 'macrotype'),-1)
	ldec_ag_id = nvl(ldwc_agreeement.getitemdecimal( ll_find, 'ag_id'),-1)
end if	
ls_budget = nvl(dw_card.object.department_code[1],'')
if ldt_date_from > ldt_date_to then
	MessageBox('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$','$$HEX40$$1d0435043204350440043d044b04390420003404380430043f04300437043e043d04200034043004420420003f043e04380441043a04300420003f043e0434043f043804410430043d0442043e043204$$ENDHEX$$')
return -1
end if
ll_ret = dw_card.getchild ('id_dover', ldwc)
if ll_ret < 0 then return -1
ldwc.settransobject(sqlca)
lb_autocommit = sqlca.autocommit 
sqlca.autocommit  = true
// SYBASE-16086 $$HEX53$$14043e044004300431043e0442043a04300420003f0440043e04460435043404430440044b042000330435043d0435044004300446043804380420003e0442044704350442043e04320420004104200043044704350442043e043c0420001c0427041404200020002000$$ENDHEX$$ABogachenkov 18.03.2025   
// $$HEX26$$1e04410442043004320438043b0420003204200032044b0437043e043204350420003e0434043d04430420003404300442044304$$ENDHEX$$: $$HEX9$$3404300442044304200030043a0442043004$$ENDHEX$$/$$HEX20$$3404300442044304200041043e043704340430043d0438044f0420003e0442044704510442043004$$ENDHEX$$
ll_ret = ldwc.retrieve (adec_dover_id, ldec_company, ldt_date_from, ll_recep_id, ls_fiz_ur, ls_ind_keeper, ll_macrotype, ll_basis_type_id, ll_typntyp, ls_is_insure_kind, ll_id_type_poln, ll_id_poln, ldec_ag_id)
sqlca.autocommit  = lb_autocommit
dw_card.Object.id_dover.DDDW.Lines='10'
return 0
end function

public function integer uf_updateentityrequest (integer del);////////////////////////////////////////////////////////////////////////
//
//     $$HEX8$$240443043d043a04460438044f042000$$ENDHEX$$: uf_UpdateEntityRequest
//
//    $$HEX9$$1e043f043804410430043d04380435042000$$ENDHEX$$: $$HEX21$$3e0431043d043e0432043b0435043d0438043504200038043d0444043e0440043c043004460438043804$$ENDHEX$$
//
//     $$HEX8$$1804410442043e04400438044f042000$$ENDHEX$$: 
//
//   $$HEX10$$10044004330443043c0435043d0442044b042000$$ENDHEX$$: $$HEX3$$1d0435044204$$ENDHEX$$
//
//  $$HEX11$$12043e04370432044004300449043004350442042000$$ENDHEX$$: $$HEX3$$1d0435044204$$ENDHEX$$
//
//////////////////////////////////////////////////////////////////////////
// ************************************************
// Modified: 	25.03.2021	by: Gronskiy
//     What: 	SYBASE-7757 $$HEX8$$1e044804380431043a04300420001621$$ENDHEX$$21 ($$HEX12$$410432044f0437044c0420003c0435043604340443042000$$ENDHEX$$AIS $$HEX2$$38042000$$ENDHEX$$CDP)
//	2025-09-10 SerdyAn SUPRT-14435 $$HEX44$$180441043f04400430043204380442044c0420003e044804380431043a04380420003f04400438042000410432044f0437043804200030043a0442043e04320420003f043e0420003a043b044e0447044304200032042000$$ENDHEX$$CDP. $$HEX20$$14043e043104300432043b0435043d04300420003e0431044004300431043e0442043a0430042000$$ENDHEX$$CFC 378, 379
// ************************************************

string   	ls_url
long   		ll_retval
string   	ls_cdp_key
string   	ls_user
string		ls_null
datetime 	ldt_null
string		ls_rep_number
Date			ldt_create_date
string		ls_external_number
Date			ldt_external_date
decimal{2}	ld_rep_sum	
decimal		ld_person_name_subj_id
string		ls_cash_flow_code
string		ls_sale_accept
decimal		ld_rep_id
string		ls_response

n_cst_web_service_miswsproxy miswsproxy
miswsproxy = create n_cst_web_service_miswsproxy

dj_entityaoupdaterequest t
dj_updateentityresponse  ret

setNULL(ls_null)
SetNULL(ldt_null)
SetNULL(ls_user)
dw_card.accepttext()

//05.05.2025 - $$HEX7$$11043e043304300442043e043204$$ENDHEX$$, SYBASE-17063 - $$HEX7$$470438044204300435043c042000$$ENDHEX$$url $$HEX18$$380420003f043e043b044c0437043e0432043004420435043b044f042000380437042000$$ENDHEX$$ini $$HEX5$$4404300439043b043004$$ENDHEX$$
ls_user = gnv_app.is_cdp_user	
if IsNull( ls_user )  then return -1
//conn = CREATE SoapConnection
	
//ll_retval = Conn.CreateInstance( ws_acc, 'dj_documentupdateservice', ls_url )

if ll_retval = 0 then 
	t = create dj_entityaoupdaterequest
	//$$HEX19$$21044704380442044b043204300435043c0420003f043004400430043c043504420440044b04$$ENDHEX$$
	ld_rep_id						=	dw_card.getitemnumber(1,'rep_id')
	ls_cdp_key 					=	dw_card.getitemstring(1,'cdp_key')
	//ls_user      					= 	'studyuser1@mos.renins.com'
	ls_rep_number				=	dw_card.getitemstring(1,'rep_number')
	ldt_create_date			=	date(dw_card.getitemdatetime(1,'create_date'))
	ls_external_number		=	dw_card.getitemstring(1,'external_number')
	ldt_external_date			=	date(dw_card.getitemdatetime(1,'external_date'))
	ld_rep_sum					=	dw_card.getitemnumber(1,'rep_sum')
	ld_person_name_subj_id	=	dw_card.getitemnumber(1,'person_name_subj_id')
	ls_cash_flow_code		=	dw_card.getitemstring(1,'cash_flow_code')
	
	SELECT 
    CASE 
        WHEN count(*) = sum(case when IsNull(c.sale_accept, 0) = 3 then 1 else 0 end) THEN 'AO_PAYTYPE_ID_1'
                                                                              WHEN count(*) = sum(case when IsNull(c.sale_accept, 0) <> 3 then 1 else 0 end) THEN 'AO_PAYTYPE_ID_2'
                                                                              ELSE 'AO_PAYTYPE_ID_3'
                                                                         END
	INTO :ls_sale_accept
		
                                                                   FROM ais_commission c where c.rep_id = :ld_rep_id;
																						 
	IF Match(UPPER(ls_cdp_key),'^[A-Z][A-Z][A-Z]_') then
		ls_cdp_key	=	MID(ls_cdp_key,5,LEN(ls_cdp_key))	
	END IF
	
	IF IsNumber(ls_cdp_key) then
		//if del=0 then
			t.login			=	ls_user
			t.entitykey	=	LongLong(ls_cdp_key)
			t.repnum		=	ls_rep_number
			t.repdat		=	datetime(ldt_create_date)
			t.num			=	ls_external_number
			t.ws_date	=	datetime(ldt_external_date)
			t.amt			=	String(ld_rep_sum)
			t.intermed	=	String(ld_person_name_subj_id,'0')
			t.paytype		=	ls_sale_accept
			choose case ls_cash_flow_code
				case '220'
					t.paycode	=	0
				case '372'
					t.paycode	=	1
				case '371'
					t.paycode	=	2
				case '378'					//SUPRT-14435
					t.paycode	=	3
				case '379'					//SUPRT-14435
					t.paycode	=	4
			end choose		
		//ws_acc.entityaoupdate( t)
		ls_response = miswsproxy.uf_entityaoupdate( t )
		if ls_response <> "" then
			MessageBox("$$HEX6$$1e044804380431043a043004$$ENDHEX$$", ls_response)
			return -1
		end if
		
	end if
	
	return 1
ELSE
	return -1	
end if

return 1

end function

public subroutine of_audit ();Long			ll_row, ll_rep_id, ll_new_row
String			ls_filter, ls_login, ls_action_state, ls_cdp_key, ls_prev_value
Decimal		ld_id, ld_max_id
DateTime	ldt_log_date

ll_row = dw_card.GetRow()

If ( ll_row <= 0 ) Then Return

ll_rep_id = dw_card.Object.Rep_Id[ll_row]

ll_row = dw_audit.Retrieve( ll_rep_id )

If ( ll_row = 0 ) Then
	MessageBox( '$$HEX10$$1d04350442042000340430043d043d044b044504$$ENDHEX$$!', '$$HEX38$$1f044304410442043e043904200041043f04380441043e043a0420003f043e042000300443043404380442044304200034043b044f04200034043e043a0443043c0435043d04420430042000$$ENDHEX$$CPD' )
	Return
End If

dw_audit.X 			= 2062
dw_audit.Y 			= 212
dw_audit.Width 	= 1751
dw_audit.Height 	= 900

ls_filter = 'O'

dw_audit.SetFilter( "action_state = '" + ls_filter + "'" )
dw_audit.Filter()

SELECT 	Max( ARA.Id )   
INTO		:ld_max_id
FROM 	dbo.Ais_Report_Audit  AS	ARA
WHERE 	( ARA.Rep_Id    		=	:ll_rep_Id 	) 	AND
			( ARA.Action_State 	= 	'N' 		);

SELECT 	ARA.Id,   
			ARA.Login,   
			ARA.Log_Date,   
			ARA.Action_State,   
			ARA.Cdp_Key,
   			( 	SELECT  	AU.Cdp_Key
				FROM		dbo.Ais_Report_Audit AS AU
				WHERE	( AU.Rep_Id         		= 	:ll_rep_Id       	) 	AND
        						( AU.Action_State   	= 	'O'           		) 	AND                    
							( AU.Login          		= 	ARA.Login     	) 	AND
							( AU.Log_Date       	= 	ARA.Log_Date  )
			)	AS		Prev_Value
INTO		:ld_id,
			:ls_login,
			:ldt_log_date,
			:ls_action_state,
			:ls_cdp_key,
			:ls_prev_value
FROM 	dbo.Ais_Report_Audit  AS	ARA
WHERE 	( ARA.Id	=	:ld_max_Id 	); 	

ll_new_row = dw_audit.InsertRow( 0 )

dw_audit.Object.Id[ll_new_row] 				= ld_id
dw_audit.Object.Login[ll_new_row] 			= ls_login
dw_audit.Object.Log_Date[ll_new_row] 		= ldt_log_date
dw_audit.Object.Action_State[ll_new_row] 	= ls_action_state
dw_audit.Object.Cdp_Key[ll_new_row] 		= ls_cdp_key
dw_audit.Object.Prev_Value[ll_new_row] 	= ls_prev_value

dw_audit.SetSort( 'id ds')
dw_audit.Sort()

dw_audit.Visible 	= True
end subroutine

public function long uf_get_stamp ();decimal{0} ldec_entity_id
long ll_count
if dw_card.rowcount( ) > 0 then
	ldec_entity_id = nvl(dw_card.object.entity_id[1],0)
	if ldec_entity_id > 0 then
		ll_count = dw_set_stamp.retrieve(ldec_entity_id)
	end if
end if
return ll_count
end function

public function integer uf_set_stamp ();	string ls_error
	if dw_set_stamp.rowcount( ) > 0 then
	dw_set_stamp.update( )
	if sqlca.sqlcode <> 0 then
			ls_error = sqlca.sqlerrtext
			sqlca.of_rollback()
			MessageBox("$$HEX6$$1e044804380431043a043004$$ENDHEX$$", ls_error)
			return  -1
		end if
		
	end if
	return 0
end function

public function boolean uf_is_dvou ();IF dw_list.DataObject = 'd_mid_report_detail_quick' AND dw_list.RowCount() > 0 THEN	//SUPRT-9031 Gurin 25.03.2024
	RETURN dw_list.GetItemString(1, 'cf_dvou') = 'DVOU'
END IF

RETURN FALSE
end function

public function long uf_extract_dvou ();///////////////////////////////////////////////////////////////////////////////
//	w_middleman_report_card.uf_extract_dvou()
///////////////////////////////////////////////////////////////////////////////
//	SYBASE-10809 $$HEX35$$21043e043a0440043004490435043d043d0430044f04200040043004410448043804440440043e0432043a0430042000140412041e0423042000320420001004180421040900$$ENDHEX$$
//	30-05-2023 Gurin
///////////////////////////////////////////////////////////////////////////////
LONG				ll_row,					&
					ll_rows,					&
					ll_ds_rows,				&
					ll_row_details,		&
					ll_dvou,					&
					ll_record_number,		&
					ll_dvou_row,			&
					ll_cnt
DEC				ldc_com_sum,			&
					ldc_rep_id,				&
					ldc_paym_sum,&
					ldc_pp_sum_rur,&
					ldc_com_percent
STRING			ls_ag_info,				&
					ls_insure_kind,		&
					ls_num_agreement,		&
					ls_insurant,&
					ls_option,&
					ls_date_sale
DATASTORE		lds_report

		
SetPointer(HourGlass!)

lds_report = CREATE DATASTORE
lds_report.dataobject = 'd_dvou_details_to_excel'


ll_rows = dw_list.RowCount()

IF ll_rows > 0 THEN
	ldc_rep_id = dw_list.GetItemdecimal(1, 'cf_rep_id')
END IF

FOR ll_row = 1 TO ll_rows
	ls_insure_kind 	= dw_list.GetItemString(ll_row,  'insure_kind')
	ls_num_agreement 	= dw_list.GetItemString(ll_row,  'num_agreement') 
	ls_num_agreement = Right(ls_num_agreement, Len(ls_num_agreement) - 3)
	
	ls_insurant		 	= dw_list.GetItemString(ll_row,  'insurant')
	ldc_com_sum			= dw_list.GetItemDecimal(ll_row, 'com_sum')
	ldc_paym_sum		= dw_list.GetItemDecimal(ll_row, 'paym_sum')
	
	ldc_pp_sum_rur = dw_list.GetItemDecimal(ll_row, 'pp_sum_rur')
	ldc_com_percent = dw_list.GetItemDecimal(ll_row, 'com_percent')
	ls_date_sale 	= dw_list.GetItemString(ll_row,  'date_sale')
	
	if ldc_com_percent > 0 then
		ls_option = String(ldc_com_percent * 0.1, '#.0')
		ls_option = Replace(ls_option, Pos(ls_option, ','), 1, '/')
	else
		ls_option = '0'
	end if
	
	IF ls_num_agreement > '' AND ls_insurant > '' THEN
		//$$HEX2$$12042000$$ENDHEX$$d_mid_report_detail_quick $$HEX63$$3f043e0441043b04350434043d044f044f0420004104420440043e043a043004200041042000410443043c04300440043d044b043c043804200037043d043004470435043d0438044f043c0438042000380420003504350420003d04350420003d04430436043d043e04200034043e043104300432043b044f0442044c04$$ENDHEX$$
		ll_dvou_row = lds_report.InsertRow(0)
	
		//lds_report.SetItem(ll_dvou_row, 'record_number',	ll_dvou_row)
		lds_report.SetItem(ll_dvou_row, 'com_sum',			ldc_com_sum)
		//lds_report.SetItem(ll_dvou_row, 'rep_id',			ldc_rep_id)
		lds_report.SetItem(ll_dvou_row, 'num_agreement',	ls_num_agreement)
		lds_report.SetItem(ll_dvou_row, 'insurant',			ls_insurant)
		lds_report.SetItem(ll_dvou_row, 'pp_sum_rur',			ldc_pp_sum_rur)
		lds_report.SetItem(ll_dvou_row, 'date_sale',			ls_date_sale)
		lds_report.SetItem(ll_dvou_row, 'option',			ls_option)
	ELSE
		ll_dvou_row = lds_report.InsertRow(0)
		lds_report.SetItem(ll_dvou_row, 'num_agreement',	'$$HEX5$$180422041e0413041e04$$ENDHEX$$:')
		lds_report.SetItem(ll_dvou_row, 'com_sum',			ldc_com_sum)
		lds_report.SetItem(ll_dvou_row, 'pp_sum_rur',			ldc_pp_sum_rur)
	END IF
NEXT

uf_save_as_excel(lds_report)

RETURN 0
end function

public subroutine uf_save_as_excel (datastore ads);///////////////////////////////////////////////////////////////////////////////
//	w_middleman_report_card.uf_save_as_excel()
///////////////////////////////////////////////////////////////////////////////
//	SYBASE-10809 $$HEX35$$21043e043a0440043004490435043d043d0430044f04200040043004410448043804440440043e0432043a0430042000140412041e0423042000320420001004180421040900$$ENDHEX$$
//	30-05-2023 Gurin
///////////////////////////////////////////////////////////////////////////////
string ls_path, ls_file
boolean lb_exist
int li_rc,li_ret
long ll_index
string ls_name
//long i, ll_count, ll_start, ll_finish
string ls_modify,ls_numcol,ls_name_col,ls, ls_dop
STRING					ls_rep_number,					&
							ls_rep_number_original
LONG						ll_limit,			&
							ll_rows,				&
							ll_row,				&
							ll_start,			&
							ll_finish
n_dwr_service_parm 	lnvo_parm
n_dwr_service_excel 	lnvo_excel
DATASTORE				lds


SetPointer(HourGlass!)

ll_rows = ads.RowCount()

IF ll_rows = 0 THEN RETURN

lds = CREATE DATASTORE
lds.dataobject = ads.dataobject

ls_rep_number = Trim(dw_card.GetItemString(1, 'rep_number'))
ls_rep_number_original = ls_rep_number

///\=:;?*%.,$$HEX1$$1621$$ENDHEX$$@()
ls_rep_number = f_global_replace(ls_rep_number, '@', '_')
ls_rep_number = f_global_replace(ls_rep_number, '=', '_')
ls_rep_number = f_global_replace(ls_rep_number, ';', '_')
ls_rep_number = f_global_replace(ls_rep_number, '?', '_')
ls_rep_number = f_global_replace(ls_rep_number, '(', '_')
ls_rep_number = f_global_replace(ls_rep_number, ')', '_')
ls_rep_number = f_global_replace(ls_rep_number, ':', '_')
ls_rep_number = f_global_replace(ls_rep_number, '*', '_')
ls_rep_number = f_global_replace(ls_rep_number, '\', '_')
ls_rep_number = f_global_replace(ls_rep_number, '/', '_')
ls_rep_number = f_global_replace(ls_rep_number, '$$HEX1$$1621$$ENDHEX$$', ' ')

ls_file = '$$HEX2$$20042000$$ENDHEX$$' + ls_rep_number
ls_path = 'c:\'

IF right(ls_path,1) <> '\' THEN ls_path += '\'

ls_path += ls_file 
li_rc = GetFileSaveName ("$$HEX22$$12044b0431043e04400420004404300439043b043004200034043b044f042000370430043f04380441043804$$ENDHEX$$",  ls_path, ls_file, "", "$$HEX6$$2404300439043b044b042000$$ENDHEX$$Excel 2007-2010 (*.xlsx),*.xlsx,$$HEX6$$2404300439043b044b042000$$ENDHEX$$Excel 97-2003 (*.xls),*.xls" , ls_path,  32770)
//li_rc = GetFileSaveName ( "$$HEX22$$12044b0431043e04400420004404300439043b043004200034043b044f042000370430043f04380441043804$$ENDHEX$$", ls_path, ls_file, "XLS", "Microsoft Office Excel (*.xls),*.xls")

IF li_rc = 1 THEN 
	lb_exist = FileExists(ls_path)

	IF lb_exist THEN 
      li_ret = MessageBox("$$HEX12$$170430043f04380441044c0420004404300439043b043004$$ENDHEX$$", "$$HEX19$$2404300439043b04200043043604350420004104430449043504410442043204430435044204$$ENDHEX$$: " + ls_path+"~n$$HEX12$$1f04350440043504370430043f0438044104300442044c04$$ENDHEX$$?", Question!, YesNo!)
		
      if li_ret =1 THEN 
			FileDelete(ls_path) 
		ELSE
//			If isValid(ads) then destroy ads
			RETURN                 
		END IF
	END IF                                       

	//$$HEX8$$12044b043104400430043b0438042000$$ENDHEX$$- $$HEX28$$37043d04300447043804420420003f04400438044104420443043f04300435043c0420003a04200041043e043704340430043d0438044e04$$ENDHEX$$
	lnvo_excel 	= CREATE n_dwr_service_excel 
	lnvo_parm 	= CREATE n_dwr_service_parm
	
	lnvo_parm.ib_show_progress = TRUE
	lnvo_parm.ib_enable_merge_cells = FALSE
	
	if right(lower(ls_file),3)='xls' then
		lnvo_parm.is_version = '97'
		ls_name = mid(ls_file,1, len(ls_file)-4 )
		ls_dop = '.xls'
		ll_limit = 50000
	else
		lnvo_parm.is_version = 'OOXML'
		ls_name = mid(ls_file,1, len(ls_file)-5 )
		ls_dop = '.xlsx'
		ll_limit = 100000
	end if

	lnvo_parm.ib_group_header  = true

	IF ll_rows > ll_limit then
		MessageBox('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$','$$HEX28$$1e0431044a0435043c0420004104420440043e043a0420003f044004350432044b04480430043504420420003b0438043c04380442042000$$ENDHEX$$'+string(ll_limit)+' $$HEX5$$4104420440043e043a04$$ENDHEX$$~n$$HEX45$$12044b0433044004430437043a04300420003104430434043504420420003f0440043e043804370432043504340435043d0430042000320420003d04350441043a043e043b044c043a043e0420004404300439043b043e043204$$ENDHEX$$')
	end if	

	IF ll_rows <= ll_limit then
		//Create Workbook
		if lnvo_excel.of_create_wb(ls_file, lnvo_parm) = 1 then
			lnvo_parm.is_sheet_name = '$$HEX6$$140430043d043d044b043504$$ENDHEX$$'
			lnvo_excel.of_save_ds2sheet(ads, lnvo_parm)
			lnvo_excel.of_close_wb()
		END IF
	ELSE
		FOR ll_row = 1 to Ceiling(ll_rows/ll_limit)
			ls_file = ls_name + '_' + String(ll_row) + ls_dop
			
			IF FileExists(ls_file) THEN 
				FileDelete(ls_file)
			END IF
			
			IF lnvo_excel.of_create_wb(ls_file, lnvo_parm) = 1 THEN
				ll_finish = ll_row * ll_limit
				
				IF ll_finish > ll_rows THEN
					ll_finish = ll_rows
				END IF
				
				ll_start = (ll_row - 1) * ll_limit + 1
				
				lds.reset()
				
				ads.Rowscopy(ll_start, ll_finish, Primary!, lds, 1,Primary!)
				
				lnvo_parm.is_sheet_name = '$$HEX7$$140430043d043d044b0435042000$$ENDHEX$$' + String(ll_row)
				lnvo_excel.of_save_ds2sheet(lds, lnvo_parm)
				lnvo_excel.of_close_wb()
			END IF
			GarbageCollect() // Dmitry Varnavskiy 28.03.2019
		NEXT
	end if
	
	//Close Workbook

//	if isValid(lds) then destroy lds
	
	MessageBox('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!', '$$HEX14$$140430043d043d044b04350420003e04420447045104420430042000$$ENDHEX$$"' + ls_rep_number_original + '"~r~n$$HEX17$$41043e044504400430043d0435043d044b042000320420004404300439043b043504$$ENDHEX$$:~r~n"' + ls_file + '"')
	
END IF
end subroutine

public function integer uf_check_spetial_right ();//13.03.2024 - $$HEX3$$160443043a04$$ENDHEX$$, $$HEX8$$34043e0431043004320438043b042000$$ENDHEX$$SYBASE-13903 uf_check_spetial_right
long ll_ret

sqlca.of_setautocommit( )
ll_ret = sqlca.usp_check_user_special_right("cdp")

if sqlca.sqlcode < 0 then
	MessageBox("$$HEX10$$18043d0444043e0440043c043004460438044f04$$ENDHEX$$", "$$HEX28$$1e044804380431043a043004200032044b043f043e043b043d0435043d0438044f0420003f0440043e04460435043404430440044b042000$$ENDHEX$$usp_check_user_special_right; " + sqlca.sqlerrtext)
	ll_ret = 0
end if

sqlca.of_restoreautocommit( )

if ll_ret = 0 then
	this.dw_card.object.t_19.visible = false
	this.dw_card.object.cdp_key.visible = false
	this.dw_card.object.b_add.visible = false
	this.dw_card.object.b_cdp.visible = false
	this.dw_card.object.b_audit.visible = false

end if

return ll_ret


end function

public function string uf_get_filter_ag ();STRING				ls_rep_type,			&
						ls_filter
LONG					ll_flag_oficial
DEC					ldec_ag_id

IF dw_card.RowCount() < 1 THEN RETURN ''

SetPointer(HourGlass!)

//SYBASE-14239	Gurin	
ls_rep_type	 	 = dw_card.GetItemString(1, 'rep_type')
ll_flag_oficial = dw_card.GetItemNumber(1, 'flag_official')
ldec_ag_id		 = dw_card.GetItemDecimal(1, 'ag_id')

//uf_analise_commissions()

CHOOSE CASE	ls_rep_type
	CASE 'A'			//$$HEX6$$1004330435043d0442040900$$ENDHEX$$51,110,151,149			
		CHOOSE CASE	ll_flag_oficial
			CASE 0
				ls_filter = 'basis_type_id in(51,110,151,149)'
			CASE 3
				ls_filter = 'basis_type_id in(162, 161, 71, 67, 100, 98, 107,135, 99)'
		END CHOOSE

	CASE 'B'			
		CHOOSE CASE	ll_flag_oficial
			CASE 0
				ls_filter = 'basis_type_id in(51,110,151,149,49,118)'
			CASE 3
				ls_filter = 'basis_type_id in(162, 161, 71, 67, 100, 98, 107,135, 99)'
		END CHOOSE
END CHOOSE

RETURN ls_filter
end function

public subroutine uf_analise_commissions ();DATASTORE			ds_list

STRING				ls_rep_type,			&
						ls_filter
LONG					ll_flag_oficial,		&
						ll_rows,					&
						ll_rows_A,				&
						ll_rows_B

SetPointer(HourGlass!)


ds_list = CREATE DATASTORE

ds_list.DataObject = dw_list.DataObject
ds_list.SetTransObject(SQLCA)

ll_rows = dw_card.RowCount()

dw_list.RowsCopy(1, ll_rows, Primary!, ds_list, 1, Primary!)

ll_rows = ds_list.RowCount()

ls_filter = "com_type = 'A'"

//$$HEX14$$21043a043b044c043a043e0420003004330435043d0442043e043204$$ENDHEX$$
ds_list.SetFilter("com_type = 'A'")
ds_list.Filter()
ll_rows_A = ds_list.RowCount() 

//$$HEX15$$21043a043b044c043a043e042000310440043e043a04350440043e043204$$ENDHEX$$
ds_list.SetFilter("com_type = 'B'")
ds_list.Filter()
ll_rows_B = ds_list.RowCount()

//$$HEX20$$21043a043b044c043a043e0420003a043e043d04410443043b044c04420430043d0442043e043204$$ENDHEX$$
ds_list.SetFilter("flag_official = 3")
ds_list.Filter()
//ll_rows_ = ds_list.RowCount()

//$$HEX21$$21043a043b044c043a043e0420003a043e043d04410443043b044c04420430043d0442043e0432042000$$ENDHEX$$OSAGO
ds_list.SetFilter("flag_official = 3")
ds_list.Filter()
//ll_rows_ = ds_list.RowCount()



//SYBASE-14239	Gurin	
ls_rep_type	 	 = dw_card.GetItemString(1, 'rep_type')
ll_flag_oficial = dw_card.GetItemNumber(1, 'flag_official')

RETURN
end subroutine

public function integer uf_refresh_parentwindow (decimal ad_plan, decimal ad_load_percent, decimal ad_rep_sum, decimal ad_premium_sum);// SYBASE-19185 $$HEX4$$1c04100420002000$$ENDHEX$$ABogachenkov  15.05.2026
// $$HEX43$$34043b044f0420003e0431043d043e0432043b0435043d0438044f042000340430043d043d044b0445042000320420003e043a043d043504200041043f04380441043a04300420003e0442044704350442043e043204$$ENDHEX$$
w_master lw_m_parent
boolean  lb_savestatus
long     ll_crow
dwobject l_dwo

// $$HEX3$$420430043a04$$ENDHEX$$, $$HEX6$$3f043e0445043e0436043504$$ENDHEX$$, dw $$HEX22$$3e0431043d043e0432043b044f043504420441044f0420004f043f043e043b043d043e04410442044c044e04$$ENDHEX$$
//dw_card.of_getparentwindow (lw_m_parent)
//lb_savestatus = lw_m_parent.of_GetSaveStatus ()		
//if (not lb_savestatus) and IsValid (dw_card.inv_parmlinkage) then
//	dw_card.inv_parmlinkage.of_Update ()
//	
//	// $$HEX7$$3204350440043d0435043c042000$$ENDHEX$$select $$HEX18$$34043b044f042000420435043a04430449043504390420004104420440043e043a043804$$ENDHEX$$
//	ll_crow = idw_Parent.getrow ()
//	if ll_crow > 0 then 
//		l_dwo = idw_Parent.object.middleman_name   //$$HEX13$$3b044e04310430044f0420003a043e043b043e043d043a043004$$ENDHEX$$
//		if IsValid (idw_Parent.inv_RowSelect) then idw_Parent.inv_RowSelect.Event pfc_clicked (0, 0, ll_crow, l_dwo)
//	end if
//END IF

if not isNull (idw_Parent) and IsValid (idw_Parent) then
	ll_crow = idw_Parent.getrow ()
	if ll_crow > 0 then 
		if ad_plan > 0 then
			idw_Parent.object.ma_sum_plan[ll_crow] = ad_plan
			idw_Parent.SetItemStatus (ll_crow, "ma_sum_plan", Primary!, NotModified!)
		end if
		if ad_load_percent > 0 then
			idw_Parent.object.ma_load_percent[ll_crow] = ad_load_percent
			idw_Parent.SetItemStatus (ll_crow, "ma_load_percent", Primary!, NotModified!)
		end if
		if ad_rep_sum >= 0 then
			idw_Parent.object.rep_sum[ll_crow] = ad_rep_sum
			idw_Parent.SetItemStatus (ll_crow, "rep_sum", Primary!, NotModified!)
		end if
		if ad_premium_sum >= 0 then
			idw_Parent.object.premium_sum[ll_crow] = ad_premium_sum
			idw_Parent.SetItemStatus (ll_crow, "premium_sum", Primary!, NotModified!)
		end if
	end if
end if

return 0

end function

public subroutine uf_set_sum_plan_backcolor (decimal adec_sum_plan, decimal adec_pp_sum);// SYBASE-19185 $$HEX2$$1c041004$$ENDHEX$$: $$HEX21$$34043e043104300432043b0435043d04380435042000400430044104410440043e04470435043a042000$$ENDHEX$$($$HEX7$$320437043d043e0441043e043204$$ENDHEX$$)   ABogachenkov 25.05.2026
// $$HEX62$$2104340435043b04300442044c04200034043e043f043e043b043d043804420435043b044c043d0443044e0420003f043e04340441043204350442043a04430420003f043e043b044f0420003f043b0430043d04300420003d04300420003a043004400442043e0447043a04350420003e0442044704350442043004$$ENDHEX$$

if adec_sum_plan > adec_pp_sum then 
	sle_sum_plan.backcolor = rgb (255,216,245)
else
	sle_sum_plan.backcolor = rgb (255,255,255)
end if

end subroutine

public function integer uf_check_rep_state (string a_action, ref string ar_rep_state_new);// SYBASE-18397  $$HEX43$$3f0440043e043204350440044f0442044c042000410442043004420443044104200010043a044204300420003f043e04200038043d0444043e0440043c04300446043804380420003804370420001104140420002000$$ENDHEX$$ABogachenkov 25.06.2026
string ls_rep_state, ls_rep_state_db, ls_rep_state_name, ls_mes
dec    ld_rep_id

ls_rep_state = nvl (dw_card.object.rep_state[1], "N")
ld_rep_id = dw_card.GetItemDecimal (1, "rep_id")

select isNull (r.rep_state, 'N'), isNull (c.rep_state_name,'??') into :ls_rep_state_db, :ls_rep_state_name 
  from ais_report r left join ais_cat_report_state c on c.rep_state_code = isNull (r.rep_state, 'N')
 where r.rep_id = :ld_rep_id ;
 
if sqlca.sqlcode < 0 then
	messageBox ('$$HEX9$$1e044804380431043a043004200011041404$$ENDHEX$$', '$$HEX36$$1e044804380431043a04300420003f044004380420003f043e043b044304470435043d04380438042000410442043004420443044104300420003e04420447043504420430042000$$ENDHEX$$(rep_id = '+ string (ld_rep_id) +'): ~n'+ sqlca.sqlErrtext, StopSign!)
	return -1
end if

if ls_rep_state_db <> "N" then
	if lower (a_action) <> 'no_message' then 
		ls_mes = a_action +' $$HEX26$$40043004370440043504480435043d043e04200042043e043b044c043a043e04200034043b044f04200030043a0442043e043204$$ENDHEX$$-$$HEX18$$3e0442044704350442043e04320420003204200041044204300442044304410435042000$$ENDHEX$$"$$HEX5$$1d043e0432044b043904$$ENDHEX$$".'
		if ls_rep_state <> ls_rep_state_db and ls_rep_state = 'N' then &
			ls_mes += ' $$HEX27$$21044204300442044304410420003e04420447043504420430042000380437043c0435043d0438043b0441044f0420003d0430042000$$ENDHEX$$"'+ ls_rep_state_name +'".'
		MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", ls_mes, StopSign!)
	end if
	
	ar_rep_state_new = ls_rep_state_db +' '+ ls_rep_state_name
	
	if ls_rep_state_db <> ls_rep_state then
		// $$HEX21$$3e0431043d043e04320438043c042000340430043d043d044b04350420003e0442044704350442043004$$ENDHEX$$
		dw_card.event ue_display ()
		dw_list.event ue_display ()
		
		cb_delete.enabled = FALSE
		cb_delete_list.enabled = FALSE
		if dw_card.dataobject <> 'd_ais_report_card_ar' then cb_summ.enabled = FALSE  // $$HEX26$$14043b044f0420001004200420003e0441044204300432043b044f0435043c04200034043e044104420443043f043d043e043904$$ENDHEX$$
		cb_save.enabled = FALSE
		// $$HEX6$$34043b044f0420001c041004$$ENDHEX$$
		pb_sum_plan.enabled = FALSE
		pb_load_percent.enabled = FALSE
	end if
	
	return 0
end if

return 1

end function

event open;call super::open;string	ls_rep_com_type,ls_user_login
string	ls_rep_type, ls_rep_state
string	ls_cash_flow_code, ls_null
decimal{0} ldec_id_dover
boolean lb_right, lb_osago_only=true
//SYBASE-14239	Gurin
STRING		ls_filter=''
LONG			ll_rows, ll_rc, i, ll_osago=0, ll_notos=0
DEC			ldec_entity_id
DEC			ldec_ag_id
datetime		ldt_external_date
LONG			ll_flag_oficial
decimal		ldc_rep_id
decimal		ldc_total_sum
boolean		lb_autocommit
//u_dw		ldw_Parent		  // SYBASE-17691  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 16.02.2026    // ABogachenkov 15.05.2026 $$HEX8$$370430043c0435043d0438043b042000$$ENDHEX$$ldw_Parent $$HEX3$$3d0430042000$$ENDHEX$$idw_Parent
Long 			lRow
long     ll_ma, ll_rcnt
dec      ldec_pp_sum=0

this.of_setresize(true)

this.inv_resize.of_register(dw_list, "ScaleToRight&Bottom")
	this.inv_resize.of_register(dw_card, "ScaleToRight")
//this.inv_resize.of_register(cb_print, "FixedToBottom")
this.inv_resize.of_register(cb_file, "FixedToBottom")

this.inv_resize.of_register(cb_email, "FixedToBottom")
this.inv_resize.of_register(cb_delete, "FixedToBottom")
this.inv_resize.of_register(cb_summ, "FixedToBottom")
this.inv_resize.of_register(p_1, "FixedToBottom")
this.inv_resize.of_register(p_2, "FixedToBottom")
this.inv_resize.of_register(p_3, "FixedToBottom")
	this.inv_resize.of_register(p_10, 				"FixedToBottom")
	this.inv_resize.of_register(cb_delete_list, 	"FixedToBottom")
this.inv_resize.of_register(p_4, "FixedToRight&Bottom")
this.inv_resize.of_register(p_5, "FixedToRight&Bottom")
this.inv_resize.of_register(p_6, "FixedToRight&Bottom")
this.inv_resize.of_register(p_10, "FixedToBottom")
this.inv_resize.of_register(cb_delete_list, "FixedToBottom")
//this.inv_resize.of_register(cbx_wp, "FixedToRight")
// SYBASE-17221  $$HEX29$$14043e044004300431043e0442043a043004200038043d044204350440044404350439044104300420003e0442044704350442043e0432042000$$ENDHEX$$($$HEX18$$3c043e044204380432043004460438043e043d043d044b043504200030043a0442044b04$$ENDHEX$$) ABogachenkov 21.07.2025
this.inv_resize.of_register (cb_show_agr, "FixedToRight&Bottom")
this.inv_resize.of_register (p_show_agr, "FixedToRight&Bottom")
//
this.inv_resize.of_register(cb_close, "FixedToRight&Bottom")
this.inv_resize.of_register(cb_save, "FixedToRight&Bottom")
this.inv_resize.of_register(cb_find, "FixedToRight&Bottom")

gb_osago.visible = false
rb_detail_policy.visible = false
rb_direktor.visible = false
cb_summ.visible = gnv_app.ib_admin_role
cb_save.Enabled = (gnv_app.ib_admin_role or gnv_app.ib_operator_role)
cb_delete.Enabled = (gnv_app.ib_admin_role or gnv_app.ib_operator_role)

																							// SYBASE-17691  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 16.02.2026 
	if IsValid(dw_card.inv_parmlinkage) Then  dw_card.inv_parmlinkage.of_setmasterlinkage()
	idw_Parent = dw_card.inv_parmlinkage.inv_masterlinkage.of_getrequestor( )
	lRow = idw_Parent.getrow()
	if lRow > 0 then ib_ar = idw_Parent.object.rep_com_type[ lRow ] = 'R'
	if ib_ar then
		dw_card.dataobject = 'd_ais_report_card_ar'	; dw_card.Settransobject( SQLCA )
		dw_1.dataobject = 'd_ais_report_card_ar'		; dw_card.Settransobject( SQLCA )
		p_9		.visible = False
		p_4		.visible = False
		cb_find	.visible = False
		cbx_wp	.visible = False
	End if

//SYBASE-19051 20260325 Gronskiy	
this.event ue_change_for_cb() 
	
dw_card.event ue_display()
IF dw_card.rowcount() <= 0 THEN RETURN 0

datawindowchild ldw_ag
long ll_ret
datawindowchild ldwc

ldec_ag_id		= dw_card.GetItemDecimal(1, 'ag_id')
ldec_entity_id = nvl(dw_card.GetItemDecimal(1, "entity_id"), -1)
ldt_external_date = nvl(dw_card.GetItemDateTime(1, "external_date"), dw_card.GetItemDateTime(1, "create_date"))
//SYBASE-14239	Gurin	
ls_rep_type	 	 = dw_card.GetItemString(1, 'rep_type')
ll_flag_oficial = dw_card.GetItemNumber(1, 'flag_official')
ls_cash_flow_code = dw_card.GetItemString(1, 'cash_flow_code') //$$HEX9$$1a043e043b043e043c043804350446042000$$ENDHEX$$25.02.2025 SYBASE-16255
ls_rep_com_type = dw_card.GetItemString(1, 'rep_com_type')
ldc_rep_id = dw_card.GetItemDecimal(1, 'rep_id')

//24.03.2026 - $$HEX1$$1404$$ENDHEX$$. $$HEX1$$1204$$ENDHEX$$. $$HEX8$$1a043e043b043e043c04380435044604$$ENDHEX$$. $$HEX5$$1f043e043b0443042000$$ENDHEX$$"$$HEX5$$410443043c043c043004$$ENDHEX$$" $$HEX6$$34043b044f04200010042004$$ENDHEX$$. $$HEX40$$170430043a043e043c043c0435043d044204380440043e043204300442044c04200031043b043e043a0420003f0440043804200032044b0432043e04340435042000320420003f0440043e0434042000$$ENDHEX$$(SYBASE-17713. $$HEX19$$1f042404200010043a044204300420004004300437043d043e0433043b043004410438043904$$ENDHEX$$.)
//if ls_rep_com_type = 'R' then
//	lb_autocommit = sqlca.AutoCommit
//	sqlca.AutoCommit = true
//	sqlca.usp_ar_get_total_sum(ldc_rep_id, ldc_total_sum)
//	dw_card.SetItem(1, 'rep_sum', ldc_total_sum)
//	sqlca.AutoCommit = lb_autocommit
//end if
//

//ls_filter 		= Trim(uf_get_filter_ag())	//$$HEX114$$240443043d043a04460438044f04200032043e043704320440043004490430043504420420004104420440043e043a0443042000440438043b044c04420440043004200041042000420438043f0430043c043804200034043e0433043e0432043e0440043e043204200032043504400445043d04350433043e042000430440043e0432043d044f04200034043b044f0420003e04440438044604380430043b044c043d043e0433043e0420003f043e0441044004350434043d0438043a043004200038043b04380420003a043e043d04410443043b044c044204300442043d0442043004$$ENDHEX$$
//$$HEX14$$240443043d043a04460438044e042000370430043a0440044b043b04$$ENDHEX$$. $$HEX16$$1a043e04340420003f043504400435043d0451044104200041044e0434043004$$ENDHEX$$.

// SUPRT-12203 + SYBASE-14237 + SYBASE-16479  ABogachenkov 04.03.2025	-->>
// $$HEX23$$1f043504400435043d04350441042000320420003a043e043d0435044604200041043a04400438043f0442043004$$ENDHEX$$
//CHOOSE CASE	ls_rep_type
//	CASE 'A'			//$$HEX6$$1004330435043d0442040900$$ENDHEX$$51,110,151,149			
//		CHOOSE CASE	ll_flag_oficial
//			CASE 0
//				ls_filter = 'basis_type_id in(51,110,151,149)'
//			CASE 3
//				ls_filter = 'basis_type_id in(162, 161, 71, 67, 100, 98, 107,135, 99)'
//		END CHOOSE
//
//	CASE 'B'			
//		CHOOSE CASE	ll_flag_oficial
//			CASE 0
//				ls_filter = 'basis_type_id in(51,110,151,149,49,118)'
//			CASE 3
//				ls_filter = 'basis_type_id in(162, 161, 71, 67, 100, 98, 107,135, 99)'
//		END CHOOSE
//END CHOOSE
//
//IF ls_filter > '' THEN
//	// SYBASE-2447 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$, 22.08.2014
//	//ldw_ag.setfilter( "macrotype > 0")
//	// SYBASE-2447 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$, 22.08.2014
//	// ls_filter = ' ( macrotype > 0 AND (' + ls_filter + ')' 	//SYBASE-14239	Gurin. 
//	ls_filter = ' macrotype > 0 AND ' + ls_filter 		//SUPRT-12203 ABogachenkov 28.02.2025
//ELSE 
//	ls_filter = ' macrotype > 0'
//END IF
//is_rawFilter = ls_filter	//SUPRT-12203 ABogachenkov 28.02.2025
//
////SYBASE-14239 2024-10-08 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. - $$HEX46$$34043e0431043004320438043b042000430441043b043e04320438044f0420003d04300420004104420430044204430441042000100414042000380420003f043504400438043e043404200034043504390441044204320438044f04$$ENDHEX$$.
////ls_filter = ls_filter + ' AND state in ("1", "2", "3") AND (' +STRING(ldt_external_date, "yyyy-mm-dd") + ' between date_from and date_to)' 	//SYBASE-14239	Gurin. 
//// SUPRT-12203 ABogachenkov 28.02.2025  $$HEX29$$14043e0431043004320438043b042000430447043504420420003404300442044b04200040043004410442043e044004360435043d0438044f04$$ENDHEX$$
//ls_filter += ' AND (state in ("1", "2") AND ('+ string (ldt_external_date, "yyyy-mm-dd") +' between date_from and date_to) '+ &
//				 '   OR state = "3" AND ('+ string (ldt_external_date, "yyyy-mm-dd") +' between date_from and date_cancel)) '
//IF ldec_ag_id > 0 THEN
//	//ls_filter = ls_filter + ' OR  mis_ag_id = ' + STRING(ldec_ag_id) + ' ) '		//SYBASE-14239	Gurin. $$HEX23$$150441043b04380420001004140420003204200030043a0442043504200043043604350420003504410442044c04$$ENDHEX$$, $$HEX20$$3f043e043a043004360435043c042000350433043e0420003204200041043f04380441043a043504$$ENDHEX$$.
//	ls_filter += ' OR  mis_ag_id = ' + STRING (ldec_ag_id) 	// SUPRT-12203 ABogachenkov 28.02.2025
//END IF
//
////(macrotype > 0 AND (basis_type_id in(51,110,151,149))) OR mis_ag_id = 65432941
//if dw_card.GEtChild ("ag_id", ldw_ag) = 1 then
//	ldw_ag.SetTransObject(SQLCA)
//	
//	ll_rows = ldw_ag.Retrieve(ldec_entity_id)
//	
//	ll_rc = ldw_ag.setfilter(ls_filter)		//SYBASE-14239	Gurin
//	ldw_ag.filter( )
//	
//	ll_rows = ldw_ag.RowCount()
//	
//	CHOOSE CASE ll_rows
//		CASE 1
//		CASE 0
//			//SYBASE-14239	Gurin
//			//MessageBox ??? $$HEX20$$41043f0440043e044104380442044c0420004304200030043d0430043b043804420438043a043004$$ENDHEX$$
//			// SUPRT-12203 ABogachenkov 28.02.2025
//			if ls_rep_type = 'A' or ls_rep_type = 'B' then dw_card.object.b_all_ag.visible = 1
//	END CHOOSE
//	
////	uf_analyze_all_commissions()			//SYBASE-14239	Gurin
//END IF
//   <<--

//SYBASE-9498 $$HEX48$$12043804340438043c043e04410442044c04200032043a043b044e04470430043504420441044f0420003204200030043a0442044b04200041043e042000410442043e0440043e043d044b0420003f043004400442043d043504400430042000$$ENDHEX$$20-03-2023 Gronskiy
dw_card.event pfc_populatedddw( "partner_sign",  ldwc)
dw_card.event pfc_populatedddw( "confirm_date",  ldwc)


ldec_id_dover = nvl(dw_card.object.id_dover[1], -1)

dwItemStatus l_status
l_status = dw_card.GetItemStatus (dw_card.getRow (), 0, Primary!)

dw_card.object.find_date_from[1] = datetime(today())
dw_card.object.find_date_to[1] = datetime(relativedate(today(),1)) 
// SYBASE-18397  $$HEX43$$3f0440043e043204350440044f0442044c042000410442043004420443044104200010043a044204300420003f043e04200038043d0444043e0440043c04300446043804380420003804370420001104140420002000$$ENDHEX$$ABogachenkov 30.06.2026
// $$HEX27$$3204350440043d0435043c04200041044204300442044304410420004d0442043804450420003f043e043b0435043904200032042000$$ENDHEX$$NotModified! $$HEX38$$34043b044f0420003a043e044004400435043a0442043d043e0433043e0420003e04420441043b04350436043804320430043d0438044f042000380437043c0435043d0435043d0438043904$$ENDHEX$$
dw_card.SetItemStatus (1, "find_date_from", Primary!, NotModified!)
dw_card.SetItemStatus (1, "find_date_to", Primary!, NotModified!)

l_status = dw_card.GetItemStatus (dw_card.getRow (), 0, Primary!)

p_7.visible = (dw_card.object.rep_state[1] ='N' and gnv_app.ib_change_for_cb = false)
if (ldec_id_dover = -1 and dw_card.object.rep_state[1] ='N') or ldec_id_dover <> -1  then
	uf_get_sign_ao(ldec_id_dover)
end if
	
ls_rep_type = dw_card.GetItemString(1, "rep_type")
ls_rep_com_type = dw_card.GetItemString(1, "rep_com_type")

//$$HEX44$$12043804340438043c043e04410442044c04200032043a043b044e04470430043504420441044f04200042043e043b044c043a043e04200034043b044f0420004d0442043804450420001b043e04330438043d043e043204$$ENDHEX$$: SerdyAn, KutyrEk
SELECT upper(suser_name()) INTO :ls_User_Login FROM (select 'One' as 'X') T using sqlca;
choose case ls_User_Login	//gs_logid
	case upper('EugeneEv'), upper('SerdyAn'), upper('KutyrEk'), upper('A_test1'), &
			  upper('Agronsky'), upper('KopteMa'), upper('ABogachenkov'), upper('ShustNa'), upper('AKostyushko'), &
			  upper('KarpoOl3'), upper('LacheEk'),upper('Ymolochn'),upper('VChaga'),upper('VarenYu'), upper('ShipiEk')
		lb_right = True
	case else 
		lb_right = False 
end choose

if not lb_right then
	if not isnull(dw_card.object.prior_rep_id[1]) then
		cb_delete.enabled = false
		cb_delete_list.enabled = false
		cb_summ.enabled = false
	end if
end if

// $$HEX47$$120420003704300432043804410438043c043e0441044204380420003e0442042000420438043f04300420003e04420447043504420430042000380441043f043e043b044c043704430435043c0420004004300437043d044b0435042000$$ENDHEX$$DW
//$$HEX42$$220438043f0420003e044204470435044204300420003e043f0440043504340435043b044f043504420441044f0420003f043e04200037043d043004470435043d0438044f043c0420003f043e043b0435043904$$ENDHEX$$: 
//rep_type - $$HEX23$$220438043f04200041043e0441044204300432043804420435043b044f0420003e04420447045104420430042000$$ENDHEX$$($$HEX9$$3f043e0441044004350434043d0438043a04$$ENDHEX$$) $$HEX2$$38042000$$ENDHEX$$rep_com_type - $$HEX10$$220438043f0420003f04400435043c0438043804$$ENDHEX$$
//rep_type	$$HEX9$$17043d043004470435043d04380435040900$$ENDHEX$$|	rep_com_type	$$HEX8$$17043d043004470435043d0438043504$$ENDHEX$$
//A			$$HEX7$$1004330435043d04420409000900$$ENDHEX$$|	C					$$HEX8$$3a043e043c0438044104410438044f04$$ENDHEX$$
//B			$$HEX7$$110440043e043a04350440040900$$ENDHEX$$|	M					$$HEX9$$3c043e044204380432043004460438044f04$$ENDHEX$$
//S			$$HEX9$$1f0440043e04340430043204350446040900$$ENDHEX$$|	+					$$HEX5$$1e042104100413041e04$$ENDHEX$$+
//M			$$HEX9$$1c0435043d04350434043604350440040900$$ENDHEX$$|	
//D						|	

// $$HEX13$$1f043e04200043043c043e043b04470430043d0438044e042000$$ENDHEX$$dw_list.DataObject = "d_mid_report_detail_quick" $$HEX19$$34043b044f0420003a043e043c043804410441043804390420001004330435043d0442043004$$ENDHEX$$/$$HEX7$$110440043e043a04350440043004$$ENDHEX$$
// $$HEX4$$34043b044f042000$$ENDHEX$$rep_type = 'A' or 'B' and rep_com_type = 'C'
//
// $$HEX23$$1f043504400435043a043b044e04470435043d043804350420003d043004200034044004430433043e0435042000$$ENDHEX$$DW $$HEX13$$340430043b0430043504420441044f0420003d04380436043504$$ENDHEX$$.

if (ls_rep_com_type = 'M' or ls_rep_com_type = 'Q' or ls_rep_com_type = 'Y') &
   and (ls_rep_type = 'A' or ls_rep_type = 'B') then
	// SYBASE-17221  $$HEX29$$14043e044004300431043e0442043a043004200038043d044204350440044404350439044104300420003e0442044704350442043e0432042000$$ENDHEX$$($$HEX18$$3c043e044204380432043004460438043e043d043d044b043504200030043a0442044b04$$ENDHEX$$) ABogachenkov 21.07.2025  -->>
	this.title = '$$HEX6$$10043a044204200016212000$$ENDHEX$$' + dw_card.object.external_number[1] +' ('
	if ls_rep_type = 'A' then
		this.title += '$$HEX6$$3004330435043d0442042000$$ENDHEX$$' 
	else
		this.title += '$$HEX7$$310440043e043a04350440042000$$ENDHEX$$' 
	end if	
	this.title += nvl (dw_card.object.person_name[1], '')  + ')'
	idec_repid = dw_card.object.rep_id[1]
	ls_rep_state = nvl (dw_card.object.rep_state[1], 'N')		// $$HEX11$$410442043004420443044104200030043a0442043004$$ENDHEX$$

	
	// SYBASE-19185  ABogachenkov 08.05.2026  $$HEX8$$14043e0431043004320438043b042000$$ENDHEX$$load_percent, sum_plan
	select ag_id, load_percent, sum_plan into :idec_add_ag, :idec_load_percent, :idec_sum_plan 
	  from dbo.ais_motivact_add_agreement where rep_id = :idec_repid ;
	if sqlca.sqlcode < 0 then
		messageBox ('$$HEX9$$1e044804380431043a043004200011041404$$ENDHEX$$', '$$HEX19$$1e044804380431043a04300420003f04400438042000370430043f0440043e04410435042000$$ENDHEX$$ID $$HEX26$$14042104200034043b044f0420003c043e044204380432043004460438043e043d043d043e0433043e04200030043a0442043004$$ENDHEX$$: ~n'+ sqlca.sqlerrtext, StopSign!)
		setNull (idec_add_ag)
		idec_load_percent = 0 ;   idec_sum_plan = 0
		sle_sum_plan.text = '??' ;   sle_load_percent.text = '??'
	else
		sle_add_ag.text = string (idec_add_ag)
		sle_sum_plan.text = string (idec_sum_plan, '#,##0.00')
		sle_load_percent.text = string (idec_load_percent * 100, '##0.#')
	end if
	
	setNull (ls_null)		// $$HEX59$$3f0440043e043204350440044f0435043c0420003f0440043004320430042000420435043a0443044904350433043e0420003f043e043b044c0437043e0432043004420435043b044f0420003d04300420003c043e044204380432043004460438043e043d043d044b043504200030043a0442044b04$$ENDHEX$$
	
	select dbo.fn_ais_rights_by_login (:ls_null, 'motivact') into :ll_ma FROM (select 'One' as 'X') T ;
	if sqlca.sqlcode < 0 then
		messageBox ('$$HEX9$$1e044804380431043a043004200011041404$$ENDHEX$$', '$$HEX47$$1e044804380431043a04300420003f044004380420003f0440043e043204350440043a04350420003f0440043004320420003d04300420003c043e044204380432043004460438043e043d043d044b043504200030043a0442044b042000$$ENDHEX$$(fn_ais_rights_by_login): ~n'+ sqlca.sqlerrtext, StopSign!)
		ll_ma = 0
	end if
	
	dw_list.DataObject = "d_motivact_detail"
	dw_list.SetTransObject (sqlca)
	cb_show_agr.visible = true
	p_show_agr.visible = cb_show_agr.visible
	st_add_ag.visible = true
	sle_add_ag.visible = true
	// SYBASE-19185 $$HEX2$$1c041004$$ENDHEX$$: $$HEX21$$34043e043104300432043b0435043d04380435042000400430044104410440043e04470435043a042000$$ENDHEX$$($$HEX7$$320437043d043e0441043e043204$$ENDHEX$$)   ABogachenkov 08.05.2026
	st_sum_plan.visible = true
	sle_sum_plan.visible = true
	pb_sum_plan.visible = true
	pb_sum_plan.enabled = (ll_ma = 1 and ls_rep_state = 'N') 
	sle_load_percent.visible = true
	st_load_percent.visible = true
	pb_load_percent.visible = true
	pb_load_percent.enabled = (ll_ma = 1 and ls_rep_state = 'N')
	cb_delete.enabled = (ll_ma = 1)			// $$HEX54$$34043b044f0420003e04310449043d043e04410442043804200034043e0431043004320438043c0420003f0440043004320430042000380420003d04300420004304340430043b0435043d043804350420003f043e043b04380441043e04320420003804370420001c041004$$ENDHEX$$
	//
	cbx_wp.visible = FALSE
	cbx_group.visible = FALSE
	
	// SYBASE-18834 $$HEX2$$1c041004$$ENDHEX$$: $$HEX23$$34043e04310430043204380442044c0420003a043d043e043f043a04430420002304340430043b04380442044c04$$ENDHEX$$, $$HEX19$$380441043f04400430043204380442044c042000340430044204430420001404210420002000$$ENDHEX$$ABogachenkov 16.03.2026
	//cb_delete.visible = false
	//p_3.visible = false
	cb_delete_list.visible = false
	p_4.visible = false
	cb_summ.visible = false
	cb_find.visible = false
	p_10.visible = false
	
	ids_payments = create datastore 
	ids_payments.dataobject = 'd_motivational_act_payment'
	ids_payments.settransobject (sqlca)
	ids_payments.Object.DataWindow.Print.DocumentName = '$$HEX7$$1f043b0430044204350436043804$$ENDHEX$$. $$HEX6$$10043a044204200016212000$$ENDHEX$$' + dw_card.object.external_number[1]
	//   <<--

elseif ls_rep_com_type = "M" then
	this.title = "$$HEX8$$1e044204470435044204200016212000$$ENDHEX$$" + dw_card.GetItemString(1, "rep_number") + " ($$HEX10$$3c0435043d043504340436043504400420002000$$ENDHEX$$" + nvl(dw_card.GetItemString(1, "person_name"), '')  + ")"
	dw_list.DataObject = "d_manager_report_detail"
	dw_list.SetTransObject(sqlca)
	cbx_wp.visible =FALSE
	
elseif ls_rep_com_type = "+" then
	this.title = "$$HEX8$$1e044204470435044204200016212000$$ENDHEX$$" + dw_card.GetItemString(1, "rep_number") + " ($$HEX5$$1e042104100413041e04$$ENDHEX$$+)"
	dw_list.DataObject = "d_osago_report_detail"
	dw_list.SetTransObject(sqlca)
	gb_osago.visible =true
	rb_detail_policy.visible = true
	rb_direktor.visible = true
	cbx_wp.visible =FALSE

elseif ls_rep_type = 'A' then
	this.title = "$$HEX8$$1e044204470435044204200016212000$$ENDHEX$$" + dw_card.GetItemString(1, "rep_number") + " ($$HEX7$$3004330435043d04420420002000$$ENDHEX$$" + nvl(dw_card.GetItemString(1, "person_name"), "")  + ")"
	if nvl(dw_card.GetItemDecimal(1, "flag_official"), 0) = 1 and dw_card.GetItemString(1, "system") = "TIM" then
		dw_list.DataObject = "d_mid_report_detail_not_offic"
		dw_list.SetTransObject(sqlca)
		cbx_wp.visible =FALSE
	end if
	
elseif ls_rep_type = 'B' then
	this.title = "$$HEX8$$1e044204470435044204200016212000$$ENDHEX$$" + dw_card.GetItemString(1, "rep_number") + " ($$HEX7$$310440043e043a04350440042000$$ENDHEX$$" + nvl(dw_card.GetItemString(1, "person_name"), "")  + ")"
	
elseif ls_rep_type = 'S' then
	this.title = "$$HEX8$$1e044204470435044204200016212000$$ENDHEX$$" + dw_card.GetItemString(1, "rep_number") + " ($$HEX10$$3f0440043e043404300432043504460420002000$$ENDHEX$$" + nvl(dw_card.GetItemString(1, "person_name"), "") + ")"
	dw_list.DataObject = "d_sale_report_detail"
	dw_list.SetTransObject(sqlca)
	cbx_wp.visible =FALSE
	
elseif ib_ar then
	this.title = "$$HEX18$$10043a04420420004004300437043d043e0433043b043004410438043904200016212000$$ENDHEX$$" + dw_card.GetItemString(1, "rep_number") + " ($$HEX8$$310440043e043a043504400420002000$$ENDHEX$$" + nvl(dw_card.GetItemString(1, "person_name"), "") + ")"
	dw_list.DataObject = "d_mid_report_detail_quick"   //"d_sale_report_detail"
	dw_list.SetTransObject(sqlca)
end if

if nvl(dw_card.GEtItemDecimal(1, "rep_trans"), 0) > 0 then cb_delete.enabled = FALSE

//---------------------------------------------------------------------------------------------
// SYBASE-3333 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 22.04.2016 $$HEX7$$2104420430044204430441042000$$ENDHEX$$"$$HEX10$$1f0440043e0431043b0435043c043d044b043904$$ENDHEX$$"
//---------------------------------------------------------------------------------------------
// SYBASE-18397  $$HEX43$$3f0440043e043204350440044f0442044c042000410442043004420443044104200010043a044204300420003f043e04200038043d0444043e0440043c04300446043804380420003804370420001104140420002000$$ENDHEX$$ABogachenkov 26.06.2026
// $$HEX44$$370430043f0440043504420438043c042000380437043c0435043d0435043d0438044f0420003e0442044704350442043e043204200034043b044f042000320441043504450420004104420430044204430441043e043204$$ENDHEX$$, $$HEX11$$3a0440043e043c04350420001d043e0432044b043904$$ENDHEX$$, $$HEX3$$320420004204$$ENDHEX$$.$$HEX1$$4704$$ENDHEX$$. $$HEX7$$3a043d043e043f043a0443042000$$ENDHEX$$"$$HEX15$$180441043f04400430043204380442044c042000410443043c043c044304$$ENDHEX$$"

//IF nvl(dw_card.object.rep_state[1], 'N') = 'X' then 
IF nvl (dw_card.object.rep_state[1], 'N') <> 'N' then 
	cb_delete.enabled = FALSE
	cb_delete_list.enabled = FALSE
	cb_save.enabled = FALSE
	if dw_card.dataobject <> 'd_ais_report_card_ar' then cb_summ.enabled = FALSE  // $$HEX26$$14043b044f0420001004200420003e0441044204300432043b044f0435043c04200034043e044104420443043f043d043e043904$$ENDHEX$$
END IF

//$$HEX9$$1a043e043b043e043c043804350446042000$$ENDHEX$$25.02.2025 SYBASE-16255
if ls_cash_flow_code = '379' then
	dw_list.width = 0
	dw_list.height = 0
	dw_list.visible = false
	cb_delete.visible = false
	cb_delete_list.visible = false
	cb_find.visible = false
	p_3.visible = false
	p_4.visible = false
	p_10.visible = false
	this.height = this.height - 900
end if

dw_list.of_read_layout()
//	dw_list.post event ue_display()
	SQLCA.of_setautocommit( )
dw_set_stamp.SetTransObject(sqlca)
dw_list.event ue_display()

// SYBASE-19185 $$HEX2$$1c041004$$ENDHEX$$: $$HEX21$$34043e043104300432043b0435043d04380435042000400430044104410440043e04470435043a042000$$ENDHEX$$($$HEX7$$320437043d043e0441043e043204$$ENDHEX$$)   ABogachenkov 25.05.2026
ll_rcnt = dw_list.rowCount ()
if dw_list.DataObject = "d_motivact_detail" and ll_rcnt > 0 then
	ldec_pp_sum = dw_list.object.compute_3[ll_rcnt]		// $$HEX23$$410443043c043c04300420003e043f043b043004470435043d043d043e04390420003f04400435043c0438043804$$ENDHEX$$
	this.uf_set_sum_plan_backcolor (idec_sum_plan, ldec_pp_sum)
end if

// $$HEX24$$3f0440043004320438043b044c043d0435043504200044043e0440043c04380440043e04320430043d04380435042000$$ENDHEX$$ls_filter $$HEX14$$3f043504400435043d043504410442043804200041044e0434043004$$ENDHEX$$, $$HEX19$$38043d0430044704350420003d04350420003e043f0440043504340435043b04380442044c04$$ENDHEX$$, $$HEX12$$470442043e0420003f0440043e04340443043a0442042000$$ENDHEX$$= $$HEX6$$3e044104300433043e040900$$ENDHEX$$-->>
if ls_rep_type = 'A' or ls_rep_type = 'B' then
	if ll_flag_oficial = 3 and dw_list.DataObject = 'd_mid_report_detail_quick' then
		//SUPRT-12203 + SYBASE-14237 + SYBASE-16479  ABogachenkov 04.03.2025
		// dw_list.DataObject = "d_mid_report_detail_quick" - $$HEX19$$34043b044f0420003a043e043c043804410441043804390420001004330435043d0442043004$$ENDHEX$$/$$HEX7$$110440043e043a04350440043004$$ENDHEX$$
		// $$HEX17$$150441043b04380420001a043e043d04410443043b044c04420430043d0442042000$$ENDHEX$$($$HEX2$$2e041b04$$ENDHEX$$/$$HEX2$$24041b04$$ENDHEX$$/$$HEX2$$18041f04$$ENDHEX$$, $$HEX74$$410420003a043e0442043e0440044b043c042000430420001304200421042000370430043a043b044e04470435043d0420003004330435043d04420441043a0438043904200034043e0433043e0432043e044004200031043504370420003f0440043004320430042000370430043a043b044e04470435043d0438044f04200034043e0433043e0432043e0440043e0432042000$$ENDHEX$$
		//    $$HEX83$$410442044004300445043e04320430043d0438044f04200038043b0438042000410420003a043e0442043e0440044b043c042000430420001304200421042000370430043a043b044e04470435043d04200034043e0433043e0432043e04400420003d04300420003e043a043004370430043d043804350420003a043e043d04410443043b044c0442043004460438043e043d043d044b0445042000430441043b0443043304$$ENDHEX$$) $$HEX17$$38042000420438043f0420003a043e043c0438044104410438043804200032042000$$ENDHEX$$
		//    $$HEX24$$3e044204470435044204350420003a043e043d04410443043b044c0442043004460438043e043d043d0430044f042000$$ENDHEX$$, $$HEX34$$42043e04200034043e043b0436043d044b04200032044b0432043e0434043804420441044f042000420438043f044b04200034043e0433043e0432043e04400430042000$$ENDHEX$$ID 162, 161, 71, 67, 100, 98 
		// $$HEX17$$150441043b04380420001a043e043d04410443043b044c04420430043d0442042000$$ENDHEX$$($$HEX2$$2e041b04$$ENDHEX$$/$$HEX2$$24041b04$$ENDHEX$$/$$HEX2$$18041f04$$ENDHEX$$) $$HEX41$$38042000420438043f0420003a043e043c04380441044104380438042000320420003e044204470435044204350420003a043e043d04410443043b044c0442043004460438043e043d043d0430044f042000$$ENDHEX$$+ $$HEX8$$3f0440043e04340443043a0442042000$$ENDHEX$$=$$HEX5$$3e044104300433043e04$$ENDHEX$$, $$HEX20$$42043e04200034043e043b0436043d044b04200032044b0432043e0434043804420441044f042000$$ENDHEX$$
		//    $$HEX19$$420438043f044b04200034043e0433043e0432043e04400430042000140412041e0423042000$$ENDHEX$$ID 107,135, 99
//		for i=1 to dw_list.rowCount ()
//			// $$HEX27$$4104420440043e043a043804200041042000410443043c043c0430043c04380420003f0440043e043f04430441043a04300435043c04$$ENDHEX$$
//			if isNull (dw_list.Object.insure_kind[i]) then continue
//			if dw_list.Object.insure_kind[i] = '$$HEX5$$1e042104100413041e04$$ENDHEX$$' then ll_osago ++
//			if dw_list.Object.insure_kind[i] <> '$$HEX5$$1e042104100413041e04$$ENDHEX$$' then ll_notos ++
//		next
		ll_osago = long (dw_list.Describe ("Evaluate('sum (if (if (isNull (insure_kind), ~~'~~', insure_kind) = ~~'$$HEX5$$1e042104100413041e04$$ENDHEX$$~~', 1, 0) for all)', "+ string (dw_list.rowCount ()) +")"))
		ll_notos = long (dw_list.Describe ("Evaluate('sum (if (if (isNull (insure_kind), ~~'$$HEX5$$1e042104100413041e04$$ENDHEX$$~~', insure_kind) <> ~~'$$HEX5$$1e042104100413041e04$$ENDHEX$$~~', 1, 0) for all)', "+ string (dw_list.rowCount ()) +")"))
	end if
	
	if ll_flag_oficial = 3 then
		if ll_osago > 0 and ll_notos = 0 then
			ls_filter = 'basis_type_id in (107, 135, 99)'
		elseif ll_osago = 0 and ll_notos > 0 then
			ls_filter = 'basis_type_id in (162, 161, 71, 67, 100, 98)'
		else
			ls_filter = 'basis_type_id in (162, 161, 71, 67, 100, 98, 107, 135, 99)'
		end if
		
	else
		// ll_flag_oficial = 0
		if ls_rep_type = 'A'	then
			ls_filter = 'basis_type_id in (51,110,151,149)'
		else
			// 'B'			
			ls_filter = 'basis_type_id in (51,110,151,149,49,118)'
		end if
	end if
	is_rawFilter = ls_filter
	
	// SUPRT-13120  AIS - $$HEX28$$3d0435043b044c0437044f04200032044b0431044004300442044c04200034044004430433043e0439042000100414042000200020002000$$ENDHEX$$ABogachenkov  23.05.2025   -->>
	//ls_filter += ' AND (state in ("1", "2") AND ('+ string (ldt_external_date, "yyyy-mm-dd") +' between date_from and date_to) '+ &
	//				 '   OR state = "3" AND ('+ string (ldt_external_date, "yyyy-mm-dd") +' between date_from and date_cancel)) '
	// $$HEX33$$1f044004350434044b04340443044904350435042000430441043b043e043204380435042000440438043b044c0442044004300420003f043e04470435043c044304$$ENDHEX$$-$$HEX21$$42043e0420003f043504400435044104420430043b043e0420004004300431043e044204300442044c04$$ENDHEX$$. $$HEX16$$1d0435043c043d043e0433043e04200043043f0440043e044104420438043b04$$ENDHEX$$:
	// $$HEX2$$12042000$$ENDHEX$$dddw_basis_list_entity:  date_to = case when ag.state = '3' then ag.date_cancel else ag.date_to end
	
	ls_filter += ' AND state in ("1", "2", "3") AND ('+ string (ldt_external_date, "yyyy-mm-dd") +' between date_from and date_to)'
	//  <<--
	IF ldec_ag_id > 0 THEN
		ls_filter += ' OR  mis_ag_id = ' + STRING (ldec_ag_id)
	END IF

	if dw_card.GEtChild ("ag_id", ldw_ag) = 1 then
		// $$HEX4$$3d04350442042000$$ENDHEX$$AutoRetrieve
		ldw_ag.SetTransObject (SQLCA)
		ll_rows = ldw_ag.Retrieve (ldec_entity_id)
	
		ll_rc = ldw_ag.setfilter (ls_filter)
		ldw_ag.filter ()
	
		if ldw_ag.RowCount () = 0 then dw_card.object.b_all_ag.visible = 1
	end if
end if
//  <<--

//uf_check_spetial_right() commented //SYBASE-19051 20260325 Gronskiy


end event

on w_middleman_report_card.create
int iCurrent
call super::create
this.cb_1=create cb_1
this.pb_load_percent=create pb_load_percent
this.pb_sum_plan=create pb_sum_plan
this.sle_load_percent=create sle_load_percent
this.st_load_percent=create st_load_percent
this.sle_sum_plan=create sle_sum_plan
this.st_sum_plan=create st_sum_plan
this.sle_add_ag=create sle_add_ag
this.st_add_ag=create st_add_ag
this.p_show_agr=create p_show_agr
this.p_10=create p_10
this.cb_delete_list=create cb_delete_list
this.p_6=create p_6
this.p_5=create p_5
this.p_4=create p_4
this.p_3=create p_3
this.p_2=create p_2
this.p_1=create p_1
this.cbx_test=create cbx_test
this.cb_summ=create cb_summ
this.cbx_report_new=create cbx_report_new
this.cbx_group=create cbx_group
this.cb_find=create cb_find
this.cb_delete=create cb_delete
this.cb_save=create cb_save
this.cb_email=create cb_email
this.cb_file=create cb_file
this.cb_close=create cb_close
this.dw_list=create dw_list
this.p_7=create p_7
this.p_9=create p_9
this.cbx_dvou=create cbx_dvou
this.dw_set_stamp=create dw_set_stamp
this.cbx_wp=create cbx_wp
this.dw_card=create dw_card
this.rb_direktor=create rb_direktor
this.rb_detail_policy=create rb_detail_policy
this.dw_audit=create dw_audit
this.dw_cdp_list=create dw_cdp_list
this.cb_show_agr=create cb_show_agr
this.gb_osago=create gb_osago
this.dw_1=create dw_1
iCurrent=UpperBound(this.Control)
this.Control[iCurrent+1]=this.cb_1
this.Control[iCurrent+2]=this.pb_load_percent
this.Control[iCurrent+3]=this.pb_sum_plan
this.Control[iCurrent+4]=this.sle_load_percent
this.Control[iCurrent+5]=this.st_load_percent
this.Control[iCurrent+6]=this.sle_sum_plan
this.Control[iCurrent+7]=this.st_sum_plan
this.Control[iCurrent+8]=this.sle_add_ag
this.Control[iCurrent+9]=this.st_add_ag
this.Control[iCurrent+10]=this.p_show_agr
this.Control[iCurrent+11]=this.p_10
this.Control[iCurrent+12]=this.cb_delete_list
this.Control[iCurrent+13]=this.p_6
this.Control[iCurrent+14]=this.p_5
this.Control[iCurrent+15]=this.p_4
this.Control[iCurrent+16]=this.p_3
this.Control[iCurrent+17]=this.p_2
this.Control[iCurrent+18]=this.p_1
this.Control[iCurrent+19]=this.cbx_test
this.Control[iCurrent+20]=this.cb_summ
this.Control[iCurrent+21]=this.cbx_report_new
this.Control[iCurrent+22]=this.cbx_group
this.Control[iCurrent+23]=this.cb_find
this.Control[iCurrent+24]=this.cb_delete
this.Control[iCurrent+25]=this.cb_save
this.Control[iCurrent+26]=this.cb_email
this.Control[iCurrent+27]=this.cb_file
this.Control[iCurrent+28]=this.cb_close
this.Control[iCurrent+29]=this.dw_list
this.Control[iCurrent+30]=this.p_7
this.Control[iCurrent+31]=this.p_9
this.Control[iCurrent+32]=this.cbx_dvou
this.Control[iCurrent+33]=this.dw_set_stamp
this.Control[iCurrent+34]=this.cbx_wp
this.Control[iCurrent+35]=this.dw_card
this.Control[iCurrent+36]=this.rb_direktor
this.Control[iCurrent+37]=this.rb_detail_policy
this.Control[iCurrent+38]=this.dw_audit
this.Control[iCurrent+39]=this.dw_cdp_list
this.Control[iCurrent+40]=this.cb_show_agr
this.Control[iCurrent+41]=this.gb_osago
this.Control[iCurrent+42]=this.dw_1
end on

on w_middleman_report_card.destroy
call super::destroy
destroy(this.cb_1)
destroy(this.pb_load_percent)
destroy(this.pb_sum_plan)
destroy(this.sle_load_percent)
destroy(this.st_load_percent)
destroy(this.sle_sum_plan)
destroy(this.st_sum_plan)
destroy(this.sle_add_ag)
destroy(this.st_add_ag)
destroy(this.p_show_agr)
destroy(this.p_10)
destroy(this.cb_delete_list)
destroy(this.p_6)
destroy(this.p_5)
destroy(this.p_4)
destroy(this.p_3)
destroy(this.p_2)
destroy(this.p_1)
destroy(this.cbx_test)
destroy(this.cb_summ)
destroy(this.cbx_report_new)
destroy(this.cbx_group)
destroy(this.cb_find)
destroy(this.cb_delete)
destroy(this.cb_save)
destroy(this.cb_email)
destroy(this.cb_file)
destroy(this.cb_close)
destroy(this.dw_list)
destroy(this.p_7)
destroy(this.p_9)
destroy(this.cbx_dvou)
destroy(this.dw_set_stamp)
destroy(this.cbx_wp)
destroy(this.dw_card)
destroy(this.rb_direktor)
destroy(this.rb_detail_policy)
destroy(this.dw_audit)
destroy(this.dw_cdp_list)
destroy(this.cb_show_agr)
destroy(this.gb_osago)
destroy(this.dw_1)
end on

event close;call super::close;// SYBASE-17221  $$HEX29$$14043e044004300431043e0442043a043004200038043d044204350440044404350439044104300420003e0442044704350442043e0432042000$$ENDHEX$$($$HEX18$$3c043e044204380432043004460438043e043d043d044b043504200030043a0442044b04$$ENDHEX$$) ABogachenkov 21.07.2025
if isValid (ids_payments) then destroy ids_payments
if isValid (iw_paiments) then close (iw_paiments)

end event

event pfc_postopen;call super::pfc_postopen;SQLCA.of_restoreautocommit( )
end event

type cb_1 from commandbutton within w_middleman_report_card
boolean visible = false
integer x = 2629
integer y = 2304
integer width = 343
integer height = 92
integer taborder = 120
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
string text = "none"
end type

event clicked;long	ll_row, ll_count, ll_auto_include_to_act, ll_rc
decimal	ld_com_id, ld_period_id, ld_rep_id, ld_det_id, ldec_rep_sum, ldec_pp_sum=0
decimal{2}	ld_total, ld_delta, ld_sum_plan
decimal ld_sum	

ld_rep_id = dw_card.GetItemDecimal(1, "rep_id")

	sqlca.of_setautocommit( )
	sqlca.usp_ar_get_total_sum(ld_rep_id, ld_sum)
	sqlca.of_restoreautocommit( )
	messagebox('',string(nvl(ld_sum,-9999)))
end event

type pb_load_percent from u_pb within w_middleman_report_card
boolean visible = false
integer x = 4059
integer y = 428
integer width = 110
integer height = 96
integer taborder = 110
string text = ""
boolean originalsize = true
string picturename = "Custom072!"
string disabledname = "Close!"
string powertiptext = "$$HEX9$$180437043c0435043d04380442044c042000$$ENDHEX$$% $$HEX8$$3d04300433044004430437043a043804$$ENDHEX$$"
end type

event clicked;call super::clicked;// SYBASE-19185 $$HEX2$$1c041004$$ENDHEX$$: $$HEX21$$34043e043104300432043b0435043d04380435042000400430044104410440043e04470435043a042000$$ENDHEX$$($$HEX7$$320437043d043e0441043e043204$$ENDHEX$$)   ABogachenkov 12.05.2026
//
str_array_str lstr_prm
string  ls_value, ls_error, ls_rep_state_db
dec     ldec_value, ldec_rep_sum
boolean lb_autocommit

// SYBASE-18397  $$HEX43$$3f0440043e043204350440044f0442044c042000410442043004420443044104200010043a044204300420003f043e04200038043d0444043e0440043c04300446043804380420003804370420001104140420002000$$ENDHEX$$ABogachenkov 25.06.2026
if parent.uf_check_rep_state ('$$HEX10$$180437043c0435043d0435043d04380435042000$$ENDHEX$$% $$HEX8$$3d04300433044004430437043a043804$$ENDHEX$$', ls_rep_state_db) < 1 then return 0

// lstr_prm.info   - $$HEX16$$3b044e04310430044f04200038043d0444043e0440043c043004460438044f04$$ENDHEX$$
// lstr_prm.arg[1] - $$HEX14$$3704300433043e043b043e0432043e043a0420003e043a043d043004$$ENDHEX$$
// lstr_prm.arg[2] - $$HEX22$$420435043a04410442042000370430043f0440043e0441043004200037043d043004470435043d0438044f04$$ENDHEX$$
// lstr_prm.arg[3] - $$HEX3$$420438043f04$$ENDHEX$$: 'decimal', 'numeric', 'string' ($$HEX19$$34043b044f0420003404300442044b0420003504410442044c0420003e043a043d043e042000$$ENDHEX$$w_date_request)
// lstr_prm.arg[4] - $$HEX10$$3c04300441043a043004200034043b044f042000$$ENDHEX$$EditMask
// lstr_prm.arg[5] - $$HEX24$$3e043f04460438043e043d0430043b044c043d043e04200048043804400438043d04300420003f043e043b044f042000$$ENDHEX$$EditMask ($$HEX13$$3f043e04200043043c043e043b04470430043d0438044e042000$$ENDHEX$$590)
// lstr_prm.arg[6] - $$HEX32$$3e043f04460438043e043d0430043b044c043d043e04350420003d043004470430043b044c043d043e043504200037043d043004470435043d04380435042000$$ENDHEX$$

lstr_prm.info ='w_middleman_report_card'
lstr_prm.arg[1] = '$$HEX17$$1c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$'
lstr_prm.arg[2] = '$$HEX23$$23043a043004360438044204350420003d043e0432043e043504200037043d043004470435043d04380435042000$$ENDHEX$$% $$HEX8$$3d04300433044004430437043a043804$$ENDHEX$$'
lstr_prm.arg[3] = 'decimal'
lstr_prm.arg[4] = '##0.#'
lstr_prm.arg[6] = string (idec_load_percent * 100, '##0.#')

openWithParm (w_mask_value_request, lstr_prm)

ls_value = trim (nvl (message.stringParm, ''))

if ls_value = '' or ls_value = '-1' then
	// $$HEX61$$3e0442043a043004370420003e0442042000320432043e043404300420003d043e0432043e0433043e04200037043d043004470435043d0438044f04200038043b04380420003e044804380431043a04300420003f04350440043504340430044704380420003f043004400430043c043504420440043e043204$$ENDHEX$$
	return
end if

ldec_value = dec (ls_value) / 100

if ldec_value <= 0 then
	messageBox ('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX30$$120432043504340435043d043e0420003d04350434043e043f0443044104420438043c043e043504200037043d043004470435043d04380435042000$$ENDHEX$$% $$HEX8$$3d04300433044004430437043a043804$$ENDHEX$$: '+ ls_value, StopSign!)
	
else
    select convert (numeric(20, 2), round(sum (:ldec_value * paid_sum), 2)) into :ldec_rep_sum
      from ais_motivact_detail
     where rep_id = :idec_repid ;
	 
	if sqlca.sqlcode < 0 then
		messageBox ('$$HEX9$$1e044804380431043a043004200011041404$$ENDHEX$$', '$$HEX20$$1d04350420004304340430043b043e0441044c0420003e0431043d043e043204380442044c042000$$ENDHEX$$% $$HEX32$$3d04300433044004430437043a043804200034043b044f0420003c043e044204380432043004460438043e043d043d043e0433043e04200030043a0442043004$$ENDHEX$$. $$HEX35$$1e044804380431043a04300420003f044004380420003e043f0440043504340435043b0435043d04380438042000410443043c043c044b0420003e0442044704350442043004$$ENDHEX$$: ~n'+ &
		   sqlca.sqlerrtext, StopSign!)
		return
	end if	
	
	lb_autocommit = sqlca.autocommit
	if sqlca.autocommit then sqlca.autocommit = false
	
	update dbo.ais_motivact_add_agreement set load_percent = :ldec_value where rep_id = :idec_repid ;
	
	if sqlca.sqlcode < 0 then
		ls_error = sqlca.sqlerrtext
		rollback ;
		messageBox ('$$HEX9$$1e044804380431043a043004200011041404$$ENDHEX$$', '$$HEX28$$1e044804380431043a04300420003f044004380420003f043e043f044b0442043a04350420003e0431043d043e043204380442044c042000$$ENDHEX$$% $$HEX32$$3d04300433044004430437043a043804200034043b044f0420003c043e044204380432043004460438043e043d043d043e0433043e04200030043a0442043004$$ENDHEX$$: ~n'+ ls_error, StopSign!)
		
	else
		update dbo.ais_report set rep_sum = :ldec_rep_sum where rep_id = :idec_repid ;

		if sqlca.sqlcode < 0 then
			ls_error = sqlca.sqlerrtext
			rollback ;
			messageBox ('$$HEX9$$1e044804380431043a043004200011041404$$ENDHEX$$', '$$HEX34$$1e044804380431043a04300420003f044004380420003e0431043d043e0432043b0435043d04380438042000410443043c043c044b0420003e0442044704350442043004$$ENDHEX$$: ~n'+ ls_error, StopSign!)

		else
			commit ;
			idec_load_percent = ldec_value
			sle_load_percent.text = string (idec_load_percent * 100, '##0.#')
			
			// $$HEX20$$3e0431043d043e04320438043c042000410443043c043c04430420003e0442044704350442043004$$ENDHEX$$
			dw_card.event pfc_retrieve ()
			
			// $$HEX8$$3e0431043d043e04320438043c042000$$ENDHEX$$% $$HEX40$$3d04300433044004430437043a043804200038042000410443043c043c04430420003e044204470435044204300420003204200041043f04380441043a04350420003e0442044704350442043e043204$$ENDHEX$$
			parent.uf_refresh_parentwindow (-1, idec_load_percent, ldec_rep_sum, -1)
			
		end if
	end if
	
	if lb_autocommit then sqlca.autocommit = true

end if

end event

type pb_sum_plan from u_pb within w_middleman_report_card
boolean visible = false
integer x = 3351
integer y = 428
integer width = 110
integer height = 96
integer taborder = 100
string text = ""
boolean originalsize = true
string picturename = "Custom072!"
string disabledname = "Close!"
string powertiptext = "$$HEX13$$180437043c0435043d04380442044c0420003f043b0430043d04$$ENDHEX$$"
end type

event clicked;call super::clicked;// SYBASE-19185 $$HEX2$$1c041004$$ENDHEX$$: $$HEX21$$34043e043104300432043b0435043d04380435042000400430044104410440043e04470435043a042000$$ENDHEX$$($$HEX7$$320437043d043e0441043e043204$$ENDHEX$$)   ABogachenkov 12.05.2026
//
str_array_str lstr_prm
string ls_value, ls_rep_state_db
dec    ldec_value, ldec_pp_sum=0, ldec_plan, ldec_premium_sum_min=10000
long   ll_rcnt

ll_rcnt = dw_list.rowCount ()
if ll_rcnt <= 0 then return   // $$HEX26$$3e044204410443044204410442043204430435044204200034043504420430043b04380437043004460438044f0420001c041004$$ENDHEX$$

// SYBASE-18397  $$HEX43$$3f0440043e043204350440044f0442044c042000410442043004420443044104200010043a044204300420003f043e04200038043d0444043e0440043c04300446043804380420003804370420001104140420002000$$ENDHEX$$ABogachenkov 25.06.2026
if parent.uf_check_rep_state ('$$HEX21$$180437043c0435043d0435043d04380435042000410443043c043c044b0420003f043b0430043d043004$$ENDHEX$$', ls_rep_state_db) < 1 then return 0

ldec_pp_sum = dw_list.object.compute_3[ll_rcnt]		// $$HEX23$$410443043c043c04300420003e043f043b043004470435043d043d043e04390420003f04400435043c0438043804$$ENDHEX$$

// $$HEX12$$1f043e04200043043c043e043b04470430043d0438044e04$$ENDHEX$$, $$HEX35$$3d043e0432043e043504200037043d043004470435043d043804350420003f043b0430043d04300420003e043f0440043504340435043b044f0435043c042000420430043a04$$ENDHEX$$: $$HEX35$$3804370420001c041004200031043504400435043c042000210443043c043c04430420003e043f043b043004470435043d043d043e04390420003f04400435043c0438043804$$ENDHEX$$
// $$HEX77$$380420003e043a044004430433043b044f0435043c042000350451042000320420003c0435043d044c04480443044e042000410442043e0440043e043d04430420004104200043044704350442043e043c0420003c0438043d0438043c0430043b044c043d043e0439042000410443043c043c04300420003e043f043b043004470435043d043d043e04390420003f04400435043c0438043804$$ENDHEX$$
select dbo.fn_ais_get_vague_parameter ('motivact_premium_sum_min') into :ls_value FROM (select 'One' as 'X') T ;
if sqlca.sqlcode < 0 then
	messageBox ('$$HEX9$$1e044804380431043a043004200011041404$$ENDHEX$$', '$$HEX81$$1e044804380431043a04300420003f044004380420003f043e043b044304470435043d043804380420003c0438043d0438043c0430043b044c043d043e0439042000410443043c043c04300420003e043f043b043004470435043d043d043e04390420003f04400435043c0438043804200034043b044f0420003a043e044004400435043a044204380440043e0432043a04380420003f043b0430043d0430042000$$ENDHEX$$(fn_ais_get_vague_parameter): ~n'+ &
			sqlca.sqlerrtext, StopSign!)
else
	ldec_plan = dec (trim (nvl (ls_value,'0')))	// $$HEX28$$42043e043b044c043a043e04200034043b044f0420003f0440043e043204350440043a043804200037043d043004470435043d0438044f04$$ENDHEX$$
	if ldec_plan > 0 then ldec_premium_sum_min = ldec_plan
end if
ldec_plan = Truncate (ldec_pp_sum / ldec_premium_sum_min, 0) * ldec_premium_sum_min
if ldec_plan = 0 then ldec_plan = idec_sum_plan

// lstr_prm.info   - $$HEX16$$3b044e04310430044f04200038043d0444043e0440043c043004460438044f04$$ENDHEX$$
// lstr_prm.arg[1] - $$HEX14$$3704300433043e043b043e0432043e043a0420003e043a043d043004$$ENDHEX$$
// lstr_prm.arg[2] - $$HEX22$$420435043a04410442042000370430043f0440043e0441043004200037043d043004470435043d0438044f04$$ENDHEX$$
// lstr_prm.arg[3] - $$HEX3$$420438043f04$$ENDHEX$$: 'decimal', 'numeric', 'string' ($$HEX19$$34043b044f0420003404300442044b0420003504410442044c0420003e043a043d043e042000$$ENDHEX$$w_date_request)
// lstr_prm.arg[4] - $$HEX10$$3c04300441043a043004200034043b044f042000$$ENDHEX$$EditMask
// lstr_prm.arg[5] - $$HEX24$$3e043f04460438043e043d0430043b044c043d043e04200048043804400438043d04300420003f043e043b044f042000$$ENDHEX$$EditMask ($$HEX13$$3f043e04200043043c043e043b04470430043d0438044e042000$$ENDHEX$$590)
// lstr_prm.arg[6] - $$HEX32$$3e043f04460438043e043d0430043b044c043d043e04350420003d043004470430043b044c043d043e043504200037043d043004470435043d04380435042000$$ENDHEX$$

lstr_prm.info ='w_middleman_report_card'
lstr_prm.arg[1] = '$$HEX17$$1c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$'
lstr_prm.arg[2] = '$$HEX29$$23043a043004360438044204350420003d043e0432043e043504200037043d043004470435043d043804350420003f043b0430043d0430042000$$ENDHEX$$($$HEX7$$3c0435043d044c04480435042000$$ENDHEX$$'+ string (ldec_pp_sum, '#,##0.00') +')'
lstr_prm.arg[3] = 'decimal'
lstr_prm.arg[4] = '########0.00'
lstr_prm.arg[6] = string (ldec_plan, '#,##0.00')

_repeat_:
openWithParm (w_mask_value_request, lstr_prm)

ls_value = trim (nvl (message.stringParm, ''))

if ls_value = '' or ls_value = '-1' then
	// $$HEX61$$3e0442043a043004370420003e0442042000320432043e043404300420003d043e0432043e0433043e04200037043d043004470435043d0438044f04200038043b04380420003e044804380431043a04300420003f04350440043504340430044704380420003f043004400430043c043504420440043e043204$$ENDHEX$$
	return
end if

ldec_value = dec (ls_value)

if ldec_value <= 0 then
	messageBox ('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX35$$120432043504340435043d043e0420003d04350434043e043f0443044104420438043c043e043504200037043d043004470435043d043804350420003f043b0430043d043004$$ENDHEX$$: '+ ls_value, StopSign!)
	
else
	if ldec_value > ldec_pp_sum then
		// $$HEX18$$3d043e04320430044f042000410443043c043c04300420003f043b0430043d0430042000$$ENDHEX$$> $$HEX23$$410443043c043c04300420003e043f043b043004470435043d043d043e04390420003f04400435043c0438043804$$ENDHEX$$
		if messageBox ('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX55$$120432043504340435043d043d043e043504200037043d043004470435043d043804350420003f043b0430043d043004200031043e043b044c04480435042000410443043c043c044b0420003e043f043b043004470435043d043d043e04390420003f04400435043c0438043804$$ENDHEX$$. '+ & 
		   '$$HEX41$$25043e044204380442043504200041043a043e044004400435043a044204380440043e043204300442044c042000320432043504340435043d043d043e043504200037043d043004470435043d0438043504$$ENDHEX$$?', Question!, YesNo!, 1) = 1 then
			lstr_prm.arg[6] = string (ldec_value, '#,##0.00')
			goto _repeat_
		end if
	end if

	if idec_sum_plan = ldec_value then return  // $$HEX26$$37043d043004470435043d043804350420003f043b0430043d04300420003d04350420003c0435043d044f043b043e0441044c04$$ENDHEX$$

	update dbo.ais_motivact_add_agreement set sum_plan = :ldec_value where rep_id = :idec_repid ;
	
	if sqlca.sqlcode < 0 then
		messageBox ('$$HEX9$$1e044804380431043a043004200011041404$$ENDHEX$$', '$$HEX63$$1e044804380431043a04300420003f044004380420003f043e043f044b0442043a04350420003e0431043d043e043204380442044c042000410443043c043c04430420003f043b0430043d043004200034043b044f0420003c043e044204380432043004460438043e043d043d043e0433043e04200030043a0442043004$$ENDHEX$$: ~n'+ sqlca.sqlerrtext, StopSign!)
		
	else
		if sqlca.autocommit = false then 
			commit ;
		end if
		
		idec_sum_plan = ldec_value
		sle_sum_plan.text = string (idec_sum_plan, '#,##0.00')
		parent.uf_set_sum_plan_backcolor (idec_sum_plan, ldec_pp_sum)		// SYBASE-19185 
		
		// $$HEX36$$3e0431043d043e04320438043c042000410443043c043c04430420003f043b0430043d04300420003204200041043f04380441043a04350420003e0442044704350442043e043204$$ENDHEX$$
		parent.uf_refresh_parentwindow (idec_sum_plan, -1, -1, -1)
	end if
end if

end event

type sle_load_percent from singlelineedit within w_middleman_report_card
boolean visible = false
integer x = 3854
integer y = 436
integer width = 192
integer height = 76
integer taborder = 90
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
boolean autohscroll = false
boolean displayonly = true
end type

type st_load_percent from statictext within w_middleman_report_card
boolean visible = false
integer x = 3515
integer y = 448
integer width = 320
integer height = 52
integer textsize = -8
integer weight = 700
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = "% $$HEX8$$3d04300433044004430437043a043804$$ENDHEX$$"
alignment alignment = right!
boolean focusrectangle = false
end type

type sle_sum_plan from singlelineedit within w_middleman_report_card
boolean visible = false
integer x = 2862
integer y = 436
integer width = 471
integer height = 76
integer taborder = 80
integer textsize = -8
integer weight = 700
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
boolean autohscroll = false
boolean displayonly = true
end type

type st_sum_plan from statictext within w_middleman_report_card
boolean visible = false
integer x = 2674
integer y = 448
integer width = 169
integer height = 52
integer textsize = -8
integer weight = 700
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = "$$HEX4$$1f043b0430043d04$$ENDHEX$$"
alignment alignment = right!
boolean focusrectangle = false
end type

type sle_add_ag from singlelineedit within w_middleman_report_card
boolean visible = false
integer x = 2862
integer y = 248
integer width = 329
integer height = 76
integer taborder = 70
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
boolean displayonly = true
end type

type st_add_ag from statictext within w_middleman_report_card
boolean visible = false
integer x = 2674
integer y = 260
integer width = 169
integer height = 52
integer textsize = -8
integer weight = 700
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = "ID $$HEX2$$14042104$$ENDHEX$$"
alignment alignment = right!
boolean focusrectangle = false
end type

type p_show_agr from picture within w_middleman_report_card
boolean visible = false
integer x = 2757
integer y = 2296
integer width = 73
integer height = 64
boolean originalsize = true
string picturename = "AddWatch5!"
boolean focusrectangle = false
end type

event clicked;cb_show_agr.event clicked ()

end event

type p_10 from picture within w_middleman_report_card
integer x = 1033
integer y = 2296
integer width = 73
integer height = 64
boolean bringtotop = true
boolean enabled = false
boolean originalsize = true
string picturename = "DeleteWatch5!"
boolean focusrectangle = false
end type

type cb_delete_list from u_cb within w_middleman_report_card
integer x = 1015
integer y = 2272
integer width = 567
integer height = 112
integer taborder = 120
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "     $$HEX17$$2304340430043b04380442044c0420003f043e04200041043f04380441043a044304$$ENDHEX$$"
end type

event clicked;call super::clicked;long	ll_row, ll_count, ll_auto_include_to_act
decimal	ld_com_id, ld_period_id, ld_rep_id
decimal{2}	ld_total
string ls_error, ls_value, ls_state, ls_rep_com_type, ls_flag_correct, ls_rep_state_db
decimal ld_sum									// SYBASE-19203  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 07.05.2026  $$HEX37$$14043e044004300431043e0442043a043004200018043d0442043504400444043504390441043004200010043a044204300420004004300437043d043e0433043b043004410438043904$$ENDHEX$$, $$HEX23$$4004300441043f0440043e0441044204400430043d0435043d043804350420003d04300420004204300431043b04$$ENDHEX$$. ais_quasi_comm

n_cst_renins_security lnv_sec  
boolean lb_user_can_delete_storno

// $$HEX13$$1f0440043e043204350440043a04300420003f04400430043204$$ENDHEX$$
if left(nvl(dw_card.GetItemString(1, "rep_type"), ""),1) = "A" then
 	if  gnv_app.ib_admin_role or gnv_app.ib_form_report  then
		
	else
		if nvl(dw_card.GetItemString(1, "rep_com_type"), "") <> "+" then
			MessageBox('$$HEX3$$100418042104$$ENDHEX$$2','$$HEX46$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d043004200040043504340430043a044204380440043e04320430043d0438043504200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$')
			return
		end if
	end if	
end if

// $$HEX21$$1f0440043e043204350440043a04300420004104420430044204430441043004200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$
// SYBASE-18397  $$HEX43$$3f0440043e043204350440044f0442044c042000410442043004420443044104200010043a044204300420003f043e04200038043d0444043e0440043c04300446043804380420003804370420001104140420002000$$ENDHEX$$ABogachenkov 25.06.2026
//if nvl(dw_card.GetItemString(1, "rep_state"), "N") <> "N" then
//	MessageBox("$$HEX18$$2304340430043b0435043d043804350420003804370420003e0442044704350442043004$$ENDHEX$$", '$$HEX35$$2304340430043b0435043d0438043504200040043004370440043504480435043d043e04200042043e043b044c043a043e04200034043b044f04200030043a0442043e043204$$ENDHEX$$-$$HEX20$$3e0442044704350442043e043204200041043e0420004104420430044204430441043e043c042000$$ENDHEX$$"$$HEX5$$1d041e0412042b041904$$ENDHEX$$"')
//	return 0
//end if
if parent.uf_check_rep_state ('$$HEX18$$2304340430043b0435043d043804350420003804370420003e0442044704350442043004$$ENDHEX$$', ls_rep_state_db) < 1 then return 0

//SYBASE-7453 $$HEX3$$100418042104$$ENDHEX$$. $$HEX3$$2d0426041f04$$ENDHEX$$. $$HEX23$$14043e043f043e043b043d0435043d043804350420003f043e04200040043504350441044204400430043c042000$$ENDHEX$$+ $$HEX8$$1f0440043e043204350440043a043804$$ENDHEX$$. 2021-09-24 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 
//$$HEX44$$210443043c043c0443042000320420004d043b0435043a04420440043e043d043d043e043c04200030043a044204350420003d04300434043e0420003a043e044004400435043a044204380440043e043204300442044c04$$ENDHEX$$, $$HEX64$$350441043b04380420003f043e0441043b043504200041043e043704340430043d0438044f0420003e044204470451044204300420003f0440043e04380437043e0448043b0438042000380437043c0435043d0435043d0438044f0420004104200041043f04380441043a04350420003a043e043c0438044104410438043904$$ENDHEX$$
//$$HEX9$$1c043e0433043b0438042000470442043e04$$ENDHEX$$-$$HEX33$$42043e0420004304340430043b04380442044c0420003804370420003e0442044704510442043004200038043b043804200034043e04310430043204380442044c04$$ENDHEX$$, $$HEX36$$3204200042043e043c0420004704380441043b0435042000380420004704350440043504370420003604430440043d0430043b042000380437043c0435043d0435043d0438043904$$ENDHEX$$
//$$HEX32$$1a043e04340420003f0440043e043204350440043a04380420001204380434043004200010043a04420430042000370430043a0440044b043204300435043c04$$ENDHEX$$.

//// $$HEX18$$1f0440043e043204350440043a04300420001204380434043004200010043a0442043004$$ENDHEX$$. $$HEX42$$1804370420002d043b0435043a04420440043e043d043d044b044504200030043a0442043e04320420003d0438044704350433043e0420004304340430043b044f0442044c0420003d0435043b044c0437044f04$$ENDHEX$$!
//// SYBASE-6077 2020-05-07 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.
//if nvl(dw_card.GetItemNumber(1, "sign_elec"), 0) = 1 then
//	MessageBox("$$HEX18$$2304340430043b0435043d043804350420003804370420003e0442044704350442043004$$ENDHEX$$", '$$HEX14$$14043b044f0420001204380434043004200010043a04420430042000$$ENDHEX$$"$$HEX11$$2d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$" $$HEX18$$4304340430043b0435043d04380435042000170410041f0420041504290415041d041e04$$ENDHEX$$! ~r$$HEX33$$1c043e0436043d043e04200042043e043b044c043a043e04200040043004410444043e0440043c04380440043e043204300442044c0420003e044204470451044204$$ENDHEX$$!')
//	return 0
//end if

dw_card.inv_parmlinkage.of_setselectwindow("w_load_from_file", "w")
dw_card.inv_parmlinkage.of_setparmvalue("file_load_type", "DELETE_FROM_REPORT")
dw_card.inv_parmlinkage.of_openselectwindow()

ls_rep_com_type = dw_card.GetItemString(1, "rep_com_type") 								// SYBASE-19203  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 07.05.2026  $$HEX37$$14043e044004300431043e0442043a043004200018043d0442043504400444043504390441043004200010043a044204300420004004300437043d043e0433043b043004410438043904$$ENDHEX$$, $$HEX23$$4004300441043f0440043e0441044204400430043d0435043d043804350420003d04300420004204300431043b04$$ENDHEX$$. ais_quasi_comm
ld_rep_id  =   dw_card.GetItemDecimal(1, "rep_id")

if ls_rep_com_type = 'R' then					//  SYBASE-19203  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.  29.04.2026
	sqlca.of_setautocommit( )
	sqlca.usp_ar_get_total_sum(ld_rep_id, ld_sum)
	sqlca.of_restoreautocommit( )
	dw_card.SetItem(1, "rep_sum", nvl(ld_sum, 0))
end if


dw_card.post event pfc_retrieve()
dw_list.post event pfc_retrieve()


return 0

/*
// $$HEX31$$1f0440043e043204350440043a0430042000410442043004420443044104300420004d043a0441043f043e044004420430042000320420001e0421042104$$ENDHEX$$
if nvl(dw_card.GetItemDecimal(1, "export_status"), 0) <> 0 then 
	IF gnv_app.ib_admin_role  then
		if MessageBox("$$HEX18$$2304340430043b0435043d043804350420003804370420003e0442044704350442043004$$ENDHEX$$", "$$HEX24$$1d043504200037043004320435044004480435043d0420004d043a0441043f043e0440044204200030043a0442043004$$ENDHEX$$-$$HEX12$$3e04420447043504420430042000320420001e0421042104$$ENDHEX$$.~r$$HEX27$$2304340430043b0435043d04380435042000370430043f04380441043504390420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$~r~r$$HEX19$$1f0440043e0434043e043b043604380442044c0420004304340430043b0435043d0438043504$$ENDHEX$$?", Question!, YesNo!) <> 1 then
			return 0
		end if
	else
		MessageBox("$$HEX18$$2304340430043b0435043d043804350420003804370420003e0442044704350442043004$$ENDHEX$$", "$$HEX24$$1d043504200037043004320435044004480435043d0420004d043a0441043f043e0440044204200030043a0442043004$$ENDHEX$$-$$HEX12$$3e04420447043504420430042000320420001e0421042104$$ENDHEX$$.~r$$HEX27$$2304340430043b0435043d04380435042000370430043f04380441043504390420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$")
		return 0
	end if
end if

//--------------------------------------------------------------------------------------------------------------------------------------
//  SYBASE-1552 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 07/02/2013
// $$HEX24$$1f04400430043204300420003d04300420004304340430043b0435043d04380435042000410442043e0440043d043e04$$ENDHEX$$-$$HEX15$$370430043f043804410435043904200038043704200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$
//--------------------------------------------------------------------------------------------------------------------------------------
lb_user_can_delete_storno = FALSE
IF gnv_app.ib_admin_role  THEN
	lb_user_can_delete_storno = TRUE
ELSE
	IF 1 =  lnv_sec.check_access( 'AIS_STORNO_FLAG', ls_error)  THEN lb_user_can_delete_storno = TRUE
END IF
//--------------------------------------------------------------------------------------------------------------------------------------

ll_row = dw_list.GetSelectedRow(0)
if ll_row <= 0 then ll_row = dw_list.GetRow()

if ll_row <= 0 then return 0

if MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX58$$12044b0420003404350439044104420432043804420435043b044c043d043e04200045043e04420438044204350420004304340430043b04380442044c0420003804370420003e0442044704350442043004200032044b043104400430043d043d044b04350420004104420440043e043a043804$$ENDHEX$$?", Question!, YesNo!) <> 1 then return 0

ls_rep_com_type = dw_card.GetItemString(1, "rep_com_type")
ld_rep_id = dw_card.GetItemDecimal(1, "rep_id")

//--------------------------------------------------------------------------------------------------------------------------------------
//  SYBASE-1552 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 07/02/2013
//  $$HEX62$$170430043f0440043504420420003d0430042000380441043a043b044e04470435043d043804350420003804370420003e0442044704350442043e0432042000410442043e0440043d043804400443044e044904380445042000370430043f04380441043504390420004104200044043b04300433043e043c042000$$ENDHEX$$"$$HEX20$$1004320442043e0432043a043b044e04470435043d043804350420003204200030043a0442044b04$$ENDHEX$$" 
//  $$HEX4$$380420001a041204$$ENDHEX$$, $$HEX57$$32043a043b044e04470435043d043d044b0445042000320420003604430440043d0430043b044b042000380437043c0435043d0435043d04380439042000320420003a04300447043504410442043204350420003804410445043e0434043d044b0445042000340430043d043d044b044504$$ENDHEX$$
//--------------------------------------------------------------------------------------------------------------------------------------
ls_error = ''
ll_count = 0
DO WHILE (ll_row > 0 and ls_rep_com_type <> 'M') 
	
	ld_com_id = dw_list.GetItemDecimal(ll_row, "com_id")
	select IsNull(flag_correct, ''),  IsNull(upderwriter_accept, 0)  into :ls_flag_correct, :ll_auto_include_to_act from dbo.ais_commission where com_id = :ld_com_id using sqlca;
	
	if ls_flag_correct = 'R' then
		ll_count = ll_count + 1
		IF ll_count <= 25 THEN
			ls_error = ls_error + '~r' + '$$HEX32$$1a04120420003d04300445043e0434043804420441044f042000320420003604430440043d0430043b0435042000380437043c0435043d0435043d0438043904$$ENDHEX$$, com_id=  ' + string(ld_com_id)
		ELSEIF ll_count = 26 then 
			ls_error = ls_error + '~r...'
		END IF
	elseif ls_flag_correct = 'S' and NVL( ll_auto_include_to_act, 0)   =1  then
		ll_count = ll_count + 1
		IF ll_count <= 25 THEN
		 	ls_error = ls_error + '~r' + '$$HEX15$$12044b0441044204300432043b0435043d04200044043b04300433042000$$ENDHEX$$"$$HEX19$$1004320442043e0432043a043b044e04470435043d043804350420003204200030043a044204$$ENDHEX$$-$$HEX5$$3e044204470435044204$$ENDHEX$$" $$HEX19$$34043b044f042000410442043e0440043d043804400443044e0449043504390420001a041204$$ENDHEX$$, com_id=  ' + string(ld_com_id)
		ELSEIF ll_count = 26 then 
			ls_error = ls_error + '~r...'
		END IF
	elseif ls_flag_correct = 'S' and lb_user_can_delete_storno   = FALSE then
		ll_count = ll_count + 1
		IF ll_count <= 25 THEN
		 	ls_error = ls_error + '~r' + '$$HEX36$$1d043504420420003f0440043004320420003d04300420004304340430043b0435043d04380435042000410442043e0440043d043804400443044e0449043504390420001a041204$$ENDHEX$$, com_id=  ' + string(ld_com_id)
		ELSEIF ll_count = 26 then 
			ls_error = ls_error + '~r...'
		END IF
	end if

	ll_row = dw_list.GetSelectedRow(ll_row)
LOOP

IF ls_error <> '' THEN
	if MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX40$$21043b043504340443044e044904380435042000370430043f0438044104380420003d04350420003c043e04330443044204200031044b0442044c0420004304340430043b0435043d044b0420002000$$ENDHEX$$("  + string(ll_count) + " $$HEX3$$410442044004$$ENDHEX$$.)"+ ls_error + "~r~r$$HEX19$$1f0440043e0434043e043b043604380442044c0420004304340430043b0435043d0438043504$$ENDHEX$$?", Question!, YesNo!) <> 1 then return 0
END IF
//--------------    SYBASE-1552  end


ld_total = 0
ll_count = 0
ll_row = dw_list.GetSelectedRow(0)
if ll_row <= 0 then ll_row = dw_list.GetRow()

DO WHILE (ll_row > 0)
	
	ll_auto_include_to_act = 0
	
	if ls_rep_com_type = 'M' then
		ld_com_id = dw_list.GetItemDecimal(ll_row, "man_com_id")
		select IsNull(flag_correct, '') into :ls_flag_correct from dbo.ais_manager_commission where man_com_id = :ld_com_id using sqlca;
	else
		ld_com_id = dw_list.GetItemDecimal(ll_row, "com_id")
		//--------------------------------------------------------------------------------------------------------------------------------------
		//  SYBASE-1552 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 07/02/2013  $$HEX62$$170430043f0440043504420420003d0430042000380441043a043b044e04470435043d043804350420003804370420003e0442044704350442043e0432042000410442043e0440043d043804400443044e044904380445042000370430043f04380441043504390420004104200044043b04300433043e043c042000$$ENDHEX$$"$$HEX20$$1004320442043e0432043a043b044e04470435043d043804350420003204200030043a0442044b04$$ENDHEX$$" 		
		//--------------------------------------------------------------------------------------------------------------------------------------
		// select IsNull(flag_correct, '') into :ls_flag_correct from ais_commission where com_id = :ld_com_id using sqlca;
		select IsNull(flag_correct, ''),  IsNull(upderwriter_accept, 0)  into :ls_flag_correct, :ll_auto_include_to_act from dbo.ais_commission where com_id = :ld_com_id using sqlca;
		
		//--------------------------------------------------------------------------------------------------------------------------------------
	end if
	
	if ls_flag_correct = 'R' or  ( ls_flag_correct = 'S' and NVL( ll_auto_include_to_act, 0) =1  ) or ( ls_flag_correct = 'S' and lb_user_can_delete_storno   = FALSE)  then 
		ll_row = dw_list.GetSelectedRow(ll_row)
		CONTINUE
	end if
	
	
	if ls_rep_com_type='+' then
		ld_total = ld_total+ nvl(dw_list.GetItemDecimal(ll_row, "upd_com_sum"), 0)
	else
		ld_total = ld_total+ nvl(dw_list.GetItemDecimal(ll_row, "com_sum"), 0)
	end if	
	ls_value = dw_list.Describe("")
	
	if ls_rep_com_type = 'M' then
		update ais_manager_commission 
			 set rep_id = NULL
		where man_com_id = :ld_com_id
		USING sqlca;
		if sqlca.sqlcode <> 0 then
			ls_error = sqlca.sqlerrtext
			sqlca.of_rollback()
			MessageBox("$$HEX18$$2304340430043b0435043d043804350420003804370420003e0442044704350442043004$$ENDHEX$$", "$$HEX6$$1e042804180411041a041004$$ENDHEX$$: " + ls_value + "~r" + ls_error)
			return 0
		end if
	else
		update ais_commission 
			 set rep_id = NULL
		where com_id = :ld_com_id
		USING sqlca;
		if sqlca.sqlcode <> 0 then
			ls_error = sqlca.sqlerrtext
			sqlca.of_rollback()
			MessageBox("$$HEX18$$2304340430043b0435043d043804350420003804370420003e0442044704350442043004$$ENDHEX$$", "$$HEX6$$1e042804180411041a041004$$ENDHEX$$: " + ls_value + "~r" + ls_error)
			return 0
		end if
	end if
	ll_count = ll_count + 1
	ll_row = dw_list.GetSelectedRow(ll_row)
LOOP 

dw_card.SetItem(1, "rep_sum", nvl(dw_card.GetItemDecimal(1, 'rep_sum'), 0) - ld_total)

if dw_card.event pfc_update(true, true) <> 1 then
	ls_error = sqlca.sqlerrtext
	sqlca.of_rollback()
	MessageBox("$$HEX18$$2304340430043b0435043d043804350420003804370420003e0442044704350442043004$$ENDHEX$$", "$$HEX6$$1e042804180411041a041004$$ENDHEX$$:~r" + ls_error)
	dw_card.post event pfc_retrieve()
else
	sqlca.of_commit()
	dw_list.post event pfc_retrieve()
end if
*/

end event

type p_6 from picture within w_middleman_report_card
integer x = 3895
integer y = 2296
integer width = 73
integer height = 64
boolean bringtotop = true
boolean enabled = false
boolean originalsize = true
string picturename = "Exit!"
boolean focusrectangle = false
end type

type p_5 from picture within w_middleman_report_card
integer x = 3474
integer y = 2296
integer width = 73
integer height = 64
boolean bringtotop = true
boolean enabled = false
boolean originalsize = true
string picturename = "Save!"
boolean focusrectangle = false
end type

type p_4 from picture within w_middleman_report_card
integer x = 3090
integer y = 2296
integer width = 73
integer height = 64
boolean bringtotop = true
boolean enabled = false
boolean originalsize = true
string picturename = "Search!"
boolean focusrectangle = false
end type

type p_3 from picture within w_middleman_report_card
integer x = 453
integer y = 2296
integer width = 73
integer height = 64
boolean bringtotop = true
boolean enabled = false
boolean originalsize = true
string picturename = "Custom080!"
boolean focusrectangle = false
end type

type p_2 from picture within w_middleman_report_card
boolean visible = false
integer x = 2112
integer y = 2296
integer width = 73
integer height = 64
boolean bringtotop = true
boolean enabled = false
boolean originalsize = true
string picturename = "Custom002!"
boolean focusrectangle = false
end type

type p_1 from picture within w_middleman_report_card
integer x = 50
integer y = 2296
integer width = 73
integer height = 64
boolean bringtotop = true
boolean enabled = false
boolean originalsize = true
string picturename = "Custom043!"
boolean focusrectangle = false
end type

type cbx_test from checkbox within w_middleman_report_card
boolean visible = false
integer x = 2715
integer y = 736
integer width = 635
integer height = 64
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = "$$HEX21$$22043504410442043e04320430044f04200044043e0440043c04300420003e0442044704350442043004$$ENDHEX$$"
boolean checked = true
end type

type cb_summ from u_cb within w_middleman_report_card
boolean visible = false
integer x = 1586
integer y = 2272
integer width = 475
integer height = 112
integer taborder = 90
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "$$HEX15$$180441043f04400430043204380442044c042000410443043c043c044304$$ENDHEX$$"
end type

event clicked;call super::clicked;decimal{0}	 	ldec_rep_id 
decimal{2} 		ldec_rep_sum
decimal 			ld_sum								// SYBASE-19203  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 07.05.2026  $$HEX37$$14043e044004300431043e0442043a043004200018043d0442043504400444043504390441043004200010043a044204300420004004300437043d043e0433043b043004410438043904$$ENDHEX$$, $$HEX23$$4004300441043f0440043e0441044204400430043d0435043d043804350420003d04300420004204300431043b04$$ENDHEX$$. ais_quasi_comm
String			ls_rep_com_type, ls_rep_state_db

//try
//ldec_rep_sum = dec(nvl(dw_list.object.compute_3[1],0))
//catch (runtimeerror er)  
//	MessageBox('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX27$$1d04350432043e0437043c043e0436043d043e0420004104470438044204300442044c04200037043d043004470435043d0438043504$$ENDHEX$$')
//	return
//end try

//SYBASE-7453 $$HEX3$$100418042104$$ENDHEX$$. $$HEX3$$2d0426041f04$$ENDHEX$$. $$HEX23$$14043e043f043e043b043d0435043d043804350420003f043e04200040043504350441044204400430043c042000$$ENDHEX$$+ $$HEX8$$1f0440043e043204350440043a043804$$ENDHEX$$. 2021-09-24 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 
//$$HEX44$$210443043c043c0443042000320420004d043b0435043a04420440043e043d043d043e043c04200030043a044204350420003d04300434043e0420003a043e044004400435043a044204380440043e043204300442044c04$$ENDHEX$$, $$HEX64$$350441043b04380420003f043e0441043b043504200041043e043704340430043d0438044f0420003e044204470451044204300420003f0440043e04380437043e0448043b0438042000380437043c0435043d0435043d0438044f0420004104200041043f04380441043a04350420003a043e043c0438044104410438043904$$ENDHEX$$
//$$HEX9$$1c043e0433043b0438042000470442043e04$$ENDHEX$$-$$HEX33$$42043e0420004304340430043b04380442044c0420003804370420003e0442044704510442043004200038043b043804200034043e04310430043204380442044c04$$ENDHEX$$, $$HEX36$$3204200042043e043c0420004704380441043b0435042000380420004704350440043504370420003604430440043d0430043b042000380437043c0435043d0435043d0438043904$$ENDHEX$$
//$$HEX32$$1a043e04340420003f0440043e043204350440043a04380420001204380434043004200010043a04420430042000370430043a0440044b043204300435043c04$$ENDHEX$$.

//// $$HEX18$$1f0440043e043204350440043a04300420001204380434043004200010043a0442043004$$ENDHEX$$. $$HEX44$$120420002d043b0435043a04420440043e043d043d044b044504200030043a0442043004450420003d0438044704350433043e042000380441043f044004300432043b044f0442044c0420003d0435043b044c0437044f04$$ENDHEX$$!
//// SYBASE-6077 2020-05-07 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.
//if nvl(dw_card.GetItemNumber(1, "sign_elec"), 0) = 1 then
//	MessageBox("$$HEX38$$1a043e044004400435043a044204380440043e0432043a0430042000410443043c043c044b042000320420003704300433043e043b043e0432043a04350420003e0442044704350442043004$$ENDHEX$$", '$$HEX14$$14043b044f0420001204380434043004200010043a04420430042000$$ENDHEX$$"$$HEX11$$2d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$" $$HEX19$$380437043c0435043d0435043d0438044f042000170410041f0420041504290415041d042b04$$ENDHEX$$! ~r$$HEX33$$1c043e0436043d043e04200042043e043b044c043a043e04200040043004410444043e0440043c04380440043e043204300442044c0420003e044204470451044204$$ENDHEX$$!')
//	return 0
//end if

// SYBASE-18397  $$HEX43$$3f0440043e043204350440044f0442044c042000410442043004420443044104200010043a044204300420003f043e04200038043d0444043e0440043c04300446043804380420003804370420001104140420002000$$ENDHEX$$ABogachenkov 25.06.2026
if dw_card.dataobject <> 'd_ais_report_card_ar' then
	// $$HEX54$$14043b044f0420001004200420003f043e043a04300420003e0441044204300432043b044f0435043c04200034043e044104420443043f043d044b043c042000380437043c0435043d0435043d04380435042000410443043c043c044b0420003e0442044704350442043004$$ENDHEX$$
	
	if parent.uf_check_rep_state ('$$HEX22$$180437043c0435043d0435043d04380435042000410443043c043c044b0420003e0442044704350442043004$$ENDHEX$$', ls_rep_state_db) < 1 then return 0
end if

	ls_rep_com_type = dw_card.GetItemString(1, "rep_com_type")								// SYBASE-19203  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 07.05.2026  $$HEX37$$14043e044004300431043e0442043a043004200018043d0442043504400444043504390441043004200010043a044204300420004004300437043d043e0433043b043004410438043904$$ENDHEX$$, $$HEX23$$4004300441043f0440043e0441044204400430043d0435043d043804350420003d04300420004204300431043b04$$ENDHEX$$. ais_quasi_comm
	ldec_rep_id  =   dw_card.GetItemDecimal(1, "rep_id")

	if ls_rep_com_type = 'R' then					 
		sqlca.of_setautocommit( )
		sqlca.usp_ar_get_total_sum(ldec_rep_id, ld_sum)
		sqlca.of_restoreautocommit( )
		dw_card.SetItem(1, "rep_sum", nvl(ld_sum, 0))
		dw_card.update( )
	else
		SELECT sum(upd_com_sum) into :ldec_rep_sum
		FROM ais_commission where rep_id = :ldec_rep_id
		USING SQLCA;
		if sqlca.sqlcode  = 0 then
			dw_card.object.rep_sum[1] = nvl(ldec_rep_sum, 0)
			dw_card.update( )
		End if
	end if
	if sqlca.sqlcode < 0 then
		MessageBox('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX30$$1e044804380431043a04300420003e0431043d043e0432043b0435043d0438044f042000410443043c043c044b0420003e0442044704350442043004$$ENDHEX$$')
		sqlca.of_rollback()
		dw_card.reselectrow( 1)
		Return
	end if
	sqlca.of_commit()
	dw_card.post event pfc_retrieve()
	dw_list.	post event pfc_retrieve()
	dw_card.reselectrow( 1)





end event

type cbx_report_new from checkbox within w_middleman_report_card
boolean visible = false
integer x = 3369
integer y = 740
integer width = 567
integer height = 64
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = "$$HEX18$$1d043e04320430044f04200044043e0440043c04300420003e0442044704350442043004$$ENDHEX$$"
end type

type cbx_group from checkbox within w_middleman_report_card
integer x = 3333
integer y = 168
integer width = 937
integer height = 64
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = "$$HEX32$$1f0435044704300442044c042000410420003304400443043f043f04380440043e0432043a043e04390420003f043e0420003f043e043b043804410430043c04$$ENDHEX$$"
boolean checked = true
end type

type cb_find from u_cb within w_middleman_report_card
integer x = 3040
integer y = 2272
integer width = 402
integer height = 112
integer taborder = 30
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "     $$HEX5$$1d043004390442043804$$ENDHEX$$"
end type

type cb_delete from u_cb within w_middleman_report_card
integer x = 434
integer y = 2272
integer width = 567
integer height = 112
integer taborder = 140
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "     $$HEX17$$2304340430043b04380442044c0420003804370420003e0442044704350442043004$$ENDHEX$$"
end type

event clicked;call super::clicked;long	ll_row, ll_count, ll_auto_include_to_act, ll_rc
decimal	ld_com_id, ld_period_id, ld_rep_id, ld_det_id, ldec_rep_sum, ldec_pp_sum=0
decimal{2}	ld_total, ld_delta, ld_sum_plan
decimal ld_sum								// SYBASE-19203  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 07.05.2026  $$HEX37$$14043e044004300431043e0442043a043004200018043d0442043504400444043504390441043004200010043a044204300420004004300437043d043e0433043b043004410438043904$$ENDHEX$$, $$HEX23$$4004300441043f0440043e0441044204400430043d0435043d043804350420003d04300420004204300431043b04$$ENDHEX$$. ais_quasi_comm
string ls_error='', ls_value, ls_state, ls_rep_com_type, ls_flag_correct, ls_err='', ls_num_agreement, ls_rep_state_db

n_cst_renins_security lnv_sec  
boolean lb_user_can_delete_storno

// $$HEX13$$1f0440043e043204350440043a04300420003f04400430043204$$ENDHEX$$
if left(nvl(dw_card.GetItemString(1, "rep_type"), ""),1) = "A" then
 	if  gnv_app.ib_admin_role or gnv_app.ib_form_report  then
		
	else
		if nvl(dw_card.GetItemString(1, "rep_com_type"), "") <> "+" then
			MessageBox('$$HEX3$$100418042104$$ENDHEX$$2','$$HEX46$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d043004200040043504340430043a044204380440043e04320430043d0438043504200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$')
			return
		end if
	end if	
end if

// $$HEX21$$1f0440043e043204350440043a04300420004104420430044204430441043004200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$
// SYBASE-18397  $$HEX43$$3f0440043e043204350440044f0442044c042000410442043004420443044104200010043a044204300420003f043e04200038043d0444043e0440043c04300446043804380420003804370420001104140420002000$$ENDHEX$$ABogachenkov 25.06.2026
//if nvl(dw_card.GetItemString(1, "rep_state"), "N") <> "N" then
//	MessageBox("$$HEX18$$2304340430043b0435043d043804350420003804370420003e0442044704350442043004$$ENDHEX$$", '$$HEX35$$2304340430043b0435043d0438043504200040043004370440043504480435043d043e04200042043e043b044c043a043e04200034043b044f04200030043a0442043e043204$$ENDHEX$$-$$HEX20$$3e0442044704350442043e043204200041043e0420004104420430044204430441043e043c042000$$ENDHEX$$"$$HEX5$$1d041e0412042b041904$$ENDHEX$$"')
//	return 0
//end if
if parent.uf_check_rep_state ('$$HEX18$$2304340430043b0435043d043804350420003804370420003e0442044704350442043004$$ENDHEX$$', ls_rep_state_db) < 1 then return 0

// $$HEX31$$1f0440043e043204350440043a0430042000410442043004420443044104300420004d043a0441043f043e044004420430042000320420001e0421042104$$ENDHEX$$
if nvl(dw_card.GetItemDecimal(1, "export_status"), 0) <> 0 then 
	IF gnv_app.ib_admin_role  then
		if MessageBox("$$HEX18$$2304340430043b0435043d043804350420003804370420003e0442044704350442043004$$ENDHEX$$", "$$HEX24$$1d043504200037043004320435044004480435043d0420004d043a0441043f043e0440044204200030043a0442043004$$ENDHEX$$-$$HEX12$$3e04420447043504420430042000320420001e0421042104$$ENDHEX$$.~r$$HEX27$$2304340430043b0435043d04380435042000370430043f04380441043504390420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$~r~r$$HEX19$$1f0440043e0434043e043b043604380442044c0420004304340430043b0435043d0438043504$$ENDHEX$$?", Question!, YesNo!) <> 1 then
			return 0
		end if
	else
		MessageBox("$$HEX18$$2304340430043b0435043d043804350420003804370420003e0442044704350442043004$$ENDHEX$$", "$$HEX24$$1d043504200037043004320435044004480435043d0420004d043a0441043f043e0440044204200030043a0442043004$$ENDHEX$$-$$HEX12$$3e04420447043504420430042000320420001e0421042104$$ENDHEX$$.~r$$HEX27$$2304340430043b0435043d04380435042000370430043f04380441043504390420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$")
		return 0
	end if
end if

if dw_card.object.cash_flow_code[1] = '378' then 
	// SYBASE-18834 $$HEX2$$1c041004$$ENDHEX$$: $$HEX24$$34043e04310430043204380442044c0420003a043d043e043f043a04430420002304340430043b04380442044c042000$$ENDHEX$$ABogachenkov 17.03.2026
	ll_row = dw_list.GetSelectedRow (0)
	if ll_row <= 0 then 
		MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX40$$1d043504200032044b043104400430043d044b0420004104420440043e043a043804200034043b044f0420004304340430043b0435043d0438044f0420003804370420003e0442044704350442043004$$ENDHEX$$.", Exclamation!)
		return 0
	end if
	ld_rep_id = dw_card.object.rep_id[1]
	
	// $$HEX16$$21043d043004470430043b04300420003f0440043e0432043504400438043c04$$ENDHEX$$, $$HEX44$$470442043e0420003e043f043b043004470435043d043d0430044f0420003f04400435043c0438044f0420003d04350420004104420430043b04300420003c0435043d044c044804350420003f043b0430043d0430042000$$ENDHEX$$25.03.2026
	ld_delta=0
	DO WHILE (ll_row > 0) 
		ld_delta += dw_list.object.paid_sum[ll_row]
		ll_row = dw_list.GetSelectedRow (ll_row)
	LOOP 
	ld_total = dw_list.object.compute_3[dw_list.RowCount()]
	
	select sum_plan into :ld_sum_plan from dbo.ais_motivact_add_agreement where rep_id = :ld_rep_id ;
	if sqlca.sqlcode <> 0 then
		ls_error = sqlca.sqlerrtext
		MessageBox ("$$HEX18$$2304340430043b0435043d043804350420003804370420003e0442044704350442043004$$ENDHEX$$", "$$HEX35$$1e044804380431043a04300420001104140420003f044004380420003f043e043b044304470435043d04380438042000410443043c043c044b0420003f043b0430043d043004$$ENDHEX$$: ~n" + ls_error)
		return 0
	end if
	
	if ld_total - ld_delta < ld_sum_plan then
		ls_value = '$$HEX64$$1f043e0441043b04350420004304340430043b0435043d0438044f04200032044b043104400430043d043d044b04450420003f043e043b04380441043e0432042000410443043c043c04300420003e043f043b043004470435043d043d043e04390420003f04400435043c043804380420003f043e04200030043a0442044304$$ENDHEX$$: '+ string (ld_total - ld_delta, "0.00") + &
		' $$HEX28$$4104420430043d043504420420003c0435043d044c044804350420003f043e0440043e043304300420004304470430044104420438044f04$$ENDHEX$$: '+ string (ld_sum_plan, "0.00") + &
		'.~n$$HEX58$$12044b0420003404350439044104420432043804420435043b044c043d043e04200045043e04420438044204350420004304340430043b04380442044c0420003804370420003e0442044704350442043004200032044b043104400430043d043d044b04350420004104420440043e043a043804$$ENDHEX$$?'
	else
		ls_value = "$$HEX58$$12044b0420003404350439044104420432043804420435043b044c043d043e04200045043e04420438044204350420004304340430043b04380442044c0420003804370420003e0442044704350442043004200032044b043104400430043d043d044b04350420004104420440043e043a043804$$ENDHEX$$?"
	end if
	if MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", ls_value, Question!, YesNo!, 2) <> 1 then return 0
	
	ll_count = 0 ;  ls_value =''
	
	sqlca.of_setautocommit ()
	
	ll_row = dw_list.GetSelectedRow (0)
	DO WHILE (ll_row > 0) 
		ld_det_id = dw_list.object.id[ll_row]
		ls_num_agreement = dw_list.object.num_agreement[ll_row]
	
		ls_error = '';  ls_err = space (500)
		
		ll_rc = sqlca.usp_del_motivact_detail (ld_rep_id, ld_det_id, ls_err) 
		//  $$HEX10$$12043e0437043204400430044904300435044204$$ENDHEX$$:
		//  0 - $$HEX21$$1e043a04200038043b04380420003a043e04340420003e044804380431043a0438042000110414042000$$ENDHEX$$@@error
		//  ls_err - $$HEX19$$41043e043e043104490435043d043804350420003e04310420003e044804380431043a043504$$ENDHEX$$, 'ok' - $$HEX14$$3d043504200031044b043b043e0420003e044804380431043e043a04$$ENDHEX$$
		
		if SQLCA.sqlcode = 0 then
			if ls_err = 'ok' then
				// $$HEX18$$3f043e043b043804410420004304340430043b0435043d0420003804370420001c041004$$ENDHEX$$
				ll_count ++
			else
				ls_error = trim (ls_err)
				exit
			end if
		else
			ls_error = '$$HEX9$$1e044804380431043a043004200011041404$$ENDHEX$$: '+ SQLCA.sqlerrtext 
			exit
		end if
		
		ll_row = dw_list.GetSelectedRow (ll_row)
	LOOP 
	sqlca.of_restoreautocommit ()
	
	if ll_count > 0 then
		dw_card.event pfc_retrieve ()
		dw_list.event pfc_retrieve ()
		
		// $$HEX63$$3e0431043d043e04320438043c042000410443043c043c04430420003e0442044704350442043004200038042000410443043c043c04430420003e043f043b043004470435043d043d043e04390420003f04400435043c043804380420003204200041043f04380441043a04350420003e0442044704350442043e043204$$ENDHEX$$
		ldec_rep_sum = dw_card.object.rep_sum[1]
		ll_row = dw_list.rowCount ()
		if ll_row > 0 then 
			ldec_pp_sum = dw_list.object.compute_3[ll_row]		// $$HEX23$$410443043c043c04300420003e043f043b043004470435043d043d043e04390420003f04400435043c0438043804$$ENDHEX$$
			
			parent.uf_set_sum_plan_backcolor (idec_sum_plan, ldec_pp_sum)		// SYBASE-19185 
		end if
		
		parent.uf_refresh_parentwindow (-1, -1, ldec_rep_sum, ldec_pp_sum)

		ls_value = '$$HEX13$$2304340430043b0435043d043e0420004104420440043e043a04$$ENDHEX$$: '+ string (ll_count) +'~n'
	end if
	if ls_error <> '' then 
		MessageBox ("$$HEX18$$2304340430043b0435043d043804350420003804370420003e0442044704350442043004$$ENDHEX$$", ls_value + "$$HEX27$$1e044804380431043a04300420003f044004380420004304340430043b0435043d043804380420003f043e043b043804410430042000$$ENDHEX$$"+ ls_num_agreement +':~n'+ ls_error, StopSign!)
	elseif ll_count > 0 then
		MessageBox ("$$HEX18$$2304340430043b0435043d043804350420003804370420003e0442044704350442043004$$ENDHEX$$", ls_value)
	end if
	
	return 0
end if

//SYBASE-7453 $$HEX3$$100418042104$$ENDHEX$$. $$HEX3$$2d0426041f04$$ENDHEX$$. $$HEX23$$14043e043f043e043b043d0435043d043804350420003f043e04200040043504350441044204400430043c042000$$ENDHEX$$+ $$HEX8$$1f0440043e043204350440043a043804$$ENDHEX$$. 2021-09-24 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 
//$$HEX44$$210443043c043c0443042000320420004d043b0435043a04420440043e043d043d043e043c04200030043a044204350420003d04300434043e0420003a043e044004400435043a044204380440043e043204300442044c04$$ENDHEX$$, $$HEX64$$350441043b04380420003f043e0441043b043504200041043e043704340430043d0438044f0420003e044204470451044204300420003f0440043e04380437043e0448043b0438042000380437043c0435043d0435043d0438044f0420004104200041043f04380441043a04350420003a043e043c0438044104410438043904$$ENDHEX$$
//$$HEX9$$1c043e0433043b0438042000470442043e04$$ENDHEX$$-$$HEX33$$42043e0420004304340430043b04380442044c0420003804370420003e0442044704510442043004200038043b043804200034043e04310430043204380442044c04$$ENDHEX$$, $$HEX36$$3204200042043e043c0420004704380441043b0435042000380420004704350440043504370420003604430440043d0430043b042000380437043c0435043d0435043d0438043904$$ENDHEX$$
//$$HEX32$$1a043e04340420003f0440043e043204350440043a04380420001204380434043004200010043a04420430042000370430043a0440044b043204300435043c04$$ENDHEX$$.

//// $$HEX18$$1f0440043e043204350440043a04300420001204380434043004200010043a0442043004$$ENDHEX$$. $$HEX42$$1804370420002d043b0435043a04420440043e043d043d044b044504200030043a0442043e04320420003d0438044704350433043e0420004304340430043b044f0442044c0420003d0435043b044c0437044f04$$ENDHEX$$!
//// SYBASE-6077 2020-05-07 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.
//if nvl(dw_card.GetItemNumber(1, "sign_elec"), 0) = 1 then
//	MessageBox("$$HEX18$$2304340430043b0435043d043804350420003804370420003e0442044704350442043004$$ENDHEX$$", '$$HEX14$$14043b044f0420001204380434043004200010043a04420430042000$$ENDHEX$$"$$HEX11$$2d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$" $$HEX18$$4304340430043b0435043d04380435042000170410041f0420041504290415041d041e04$$ENDHEX$$! ~r$$HEX33$$1c043e0436043d043e04200042043e043b044c043a043e04200040043004410444043e0440043c04380440043e043204300442044c0420003e044204470451044204$$ENDHEX$$!')
//	return 0
//end if

//--------------------------------------------------------------------------------------------------------------------------------------
//  SYBASE-1552 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 07/02/2013
// $$HEX24$$1f04400430043204300420003d04300420004304340430043b0435043d04380435042000410442043e0440043d043e04$$ENDHEX$$-$$HEX15$$370430043f043804410435043904200038043704200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$
//--------------------------------------------------------------------------------------------------------------------------------------
lb_user_can_delete_storno = FALSE
IF gnv_app.ib_admin_role  THEN
	lb_user_can_delete_storno = TRUE
ELSE
	IF 1 =  lnv_sec.check_access( 'AIS_STORNO_FLAG', ls_error)  THEN lb_user_can_delete_storno = TRUE
END IF
//--------------------------------------------------------------------------------------------------------------------------------------

ll_row = dw_list.GetSelectedRow(0)
if ll_row <= 0 then ll_row = dw_list.GetRow()

if ll_row <= 0 then return 0

if MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX58$$12044b0420003404350439044104420432043804420435043b044c043d043e04200045043e04420438044204350420004304340430043b04380442044c0420003804370420003e0442044704350442043004200032044b043104400430043d043d044b04350420004104420440043e043a043804$$ENDHEX$$?", Question!, YesNo!) <> 1 then return 0

ls_rep_com_type = dw_card.GetItemString(1, "rep_com_type")
ld_rep_id = dw_card.GetItemDecimal(1, "rep_id")

//--------------------------------------------------------------------------------------------------------------------------------------
//  SYBASE-1552 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 07/02/2013
//  $$HEX62$$170430043f0440043504420420003d0430042000380441043a043b044e04470435043d043804350420003804370420003e0442044704350442043e0432042000410442043e0440043d043804400443044e044904380445042000370430043f04380441043504390420004104200044043b04300433043e043c042000$$ENDHEX$$"$$HEX20$$1004320442043e0432043a043b044e04470435043d043804350420003204200030043a0442044b04$$ENDHEX$$" 
//  $$HEX4$$380420001a041204$$ENDHEX$$, $$HEX57$$32043a043b044e04470435043d043d044b0445042000320420003604430440043d0430043b044b042000380437043c0435043d0435043d04380439042000320420003a04300447043504410442043204350420003804410445043e0434043d044b0445042000340430043d043d044b044504$$ENDHEX$$
//--------------------------------------------------------------------------------------------------------------------------------------
ls_error = ''
ll_count = 0
DO WHILE (ll_row > 0 and ls_rep_com_type <> 'M') 
	
	ld_com_id = dw_list.GetItemDecimal(ll_row, "com_id")
	select IsNull(flag_correct, ''),  IsNull(upderwriter_accept, 0)  into :ls_flag_correct, :ll_auto_include_to_act from dbo.ais_commission where com_id = :ld_com_id using sqlca;
	
	if ls_flag_correct = 'R' then
		ll_count = ll_count + 1
		IF ll_count <= 25 THEN
			ls_error = ls_error + '~r' + '$$HEX32$$1a04120420003d04300445043e0434043804420441044f042000320420003604430440043d0430043b0435042000380437043c0435043d0435043d0438043904$$ENDHEX$$, com_id=  ' + string(ld_com_id)
		ELSEIF ll_count = 26 then 
			ls_error = ls_error + '~r...'
		END IF
	elseif ls_flag_correct = 'S' and NVL( ll_auto_include_to_act, 0)  >=1  then
		ll_count = ll_count + 1
		IF ll_count <= 25 THEN
		 	ls_error = ls_error + '~r' + '$$HEX15$$12044b0441044204300432043b0435043d04200044043b04300433042000$$ENDHEX$$"$$HEX19$$1004320442043e0432043a043b044e04470435043d043804350420003204200030043a044204$$ENDHEX$$-$$HEX5$$3e044204470435044204$$ENDHEX$$" $$HEX19$$34043b044f042000410442043e0440043d043804400443044e0449043504390420001a041204$$ENDHEX$$, com_id=  ' + string(ld_com_id)
		ELSEIF ll_count = 26 then 
			ls_error = ls_error + '~r...'
		END IF
	// SYBASE-3332 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$, 17.06.2016 $$HEX8$$1f044004380437043d0430043a042000$$ENDHEX$$"$$HEX13$$1004320442043e0432043a043b044e04470435043d0438043504$$ENDHEX$$" $$HEX13$$34043b044f042000380437043c0435043d0435043d0438043904$$ENDHEX$$
	elseif ls_flag_correct = 'U' and NVL( ll_auto_include_to_act, 0)   = 2  then
		ll_count = ll_count + 1
		IF ll_count <= 25 THEN
		 	ls_error = ls_error + '~r' + '$$HEX15$$12044b0441044204300432043b0435043d04200044043b04300433042000$$ENDHEX$$"$$HEX19$$1004320442043e0432043a043b044e04470435043d043804350420003204200030043a044204$$ENDHEX$$-$$HEX5$$3e044204470435044204$$ENDHEX$$" $$HEX7$$34043b044f04200020001a041204$$ENDHEX$$-$$HEX9$$380437043c0435043d0435043d0438044f04$$ENDHEX$$, com_id=  ' + string(ld_com_id)
		ELSEIF ll_count = 26 then 
			ls_error = ls_error + '~r...'
		END IF
	elseif ls_flag_correct = 'S' and lb_user_can_delete_storno   = FALSE then
		ll_count = ll_count + 1
		IF ll_count <= 25 THEN
		 	ls_error = ls_error + '~r' + '$$HEX36$$1d043504420420003f0440043004320420003d04300420004304340430043b0435043d04380435042000410442043e0440043d043804400443044e0449043504390420001a041204$$ENDHEX$$, com_id=  ' + string(ld_com_id)
		ELSEIF ll_count = 26 then 
			ls_error = ls_error + '~r...'
		END IF
	end if

	ll_row = dw_list.GetSelectedRow(ll_row)
LOOP

IF ls_error <> '' THEN
	if MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX40$$21043b043504340443044e044904380435042000370430043f0438044104380420003d04350420003c043e04330443044204200031044b0442044c0420004304340430043b0435043d044b0420002000$$ENDHEX$$("  + string(ll_count) + " $$HEX3$$410442044004$$ENDHEX$$.)"+ ls_error + "~r~r$$HEX19$$1f0440043e0434043e043b043604380442044c0420004304340430043b0435043d0438043504$$ENDHEX$$?", Question!, YesNo!) <> 1 then return 0
END IF
//--------------    SYBASE-1552  end


ld_total = 0
ll_count = 0
ll_row = dw_list.GetSelectedRow(0)
if ll_row <= 0 then ll_row = dw_list.GetRow()

DO WHILE (ll_row > 0)
	
	ll_auto_include_to_act = 0
	
	if ls_rep_com_type = 'M' then
		ld_com_id = dw_list.GetItemDecimal(ll_row, "man_com_id")
		select IsNull(flag_correct, '') into :ls_flag_correct from dbo.ais_manager_commission where man_com_id = :ld_com_id using sqlca;
	else
		ld_com_id = dw_list.GetItemDecimal(ll_row, "com_id")
		//--------------------------------------------------------------------------------------------------------------------------------------
		//  SYBASE-1552 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 07/02/2013  $$HEX62$$170430043f0440043504420420003d0430042000380441043a043b044e04470435043d043804350420003804370420003e0442044704350442043e0432042000410442043e0440043d043804400443044e044904380445042000370430043f04380441043504390420004104200044043b04300433043e043c042000$$ENDHEX$$"$$HEX20$$1004320442043e0432043a043b044e04470435043d043804350420003204200030043a0442044b04$$ENDHEX$$" 		
		//--------------------------------------------------------------------------------------------------------------------------------------
		// select IsNull(flag_correct, '') into :ls_flag_correct from ais_commission where com_id = :ld_com_id using sqlca;
		select IsNull(flag_correct, ''),  IsNull(upderwriter_accept, 0)  into :ls_flag_correct, :ll_auto_include_to_act from dbo.ais_commission where com_id = :ld_com_id using sqlca;
		
		//--------------------------------------------------------------------------------------------------------------------------------------
	end if
	
//	if ls_flag_correct = 'R' or  ( ls_flag_correct = 'S' and NVL( ll_auto_include_to_act, 0) =1  ) or ( ls_flag_correct = 'S' and lb_user_can_delete_storno   = FALSE)  then 
	if (ls_flag_correct = 'R'  )or  ( ls_flag_correct = 'S' and NVL( ll_auto_include_to_act, 0) =1  ) or ( ls_flag_correct = 'S' and lb_user_can_delete_storno   = FALSE)  then 		
		ll_row = dw_list.GetSelectedRow(ll_row)
		CONTINUE
	end if
	
	
	if ls_rep_com_type='+' then
		ld_total = ld_total+ nvl(dw_list.GetItemDecimal(ll_row, "upd_com_sum"), 0)
	else
		ld_total = ld_total+ nvl(dw_list.GetItemDecimal(ll_row, "com_sum"), 0)
	end if	
	ls_value = dw_list.Describe("")
	
	if ls_rep_com_type = 'M' then
		update dbo.ais_manager_commission 
			 set rep_id = NULL
		where man_com_id = :ld_com_id
		USING sqlca;
		if sqlca.sqlcode <> 0 then
			ls_error = sqlca.sqlerrtext
			sqlca.of_rollback()
			MessageBox("$$HEX18$$2304340430043b0435043d043804350420003804370420003e0442044704350442043004$$ENDHEX$$", "$$HEX6$$1e042804180411041a041004$$ENDHEX$$: " + ls_value + "~r" + ls_error)
			return 0
		end if
	else
		update dbo.ais_commission 
			 set rep_id = NULL
		where com_id = :ld_com_id
		USING sqlca;
		if sqlca.sqlcode <> 0 then
			ls_error = sqlca.sqlerrtext
			sqlca.of_rollback()
			MessageBox("$$HEX18$$2304340430043b0435043d043804350420003804370420003e0442044704350442043004$$ENDHEX$$", "$$HEX6$$1e042804180411041a041004$$ENDHEX$$: " + ls_value + "~r" + ls_error)
			return 0
		end if
		if ls_rep_com_type = 'R' then
			update dbo.ais_quasi_comm 
				 set rep_id = NULL
			where com_id = :ld_com_id
			USING sqlca;
			if sqlca.sqlcode <> 0 then
				ls_error = sqlca.sqlerrtext
				sqlca.of_rollback()
				MessageBox("$$HEX18$$2304340430043b0435043d043804350420003804370420003e0442044704350442043004$$ENDHEX$$", "$$HEX6$$1e042804180411041a041004$$ENDHEX$$: " + ls_value + "~r" + ls_error)
				return 0
			end if
		End if
	end if
	ll_count = ll_count + 1
	ll_row = dw_list.GetSelectedRow(ll_row)
LOOP 

dw_card.SetItem(1, "rep_sum", nvl(dw_card.GetItemDecimal(1, 'rep_sum'), 0) - ld_total)

if ls_rep_com_type = 'R' then					//  SYBASE-19203  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.  29.04.2026  $$HEX9$$3f043e043f0440043004320438043b042000$$ENDHEX$$//$$HEX4$$460435043b044c04$$ENDHEX$$?
	sqlca.of_setautocommit( )
	sqlca.usp_ar_get_total_sum(ld_rep_id, ld_sum)
	sqlca.of_restoreautocommit( )
	dw_card.SetItem(1, "rep_sum", nvl(ld_sum, 0))
end if

//if ls_rep_com_type = 'R' then
//	decimal ld_sum
//	boolean lb_autocommit
//	lb_autocommit = sqlca.AutoCommit
//	sqlca.AutoCommit = true
//	sqlca.usp_ar_get_total_sum(ld_rep_id, ld_sum)
//	sqlca.AutoCommit = lb_autocommit   
//	dw_card.SetItem(1, "rep_sum", nvl(ld_sum, 0))
//end if

if dw_card.event pfc_update(true, true) <> 1 then
	ls_error = sqlca.sqlerrtext
	sqlca.of_rollback()
	MessageBox("$$HEX18$$2304340430043b0435043d043804350420003804370420003e0442044704350442043004$$ENDHEX$$", "$$HEX6$$1e042804180411041a041004$$ENDHEX$$:~r" + ls_error)
	dw_card.post event pfc_retrieve()
else
	sqlca.of_commit()
	dw_list.post event pfc_retrieve()
end if


end event

type cb_save from u_cb_save within w_middleman_report_card
integer x = 3461
integer y = 2272
integer width = 402
integer height = 112
integer taborder = 130
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "     $$HEX9$$21043e044504400430043d04380442044c04$$ENDHEX$$"
boolean ib_closeparentwindow = false
end type

event constructor;call super::constructor;idw_parent = dw_card
end event

event clicked;//Overraid
int    li_rc, i
string ls_rep_state_db, ls_rep_state_name, ls_rep_state, ls_mes
dwItemStatus l_status, l_status_cdp_key

i = dw_card.accepttext ()
ls_rep_state = nvl (dw_card.object.rep_state[1], "N")
l_status = dw_card.GetItemStatus (dw_card.getRow (), 0, Primary!)
l_status_cdp_key = dw_card.GetItemStatus (dw_card.getRow (), "cdp_key", Primary!)
//i = dw_card.modifiedcount ()

// SYBASE-18397  $$HEX43$$3f0440043e043204350440044f0442044c042000410442043004420443044104200010043a044204300420003f043e04200038043d0444043e0440043c04300446043804380420003804370420001104140420002000$$ENDHEX$$ABogachenkov 25.06.2026  -->>
li_rc = parent.uf_check_rep_state ('no_message', ls_rep_state_db)
if li_rc < 0 then
	// $$HEX6$$3e044804380431043a043004$$ENDHEX$$
	return
	
elseif li_rc = 0 then
	// $$HEX30$$41044204300442044304410420003e044204470435044204300420003e0442043b043804470435043d0420003e04420420001d043e0432044b043904$$ENDHEX$$
	// $$HEX60$$3a043d043e043f043a043004200041043e044504400430043d04380442044c04200034043e044104420443043f043d043004200042043e043b044c043a043e04200034043b044f0420003e0442044704350442043e043204200032042000410442043004420443044104350420001d043e0432044b043904$$ENDHEX$$
	// $$HEX13$$350441043b04380420003c044b04200037043404350441044c04$$ENDHEX$$, $$HEX26$$42043e04200041044204300442044304410420003e04420447043504420430042000380437043c0435043d0438043b0441044f04$$ENDHEX$$, $$HEX22$$3f043e043a043004200031044b043b043e0420003e0442043a0440044b0442043e0420003e043a043d043e04$$ENDHEX$$, $$HEX23$$38043b04380420003d043004360430044204300420003a043d043e043f043a0430042000210412042f0417042c04$$ENDHEX$$
	ls_rep_state_name = mid (ls_rep_state_db, 3)
	ls_rep_state_db = left (ls_rep_state_db, 1)
	
	if l_status = NotModified! then return
	
	ls_mes = '$$HEX14$$21044204300442044304410420003e04420447043504420430042000$$ENDHEX$$'
	if ls_rep_state = 'N' and ls_rep_state <> ls_rep_state_db then 
		ls_mes += '$$HEX13$$380437043c0435043d0438043b0441044f0420003d0430042000$$ENDHEX$$"'+ ls_rep_state_name +'". $$HEX32$$1d0435043b044c0437044f04200032043d043e044104380442044c042000380437043c0435043d0435043d0438044f042000320420003e044204470435044204$$ENDHEX$$.'
		MessageBox ('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', ls_mes, StopSign!)
		return
		
	elseif ls_rep_state <> 'N' then
		// $$HEX18$$4104420430044204430441042000430436043504200031044b043b0420003d0435042000$$ENDHEX$$"$$HEX5$$1d043e0432044b043904$$ENDHEX$$", $$HEX25$$3c043e0436043d043e0420003c0435043d044f0442044c04200042043e043b044c043a043e0420003a043b044e0447042000$$ENDHEX$$CDP
		if l_status_cdp_key = NotModified! then
			ls_mes += '"'+ ls_rep_state_name +'". $$HEX32$$1d0435043b044c0437044f04200032043d043e044104380442044c042000380437043c0435043d0435043d0438044f042000320420003e044204470435044204$$ENDHEX$$.'
			MessageBox ('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', ls_mes, StopSign!)
			return
		end if
	end if
end if
//     <<--

choose case left(nvl(dw_card.GetItemString(1, "rep_type"), ""),1) 
case "A"
	if gnv_app.ib_admin_role or gnv_app.ib_form_report or nvl(dw_card.GetItemString(1, "rep_com_type"), "") = "+" then
		super::event clicked()
	else
		MessageBox('$$HEX3$$100418042104$$ENDHEX$$2','$$HEX48$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d043004200040043504340430043a044204380440043e04320430043d043804350420003e0442044704350442043004$$ENDHEX$$')
		return
	end if
case "B"
	//	if nvl(dw_card.GetItemString(1, "rep_state"), "") = "A" and "" then
	//	super::event clicked()
	//else
	//	
	//		MessageBox('$$HEX3$$100418042104$$ENDHEX$$2','$$HEX48$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d043004200040043504340430043a044204380440043e04320430043d043804350420003e0442044704350442043004$$ENDHEX$$')
	//	return
	//
	//end if
	super::event clicked()
case else
	super::event clicked()
end choose

datawindowchild  ldwc
dw_card.event pfc_populatedddw( "confirm_date",  ldwc)

ib_need_save=false

end event

type cb_email from u_cb within w_middleman_report_card
boolean visible = false
integer x = 2085
integer y = 2272
integer width = 599
integer height = 112
integer taborder = 110
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "     $$HEX18$$1e0442043f04400430043204380442044c0420003f043e0420003f043e04470442043504$$ENDHEX$$"
end type

type cb_file from u_cb within w_middleman_report_card
integer x = 32
integer y = 2272
integer width = 402
integer height = 112
integer taborder = 40
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "    $$HEX6$$120420004404300439043b04$$ENDHEX$$"
end type

event clicked;call super::clicked;/////////////////////////////////////////////////////////////////////////////
// Modified: 	29.04.2021	by: Gronskiy
//     What: 	SYBASE-8102 $$HEX30$$1d043e04320430044f04200044043e0440043c043004200030043a0442043004200034043b044f042000310440043e043a04350440043e0432042000$$ENDHEX$$( $$HEX13$$42044004350431043e04320430043d0438043504200026041104$$ENDHEX$$)
/////////////////////////////////////////////////////////////////////////////
// Modified: 4.08.2021	by: Gronskiy 
// What: 	SYBASE-8374 $$HEX46$$1d0435044104420430043d0434043004400442043d0430044f04200044043e0440043c043004200030043a044204300420003204200010041804210420003f043004400442043d043504400420001304300437043f0440043e043c04$$ENDHEX$$
//				SYBASE-9310 Gourin	07-02-2022
/////////////////////////////////////////////////////////////////////////////
string				ls_rep_type, ls_error, ls_rep_com_type
integer				li_res
n_cst_golden				lnv_golden	
//n_cst_golden_very_last	lnv_golden	
int li_rc
string 				ls_path, ls_file
long 					ll_flag_official, ll_rep_id
long 					ll_check_dover_date
string				ls_system

decimal				ld_entity_id			//ID $$HEX16$$3f043e0441044004350434043d0438043a043004200032042000100418042104$$ENDHEX$$, $$HEX24$$3f043e0420003a043e0442043e0440043e043c04430420004104340435043b0430043d0420003e044204470435044204$$ENDHEX$$.
decimal				ld_mis_ag_id			//MIS_AG_ID $$HEX19$$34043e0433043e0432043e044004300420003f043e0441044004350434043d0438043a043004$$ENDHEX$$, $$HEX24$$3f043e0420003a043e0442043e0440043e043c04430420004104340435043b0430043d0420003e044204470435044204$$ENDHEX$$.
decimal				ld_ag_id			//AG_ID $$HEX19$$34043e0433043e0432043e044004300420003f043e0441044004350434043d0438043a043004$$ENDHEX$$, $$HEX25$$3f043e0420003a043e0442043e0440043e043c04430420004104340435043b0430043d0420003e0442044704350442042000$$ENDHEX$$($$HEX12$$3f043e043b0443044704300435043c042000380437042000$$ENDHEX$$ais_entity_basis a on a.mis_ag_id =  rep.ag_id).
DATE					ldt_date_from,		&
						ldt_date_to,		&
						ldt_date_cancel,	&
						ldt_external_date
BOOLEAN				lb_dov_ok

string ls_cash_flow_code

ls_rep_com_type = dw_card.GetItemString(1, "rep_com_type")

//17.03.2026 - $$HEX1$$1404$$ENDHEX$$. $$HEX1$$1204$$ENDHEX$$. $$HEX8$$1a043e043b043e043c04380435044604$$ENDHEX$$. ls_rep_com_type <> 'R'. $$HEX24$$1f0435044704300442044c04200030043a044204300420004004300437043d043e0433043b0430044104380439042000$$ENDHEX$$(SYBASE-17713)
if not isnull(dw_card.object.prior_rep_id[1]) and ls_rep_com_type <> 'R' then
	MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$",'$$HEX22$$1d0435043b044c0437044f0420003f043504470430044204300442044c0420003e0442044704350442044b04$$ENDHEX$$,$$HEX33$$38043c0435044e0449043804350420003f044004350434043204300440043804420435043b044c043d044b043504200034043e043a0443043c0435043d0442044b04$$ENDHEX$$!')
	return 0
end if

// SYBASE-16086 $$HEX52$$14043e044004300431043e0442043a04300420003f0440043e04460435043404430440044b042000330435043d0435044004300446043804380420003e0442044704350442043e04320420004104200043044704350442043e043c0420001c042704140420002000$$ENDHEX$$26.03.2025  ABogachenkov
// $$HEX35$$1f0440043e0432043504400438043c0420003d0430043b0438044704380435042000380437043c0435043d0435043d04380439042000320420003e0442044704350442043504$$ENDHEX$$
dw_card.acceptText ()
if ib_need_save then
	MessageBox ('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX68$$1f043504400435043404200032044b0432043e0434043e043c0420003e04420447043504420430042000320420004404300439043b0420003d0435043e04310445043e04340438043c043e04200041043e044504400430043d04380442044c0420004104340435043b0430043d043d044b0435042000380437043c0435043d0435043d0438044f04$$ENDHEX$$!', Exclamation!)
	return 0
end if
// $$HEX47$$1f0440043e0432043504400438043c0420003d0430043b04380447043804350420003f043e0434043f043804410430043d0442043e043204200034043b044f0420003d043e0432043e0433043e0420003e04420447043504420430042000$$ENDHEX$$($$HEX47$$34043b044f0420003e044104420430043b044c043d044b04450420004104420430044204430441043e043204200040043504340430043a044204380440043e04320430043d04380435042000370430043f0440043504490435043d043e04$$ENDHEX$$)
if dw_card.object.rep_state[1] = 'N' then
	if isNull (dw_card.object.id_dover[1]) then
		if MessageBox ('$$HEX19$$12044b0432043e04340420003e04420447043504420430042000320420004404300439043b04$$ENDHEX$$', '$$HEX43$$120420003e044204470435044204350420003d043504200043043a043004370430043d0420003f043e0434043f043804410430043d044204200041043e042000410442043e0440043e043d044b042000130420042104$$ENDHEX$$. $$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?', &
			Question!, YesNo!, 2) <> 1 then return 0
	end if
	if trim (nvl (dw_card.object.partner_sign[1], '')) = '' then
		if MessageBox ('$$HEX19$$12044b0432043e04340420003e04420447043504420430042000320420004404300439043b04$$ENDHEX$$', '$$HEX48$$120420003e044204470435044204350420003d043504200043043a043004370430043d0420003f043e0434043f043804410430043d044204200041043e042000410442043e0440043e043d044b0420003f043004400442043d04350440043004$$ENDHEX$$. $$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?', &
			Question!, YesNo!, 2) <> 1 then return 0
	end if
end if

SetPointer(HourGlass!)

//-------------------------------------------------------------------------------------------
// SYBASE-3330 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 22.04.2016 $$HEX20$$11043b043e043a04380440043e0432043a043004200032044b043f043b043004420420001a041204$$ENDHEX$$
//-------------------------------------------------------------------------------------------
ll_rep_id = dw_card.object.rep_id[1]
li_res = uf_check_closed_period(ll_rep_id, -1, ls_error)
IF li_res  = -1 and gnv_app.ib_admin_role THEN
	IF MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", ls_error + "~r~r$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?", Question!, YesNo!) <> 1 THEN Return
ELSEIF li_res < 0 THEN
	 MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", ls_error +  "~r~r$$HEX18$$1e043f04350440043004460438044f042000370430043f0440043504490435043d043004$$ENDHEX$$", Exclamation!) 
	 RETURN
END IF
//-------------------------------------------------------------------------------------------

//$$HEX23$$1f0435044704300442044c0420003e0442044704350442043e04320420003f043e0420001e042104100413041e04$$ENDHEX$$
if lower(dw_list.dataobject) = 'd_osago_report_detail' or lower(dw_list.dataobject) = 'd_osago_direktor_xls' then
	if isValid(dw_list) then
		ls_path = 'c:\'+trim(nvl(dw_card.GetItemString(1, "rep_number"),'$$HEX10$$1e0442044704350442041e042104100413041e04$$ENDHEX$$'))+'.xls' 
		li_rc = GetFileSaveName ( "$$HEX12$$23043a043004360438044204350420004404300439043b04$$ENDHEX$$", ls_path, ls_file, "XLS", "Microsoft Office Excel (*.xls),*.xls")
		if li_rc = 1 then 
			li_res = uf_save_dw_as_excel(dw_list, ls_path)	//$$HEX24$$12044b0437043e043204200033043b043e04310430043b044c043d043e0439042000440443043d043a04460438043804$$ENDHEX$$.
		end if
	end if
	//$$HEX13$$150441043b043804200031044b043b043e042000470442043e04$$ENDHEX$$-$$HEX12$$42043e0420003f0440043e0420001e042104100413041e04$$ENDHEX$$, $$HEX39$$42043e0420003c044b042000410420004d04420438043c042000370430043a043e043d04470438043b043804200038042000340430043b044c044804350420003d04350420003804340451043c04$$ENDHEX$$!
	return
end if

//$$HEX28$$2004300431043e044204300435043c042000410420003e0431044b0447043d044b043c04380420003e04420447043504420430043c043804$$ENDHEX$$.
ls_rep_type = dw_card.GetItemString(1, "rep_type")
//ls_rep_com_type = dw_card.GetItemString(1, "rep_com_type")
ll_flag_official = dw_card.GetItemDecimal(1, "flag_official")
li_res = 1
ls_cash_flow_code = dw_card.GetItemString(1, "cash_flow_code") //GAA

lnv_golden = CREATE n_cst_golden
//lnv_golden = CREATE n_cst_golden_very_last		//Gourin

lnv_golden.idw_source = dw_card // Gronskiy 20230517

li_res = lnv_golden.of_connect_excel( ls_error)								//$$HEX15$$21043e0437043404300451043c0420003e0431044a0435043a0442042000$$ENDHEX$$instance inv_oleobject ("Excel.Application") 
if li_res = 1 then 			//$$HEX15$$21043e043704340430043b04380420003e0431044a0435043a0442042000$$ENDHEX$$instance inv_oleobject ("Excel.Application") 
	if ls_rep_com_type = "M" and 1 = 2 then // SYBASE-17221 $$HEX9$$1e0442043a043b044e04470438043b042000$$ENDHEX$$Gronskiy 20250803 
		li_res = lnv_golden.of_manager_report(dw_card.GetItemDecimal(1, "rep_id"), -1, ls_error)
	// SYBASE-17221  $$HEX59$$14043e044004300431043e0442043a043004200038043d044204350440044404350439044104300420003e0442044704350442043e043204200034043b044f0420004304470435044204300420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e0432042000$$ENDHEX$$Gronskiy 20250803
	elseif (ls_rep_type = 'A' or ls_rep_type = 'B') and pos ('MQY', nvl (ls_rep_com_type,' ')) > 0 and ls_cash_flow_code = '378' then
		li_res = lnv_golden.of_motivational_act (ll_rep_id, -1, ls_error)
	elseif (MID(ls_rep_type,1, 1) = "A"  or MID(ls_rep_type, 1, 1) = 'B') and ls_rep_com_type = "C"   then
		//$$HEX25$$1e04420447043504420420003f043e0420003a043e043c0438044104410438044f043c0420001004330435043d0442043004$$ENDHEX$$/$$HEX7$$110440043e043a04350440043004$$ENDHEX$$
		
		//Sybase-3021 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 	//$$HEX29$$1f0440043e043204350440044f0435043c042000410442043004420443044104200034043e0432043504400435043d043d043e04410442043804$$ENDHEX$$
		ll_check_dover_date = long(nvl(dw_card.object.check_dover_date[1], 0))

		//SYBASE-9336 Gourin	07-02-2022
		ldt_date_from 	 	= Date(dw_card.getitemdatetime(1, 'dover_date_from')) 
		ldt_date_to		 	= Date(dw_card.getitemdatetime(1, 'dover_date_to'))
		ldt_date_cancel 	= Date(dw_card.getitemdatetime(1, 'dover_date_cancel')) 
		ldt_external_date = Date(dw_card.getitemdatetime(1, 'external_date')) 
		
		IF NOT IsNull(ldt_date_cancel) AND ldt_date_cancel < ldt_date_to THEN
			ldt_date_to = ldt_date_cancel
		END IF
		
		lb_dov_ok = (ldt_date_from <= ldt_external_date AND ldt_external_date < ldt_date_to)
		
		IF NOT lb_dov_ok THEN //if ll_check_dover_date > 0   then
			//$$HEX13$$1e043104400430043104300442044b043204300435043c042000$$ENDHEX$$ib_scip_forming = true  - $$HEX36$$3e043104350441043f043504470438043204300435043c0420003f044004350440044b04320430043d0438043504200044043e0440043c04380440043e04320430043d0438044f04$$ENDHEX$$
			
			IF MessageBox("$$HEX19$$12044b0432043e04340420003e04420447043504420430042000320420004404300439043b04$$ENDHEX$$",  "$$HEX60$$1d043e043c0435044004200034043e0432043504400435043d043d043e0441044204380420003f043e0434043f043804410430043d0442043004200013042004210420003d043504200034043504390441044204320443043504420420003d04300420003404300442044304200030043a04420430042000$$ENDHEX$$~r~r" + & 
								"$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?", Question!, YesNo!) <>1 then goto EXIT_11	//return 1
		END IF
		
		ld_entity_id = dw_card.getitemdecimal( 1, "entity_id")
		ld_mis_ag_id =  dw_card.getitemdecimal( 1, "ag_id")
		ld_ag_id = dw_card.getitemdecimal( 1, "ag_id_basis")
		li_rc = 0

		if ld_entity_id = 57586 then //$$HEX4$$1e041e041e042000$$ENDHEX$$"$$HEX27$$25043e0443043c0420001a044004350434043804420420004d043d0434042000240438043d0430043d0441042000110430043d043a04$$ENDHEX$$"  $$HEX13$$1d04350430043a044204380432043d044b043904200041042000$$ENDHEX$$2024-09-07
			select count(*) 
			INTO :li_rc
			from dbo.ais_entity_ext_param
			where 
				param_name ='AOTemplate' AND 
				entity_id = :ld_entity_id AND
				ag_id = :ld_ag_id	AND		/*ag_id = :ld_mis_ag_id  --$$HEX2$$32042000$$ENDHEX$$ais_entity_ext_param $$HEX12$$3504410442044c04200042043e043b044c043a043e042000$$ENDHEX$$ag_id*/
				num_param = 23;
				
			IF li_rc >0 THEN
			// $$HEX45$$1f0435044704300442044c04200038043d0434043804320438043404430430043b044c043d043e0433043e04200030043a04420430042000410420003d043e043c04350440043e043c0420003a043e0440043e0431043a043804$$ENDHEX$$.
				li_res = lnv_golden.uf_print_broker_box_number(ll_rep_id, -1, cbx_group.Checked, ref  ls_error)
			end if
		else
			// $$HEX65$$1f0440043e043204350440043a04300420003d0430043b043804470438044f04200038043d0434043804320438043404430430043b044c043d043e043904200044043e0440043c044b04200030043a044204300420003d043004200034043e0433043e0432043e044004350420003f043e0441044004350434043d0438043a043004$$ENDHEX$$.				
			select count(*) 
			INTO :li_rc
			from dbo.ais_entity_ext_param
			where 
				param_name ='AOTemplate' AND 
				entity_id = :ld_entity_id AND
				ag_id = :ld_ag_id	AND		/*ag_id = :ld_mis_ag_id  --$$HEX2$$32042000$$ENDHEX$$ais_entity_ext_param $$HEX12$$3504410442044c04200042043e043b044c043a043e042000$$ENDHEX$$ag_id*/
				(num_param between 24 and 65 OR num_param in ( 77, 88, 91 )	)		/*//Gurin SYBASE-9455  // SYBASE-11042  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.  15.12.2025, SYBASE-19939*/
				using SQLCA; 
			/*	
			if li_rc=0 then
				ld_mis_ag_id =  dw_card.getitemdecimal( 1, "ag_id_basis")
				
				select count(*) 
				INTO :li_rc
				from dbo.ais_entity_ext_param
				where 
					param_name ='AOTemplate' AND 
					entity_id = :ld_entity_id AND
					ag_id = :ld_mis_ag_id AND
					(num_param between 24 and 65 OR num_param in ( 77, 88 ))	//Gurin SYBASE-9455  // SYBASE-11042  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.  15.12.2025
					using SQLCA;
			end if
			*/
				
			IF li_rc > 0 THEN
				// $$HEX53$$1d043004200034043e0433043e0432043e044004350420003f043e0441044004350434043d0438043a04300420003504410442044c04200038043d0434043804320438043404430430043b044c043d0430044f04200044043e0440043c043004200030043a0442043004$$ENDHEX$$.	
																						// SUPRT-15990 $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.  23.01.2026
				if ld_entity_id = 6614 and ld_mis_ag_id = 312341 then  	//SYBASE-11042 $$HEX57$$18043d0434043804320438043404430430043b044c043d0430044f04200044043e0440043c043004200030043a0442043004200010041a04110420001004310441043e043b044e0442042000110430043d043a042000200034043b044f04200034043e0433043e0432043e04400430042000$$ENDHEX$$ID = 312341			$$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.  20.11.2025
						li_res = lnv_golden.uf_print_broker_template_6614(ll_rep_id, -1, cbx_group.Checked, ref  ls_error)
				Else
					choose case ld_entity_id
							case 42958 //SYBASE-9455 $$HEX46$$1d0435044104420430043d0434043004400442043d0430044f04200044043e0440043c043004200030043a044204300420001f0410041e0420002104310435044004310430043d043a04200020043e04410441043804380420000900$$ENDHEX$$Gurin
								li_res = lnv_golden.uf_print_broker_template_9465(ll_rep_id, -1, cbx_group.Checked, ref  ls_error)
		//						li_res = lnv_golden.of_agent_report_test(ll_rep_id, -1, cbx_group.Checked,  ls_error)
							case 23487 //SYBASE-8374 $$HEX9$$110410041d041a04200013041f0411042000$$ENDHEX$$($$HEX2$$10041e04$$ENDHEX$$) SYBASE-9336 Gurin
								li_res = lnv_golden.dynamic uf_print_broker_template_8374(ll_rep_id, -1, cbx_group.Checked, ref  ls_error)
							case 66643 //SYBASE-8102 $$HEX4$$1e041e041e042000$$ENDHEX$$"$$HEX24$$210442044004300445043e0432043e0439042000310440043e043a043504400420001e043f04420438043c0443043c04$$ENDHEX$$"
								li_res = lnv_golden.uf_print_broker_template_8102(ll_rep_id, -1, cbx_group.Checked, ref  ls_error)
							CASE 67168 //SYBASE-9310 C$$HEX27$$42044004300445043e0432043e04350420003004330435043d0442044104420432043e0420001e041f04220418041c0423041c042000$$ENDHEX$$Gurin	
								li_res = lnv_golden.uf_print_broker_template_9310(ll_rep_id, -1, cbx_group.Checked, ref  ls_error)
								
							CASE ELSE
								/*
								//$$HEX25$$2304340430043b04380442044c04200032044104350420003a0440043e043c04350420004104420440043e043a0438042000$$ENDHEX$$*** $$HEX15$$3f043e0441043b043504200042043e0433043e0420003a0430043a042000$$ENDHEX$$SYBASE-9647 $$HEX16$$32044b04390434043504420420003d043004200031043e043504320443044e04$$ENDHEX$$
								//$$HEX15$$1b04380431043e04200032042000440443043d043a044604380438042000$$ENDHEX$$uf_check_enabled $$HEX14$$4304340430043b04380442044c0420004104420440043e043a044304$$ENDHEX$$:
								//union all select 'GurinEv', 'n_cst_golden.uf_print_broker_template', 1
								//$$HEX20$$18043b04380420003f0440043e04410442043e0420003f043e043c0435043d044f0442044c042000$$ENDHEX$$..., 1 $$HEX3$$3d0430042000$$ENDHEX$$..., 0
								STRING		ls_pbobject
								INTEGER		li_enabled
		
								ls_pbobject = 'n_cst_golden.uf_print_broker_template' //SYBASE-9647	Gurin 27.06.2022
								select dbo.uf_check_enabled(:ls_pbobject) into :li_enabled from sysusers;
								
								IF li_enabled = 1 THEN
									li_res = lnv_golden.uf_print_broker_template_9647(ll_rep_id, -1, cbx_group.Checked, ref ls_error)
								END IF
								*/
								li_res = lnv_golden.uf_print_broker_template(ll_rep_id, -1, cbx_group.Checked, ref  ls_error) //***
					end choose
				end if
			end if
		end if
		
		if li_res < 0 then 
			MessageBox ("$$HEX43$$1e044804380431043a04300420003f044004380420003f0435044704300442043804200038043d0434043804320438043404430430043b044c043d043e043904200044043e0440043c044b04200010043a0442043004$$ENDHEX$$.", &
										"Error = " +ls_error + "~r~n" + &
										"$$HEX6$$1f0435044704300442044c04$$ENDHEX$$/$$HEX27$$32044b0433044004430437043a0430042000320420004404300439043b0420003e044104420430043d043e0432043b0435043d043004$$ENDHEX$$!", StopSign!, OK!)
			goto EXIT_11
		end if
		if li_rc > 0 then
			// $$HEX65$$18043d0434043804320438043404430430043b044c043d0430044f04200044043e0440043c043004200030043a044204300420003d043004200034043e0433043e0432043e044004350420003f043e0441044004350434043d0438043a043004200031044b043b04300420004004300441043f04350447043004420430043d043004$$ENDHEX$$. $$HEX7$$12044b0445043e04340438043c04$$ENDHEX$$.
			goto EXIT_11
		end if	
		
		//  $$HEX37$$18043d0434043804320438043404430430043b044c043d044b044504200044043e0440043c04200030043a044204300420003d0435043e0431043d04300440044304360435043d043e04$$ENDHEX$$. $$HEX19$$1f0440043e0434043e043b043604300435043c04200040043004370433043e0432043e044004$$ENDHEX$$.
		IF cbx_test.Checked = TRUE THEN	//cbx_test.Checked = True ($$HEX17$$2d043b0435043c0435043d04420420003d04350432043804340438043c044b043904$$ENDHEX$$, $$HEX30$$330430043b043a043004200043044104420430043d043e0432043b0435043d04300420003f043e04200043043c043e043b04470430043d0438044e04$$ENDHEX$$, $$HEX12$$41043d04300442044c0420003d0435043b044c0437044f04$$ENDHEX$$!)
			//************************************************************
			// Description: SYBASE-1204 17.10.2012 01.00 $$HEX18$$110443043b04330430043a043e043204200012043b0430043404380441043b0430043204$$ENDHEX$$
			//************************************************************
					//SYBASE-7577 $$HEX11$$2004300437044004300431043e0442043a0430042000$$ENDHEX$$- $$HEX29$$120435044004410442043a04300420003d043e0432043e043904200044043e0440043c044b04200030043a04420430042000140412041e042304$$ENDHEX$$
					//$$HEX7$$1f044204380447043a0430042000$$ENDHEX$$cbx_dvou $$HEX47$$3f0435044004350432043504340435043d04300420003204200040043504360438043c0420003f0435044704300442043804200030043a0442043e0432042000140412041e04230420003204200044043e0440043c043004420435042000$$ENDHEX$$2021.
					//$$HEX18$$150441043b043804200035045104200043044104420430043d043e043204380442044c04$$ENDHEX$$, $$HEX19$$3204370432043e04340438043c0420003f043504400435043c0435043d043d0443044e042000$$ENDHEX$$lnv_golden.ib_dvou2021 $$HEX19$$38042000410431044004300441044b043204300435043c0420003f044204380447043a044304$$ENDHEX$$.
					//2021-02-08 $$HEX9$$2104350434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX7$$1f044204380447043a0443042000$$ENDHEX$$cbx_dvou.checked $$HEX8$$41043f0440044f04420430043b042000$$ENDHEX$$($$HEX14$$3d043504200043044104420430043d043e0432043b0435043d043004$$ENDHEX$$!).
					if cbx_dvou.checked then 
						lnv_golden.ib_dvou2021 = True
						cbx_dvou.checked = False
					end if
			if cbx_dvou.checked and ll_flag_official = 3 then
				//$$HEX43$$1e044204470435044204200034043b044f0420001a043e043d04410443043b044c04420430043d044204300420003804200032044b0432043e04340420003204200044043e0440043c0435042000140412041e042304$$ENDHEX$$
				//li_res = lnv_golden.of_agent_report_dvou(dw_list.GetItemDecimal(1, "rep_id"), -1, cbx_group.Checked,  ls_error)
				li_res = lnv_golden.of_agent_report_dvou(ll_rep_id, -1, cbx_group.Checked,  ls_error)
			else
				//$$HEX12$$1e04420447043504420420001004330435043d0442043004$$ENDHEX$$/$$HEX25$$110440043e043a04350440043004200038043b04380420001a043e043d04410443043b044c04420430043d04420430042000$$ENDHEX$$($$HEX15$$3d04350420003204200044043e0440043c0435042000140412041e042304$$ENDHEX$$)
				//li_res = lnv_golden.of_agent_report_test(dw_card.GetItemDecimal(1, "rep_id"), -1, cbx_group.Checked,  ls_error)
				li_res = lnv_golden.of_agent_report_test(ll_rep_id, -1, cbx_group.Checked,  ls_error)
			end if
		ELSEIF cbx_report_new.Checked = TRUE THEN	//cbx_report_new.Checked = False ($$HEX17$$2d043b0435043c0435043d04420420003d04350432043804340438043c044b043904$$ENDHEX$$, $$HEX33$$330430043b043a04300420003d043504200043044104420430043d043e0432043b0435043d04300420003f043e04200043043c043e043b04470430043d0438044e04$$ENDHEX$$, $$HEX16$$3f043e044104420430043204380442044c0420003d0435043b044c0437044f04$$ENDHEX$$!)
			//li_res = lnv_golden.of_agent_report_new(dw_card.GetItemDecimal(1, "rep_id"), -1, cbx_group.Checked,  ls_error)
			li_res = lnv_golden.of_agent_report_new(ll_rep_id, -1, cbx_group.Checked,  ls_error)
		ELSE		//$$HEX27$$21044e043404300420003f043e043a04300420003d04350420003f043e043f0430043404300435043c0420003d0438043a0430043a04$$ENDHEX$$.
			//li_res = lnv_golden.of_agent_report(dw_card.GetItemDecimal(1, "rep_id"), -1, cbx_group.Checked,  ls_error)
			li_res = lnv_golden.of_agent_report(ll_rep_id, -1, cbx_group.Checked,  ls_error)
		END IF
	
	elseif ls_rep_type = "AS" and ls_rep_com_type = "+" then
		//$$HEX14$$1e04420447043504420420003f043e0420001e042104100413041e04$$ENDHEX$$+ $$HEX6$$1004330435043d0442043004$$ENDHEX$$/$$HEX8$$110440043e043a043504400430042000$$ENDHEX$$- $$HEX25$$17043404350441044c042000420430043a0438044504200031044b0442044c0420003d04350420003c043e04360435044204$$ENDHEX$$, $$HEX13$$3d0435044204200037043d043004470430043d04380439042000$$ENDHEX$$rep_type = "AS", $$HEX4$$420430043c042000$$ENDHEX$$char(1)
		//li_res = lnv_golden.of_report_osago(dw_card.GetItemDecimal(1, "rep_id"), nvl(dw_card.GetItemString(1, "rep_number"),'$$HEX5$$1e044104300433043e04$$ENDHEX$$'))
		li_res = lnv_golden.of_report_osago(ll_rep_id, nvl(dw_card.GetItemString(1, "rep_number"),'$$HEX5$$1e044104300433043e04$$ENDHEX$$'))
	elseif ls_rep_com_type = 'R' then
		//17.03.2026 - $$HEX1$$1404$$ENDHEX$$. $$HEX1$$1204$$ENDHEX$$. $$HEX8$$1a043e043b043e043c04380435044604$$ENDHEX$$. $$HEX24$$1f0435044704300442044c04200030043a044204300420004004300437043d043e0433043b0430044104380439042000$$ENDHEX$$(SYBASE-17713)
		li_res = lnv_golden.of_ar_report(ll_rep_id, ls_error)
	else
		//$$HEX18$$1e04420447043504420420003f043e0420001f0440043e04340430043204460430043c04$$ENDHEX$$
		//li_res = lnv_golden.of_sale_report(dw_card.GetItemDecimal(1, "rep_id"), -1, cbx_group.Checked, ls_error)
		li_res = lnv_golden.of_sale_report(ll_rep_id, -1, cbx_group.Checked, ls_error)
	end if
	if li_res < 0 then 
			MessageBox ("$$HEX22$$1e044804380431043a04300420003f044004380420003f0435044704300442043804200010043a0442043004$$ENDHEX$$.", "Error = " +ls_error + "~r~n$$HEX6$$1f0435044704300442044c04$$ENDHEX$$/$$HEX27$$32044b0433044004430437043a0430042000320420004404300439043b0420003e044104420430043d043e0432043b0435043d043004$$ENDHEX$$!", StopSign!, OK!)
	else
			MessageBox ("$$HEX6$$1f0435044704300442044c04$$ENDHEX$$/$$HEX20$$32044b0433044004430437043a0430042000320420004404300439043b04200010043a0442043004$$ENDHEX$$/$$HEX6$$1e0442044704350442043004$$ENDHEX$$.", "$$HEX6$$1f0435044704300442044c04$$ENDHEX$$/$$HEX38$$32044b0433044004430437043a0430042000320420004404300439043b04200010043a0442043004200037043004320435044004480435043d0430042000430441043f04350448043d043e04$$ENDHEX$$!~r~n" + ls_error, Information!, OK!)
	end if
else
	MessageBox("$$HEX19$$12044b0432043e04340420003e04420447043504420430042000320420004404300439043b04$$ENDHEX$$.", "$$HEX15$$21043e0437043404300442044c0420003e0431044a0435043a0442042000$$ENDHEX$$('Excel.Application') $$HEX13$$3d04350420003f043e043b044304470438043b043e0441044c04$$ENDHEX$$.~r~n" + ls_error, StopSign!, OK!) //$$HEX8$$1f043504470430043b044c043a043004$$ENDHEX$$.	
end if
EXIT_11:
if isValid(lnv_golden.inv_oleobject) then
	//$$HEX19$$370430043a0440043e0435043c0420003f04400438043b043e04360435043d04380435042000$$ENDHEX$$Excel, $$HEX31$$3404300431044b0420003d04350420003704300441043e0440044f043b0420003e043d0420003f0430043c044f0442044c0420003a043e043c043f043004$$ENDHEX$$. $$HEX8$$1a043e043c0430043d04340430042000$$ENDHEX$$destroy lnv_golden $$HEX15$$4d0442043e0433043e0420003d0435042000340435043b04300435044204$$ENDHEX$$.
	//$$HEX5$$150441043b0438042000$$ENDHEX$$Excel $$HEX13$$31044b043b04300420004104340435043b0430043d0430042000$$ENDHEX$$inv_oleobject.DisconnectObject(), $$HEX3$$42043e042000$$ENDHEX$$Quit() $$HEX10$$3d04350420003f0440043e045104340451044204$$ENDHEX$$! 
	//$$HEX17$$100420003e043d04200031044b043b04300420004104340435043b0430043d043004$$ENDHEX$$, $$HEX29$$4d0442043e042000370430043f04430441043a0420003804370420003a043004400442043e0447043a04380420003e0442044704510442043004$$ENDHEX$$!
	//lnv_golden.inv_oleobject.Quit()
	destroy lnv_golden		// inv_oleobject ("Excel.Application")  $$HEX15$$43043d043804470442043e04360430043504420441044f04200032042000$$ENDHEX$$destructor lnv_golden 
end if

return
end event

type cb_close from u_cb_cancel within w_middleman_report_card
integer x = 3881
integer y = 2272
integer width = 402
integer height = 112
integer taborder = 50
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "     $$HEX7$$170430043a0440044b0442044c04$$ENDHEX$$"
end type

type dw_list from u_dw within w_middleman_report_card
event ue_extract_dvou ( )
integer y = 1248
integer width = 4311
integer height = 1000
integer taborder = 10
string dataobject = "d_mid_report_detail_quick"
boolean hscrollbar = true
boolean livescroll = false
boolean ib_save_layout = true
end type

event ue_extract_dvou();//string ls_path, ls_file
//boolean lb_exist
//int li_rc,li_ret
//long ll_index
//string ls_name
////long i, ll_count, ll_start, ll_finish
//string ls_modify,ls_numcol,ls_name_col,ls, ls_dop
//
//LONG						ll_limit,			&
//							ll_rows,				&
//							ll_row,				&
//							ll_start,			&
//							ll_finish
//n_dwr_service_parm 	lnvo_parm
//n_dwr_service_excel 	lnvo_excel
//DATASTORE				lds
//
//
//SetPointer(HourGlass!)
//
//ll_rows = ads.RowCount()
//
//IF ll_rows = 0 THEN RETURN
//
//lds = CREATE DATASTORE
//lds.dataobject = ads.dataobject
//
//ls_file = 'report'
//ls_path = 'c:\'
//
//IF right(ls_path,1)<>'\' THEN ls_path+='\'
//
//IF pos(ls_file,':') > 0 THEN
//   ls_file = replace(ls_file,pos(ls_file,':'),1,'_')
//END IF    
//
//ls_path += ls_file 
//li_rc 	= GetFileSaveName ("$$HEX22$$12044b0431043e04400420004404300439043b043004200034043b044f042000370430043f04380441043804$$ENDHEX$$", ls_path, ls_file, "", "$$HEX6$$2404300439043b044b042000$$ENDHEX$$Excel 2007-2010 (*.xlsx),*.xlsx,$$HEX6$$2404300439043b044b042000$$ENDHEX$$Excel 97-2003 (*.xls),*.xls" , ls_path,  32770)
//
//IF li_rc = 1 THEN 
////	ldw_copy = dw_list
//	lb_exist = FileExists(ls_path)
//
//	IF lb_exist THEN 
//      li_ret = MessageBox("$$HEX12$$170430043f04380441044c0420004404300439043b043004$$ENDHEX$$", "$$HEX19$$2404300439043b04200043043604350420004104430449043504410442043204430435044204$$ENDHEX$$: " + ls_path+"~n$$HEX12$$1f04350440043504370430043f0438044104300442044c04$$ENDHEX$$?", Question!, YesNo!)
//		
//      if li_ret =1 THEN 
//			FileDelete(ls_path) 
//		ELSE
////			If isValid(ads) then destroy ads
//			RETURN                 
//		END IF
//	END IF                                       
//
//	//$$HEX8$$12044b043104400430043b0438042000$$ENDHEX$$- $$HEX28$$37043d04300447043804420420003f04400438044104420443043f04300435043c0420003a04200041043e043704340430043d0438044e04$$ENDHEX$$
//	lnvo_excel 	= CREATE n_dwr_service_excel 
//	lnvo_parm 	= CREATE n_dwr_service_parm
//	
//	lnvo_parm.ib_show_progress = TRUE
//	lnvo_parm.ib_enable_merge_cells = FALSE
//	
//	if right(lower(ls_file),3)='xls' then
//		lnvo_parm.is_version = '97'
//		ls_name = mid(ls_file,1, len(ls_file)-4 )
//		ls_dop = '.xls'
//		ll_limit = 50000
//	else
//		lnvo_parm.is_version = 'OOXML'
//		ls_name = mid(ls_file,1, len(ls_file)-5 )
//		ls_dop = '.xlsx'
//		ll_limit = 100000
//	end if
//
//	lnvo_parm.ib_group_header  = true
//
//	if ll_rows > ll_limit then
//		MessageBox('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$','$$HEX28$$1e0431044a0435043c0420004104420440043e043a0420003f044004350432044b04480430043504420420003b0438043c04380442042000$$ENDHEX$$'+string(ll_limit)+' $$HEX5$$4104420440043e043a04$$ENDHEX$$~n$$HEX45$$12044b0433044004430437043a04300420003104430434043504420420003f0440043e043804370432043504340435043d0430042000320420003d04350441043a043e043b044c043a043e0420004404300439043b043e043204$$ENDHEX$$')
//	end if	
//
//	if ll_rows <= ll_limit then
//		//Create Workbook
//		if lnvo_excel.of_create_wb(ls_file, lnvo_parm) = 1 then
//			lnvo_parm.is_sheet_name = '$$HEX6$$140430043d043d044b043504$$ENDHEX$$'
//			lnvo_excel.of_save_ds2sheet(ads, lnvo_parm)
//			lnvo_excel.of_close_wb()
//		END IF
//	ELSE
//		FOR ll_row = 1 to Ceiling(ll_rows/ll_limit)
//			ls_file = ls_name + '_' + String(ll_row) + ls_dop
//			
//			IF FileExists(ls_file) THEN 
//				FileDelete(ls_file)
//			END IF
//			
//			IF lnvo_excel.of_create_wb(ls_file, lnvo_parm) = 1 THEN
//				ll_finish = ll_row * ll_limit
//				
//				IF ll_finish > ll_rows THEN
//					ll_finish = ll_rows
//				END IF
//				
//				ll_start = (ll_row - 1) * ll_limit + 1
//				
//				lds.reset()
//				
//				ads.Rowscopy(ll_start, ll_finish, Primary!, lds, 1,Primary!)
//				
//				lnvo_parm.is_sheet_name = '$$HEX7$$140430043d043d044b0435042000$$ENDHEX$$' + String(ll_row)
//				lnvo_excel.of_save_ds2sheet(ads, lnvo_parm)
//				lnvo_excel.of_close_wb()
//			END IF
//			GarbageCollect() // Dmitry Varnavskiy 28.03.2019
//		NEXT
//	end if
//	
//	//Close Workbook
//
////	if isValid(lds) then destroy lds
//	
//	MessageBox('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!', '$$HEX16$$140430043d043d044b043504200041043e044504400430043d0435043d044b04$$ENDHEX$$!')
//	
//END IF
end event

event constructor;call super::constructor;this.of_setsort( true )
this.inv_sort.of_setcolumnheader( true )

this.of_SetRowSelect(TRUE)
inv_rowselect.of_SetStyle(2)


this.of_setparmlinkage( TRUE )
inv_parmlinkage.of_setlinkagetype( "list" )

this.inv_parmlinkage.of_setparm("rep_id", -1,"retrieve")
this.inv_parmlinkage.of_setlinkage("rep_id", "rep_id", "retrieve")


inv_parmlinkage.of_setretrieveforreselect(TRUE)




end event

event pfc_prermbmenu;call super::pfc_prermbmenu;am_dw.m_table.m_addrow.enabled = false
am_dw.m_table.m_delete.enabled = false

//Gurin 07-06-2023  SYBASE-10807

IF uf_is_dvou() THEN
	am_dw.m_table.m_useraction1.Text = "$$HEX16$$20043004410448043804440440043e0432043a0430042000140412041e042304$$ENDHEX$$"
	am_dw.m_table.m_useraction1.visible = TRUE
	am_dw.m_table.m_useraction1.enabled = TRUE //uf_is_dvou()
END IF
end event

event ue_rmb_action;call super::ue_rmb_action;/////////////////////////////////////////////////////////////////////
//	w_middleman_report_card.dw_list.ue_mb_action()
/////////////////////////////////////////////////////////////////////
//	SYBASE-10809	Gurin 07-06-2023 	$$HEX29$$21043e043a0440043004490435043d043d0430044f04200040043004410448043804440440043e0432043a0430042000140412041e0423042000$$ENDHEX$$
/////////////////////////////////////////////////////////////////////
uf_extract_dvou()
end event

event doubleclicked;call super::doubleclicked;// SYBASE-17221  $$HEX29$$14043e044004300431043e0442043a043004200038043d044204350440044404350439044104300420003e0442044704350442043e0432042000$$ENDHEX$$($$HEX18$$3c043e044204380432043004460438043e043d043d044b043504200030043a0442044b04$$ENDHEX$$) ABogachenkov 21.07.2025
dec{0} ld_id

if this.dataobject = 'd_motivact_detail' and row > 0 and row <= this.rowCount () then
	ld_id = nvl (this.object.id[row], 0)
	if ld_id > 0 then
		ids_payments.Retrieve (ld_id, 0)   // 0 - $$HEX19$$3d04350420003f043e043a0430043704300442044c0420003f043b0430044204350436043804$$ENDHEX$$, $$HEX30$$430436043504200032043a043b044e04470435043d043d044b04350420003204200034044004430433043804350420003e0442044704350442044b04$$ENDHEX$$
		if not isValid (iw_paiments) then &
			OpenWithParm (iw_paiments, ids_payments, 'w_show_one_dw')
	end if
end if

end event

event rowfocuschanged;call super::rowfocuschanged;// SYBASE-17221  $$HEX29$$14043e044004300431043e0442043a043004200038043d044204350440044404350439044104300420003e0442044704350442043e0432042000$$ENDHEX$$($$HEX18$$3c043e044204380432043004460438043e043d043d044b043504200030043a0442044b04$$ENDHEX$$) ABogachenkov 21.07.2025
dec{0} ld_id

if this.dataobject = 'd_motivact_detail' and currentrow > 0 and currentrow <= this.rowCount () &
   and isValid (iw_paiments) then
	
	ld_id = nvl (this.object.id[currentrow], 0)
	if ld_id > 0 then ids_payments.Retrieve (ld_id, 0)
end if

end event

event pfc_retrieve;	SQLCA.of_setautocommit( )
	SQLCA.Post of_restoreautocommit( )
Return super::event pfc_retrieve()

end event

type p_7 from picture within w_middleman_report_card
boolean visible = false
integer x = 2139
integer y = 1020
integer width = 73
integer height = 64
boolean bringtotop = true
boolean enabled = false
boolean originalsize = true
string picturename = "Synchronizer!"
boolean focusrectangle = false
end type

type p_9 from picture within w_middleman_report_card
integer x = 3392
integer y = 1020
integer width = 73
integer height = 64
boolean bringtotop = true
boolean enabled = false
boolean originalsize = true
string picturename = "Find!"
boolean focusrectangle = false
end type

type cbx_dvou from checkbox within w_middleman_report_card
boolean visible = false
integer x = 3136
integer y = 644
integer width = 896
integer height = 64
boolean bringtotop = true
integer textsize = -8
integer weight = 700
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 16711935
long backcolor = 67108864
string text = "$$HEX19$$12044b0432043e04340420003204200044043e0440043c0435042000140412041e0423042000$$ENDHEX$$2021"
end type

type dw_set_stamp from u_dw within w_middleman_report_card
integer x = 2665
integer y = 632
integer width = 402
integer height = 76
integer taborder = 100
boolean bringtotop = true
string dataobject = "d_set_entity_ip_stamp"
boolean vscrollbar = false
boolean border = false
boolean livescroll = false
borderstyle borderstyle = stylebox!
boolean ib_rmbmenu = false
boolean ib_rmbfocuschange = false
end type

type cbx_wp from checkbox within w_middleman_report_card
integer x = 2633
integer y = 736
integer width = 1413
integer height = 60
boolean bringtotop = true
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 8388608
long backcolor = 67108864
string text = "$$HEX40$$1e0442043e043104400430043604300442044c0420003a043e043b043e043d043a0438042000410420003d0430044704380441043b0435043d043d043e04390420003f04400435043c04380435043904$$ENDHEX$$/$$HEX9$$3a043e043c04380441044104380435043904$$ENDHEX$$"
boolean lefttext = true
end type

event clicked;// SYBASE-2766 $$HEX11$$13043e043b043e043204300447043504320430042000$$ENDHEX$$12.03.2015
string ls_dataobject

IF this.checked THEN 
	ls_dataobject = 'd_mid_report_detail_2008'
ELSE
	ls_dataobject = 'd_mid_report_detail_quick'
END IF

IF dw_list.Dataobject <> ls_dataobject THEN
	 dw_list.Dataobject = ls_dataobject
	dw_list.SetTransObject(sqlca)
	dw_list.event pfc_retrieve()
END IF
	
end event

type dw_card from u_dw within w_middleman_report_card
event ue_key pbm_dwnkey
integer y = 24
integer width = 4311
integer height = 1208
integer taborder = 20
string dataobject = "d_ais_report_card"
boolean vscrollbar = false
boolean border = false
boolean livescroll = false
end type

event ue_key;// $$HEX34$$410431044004300441044b043204300435043c04200038043d0444043e0440043c043004460438044e04200020003f043e0420003d04300436043004420438044e042000$$ENDHEX$$Del

GraphicObject which_control
string ls_column
long null_id
integer li_row
decimal{0} ldec
string ls_null
//
SetNull( null_id )
setnull(ldec)
SetNull(ls_null)

IF key = KeyDelete! then
	ls_column = dw_card.GetColumnName() 
	choose case ls_column 
		case 'department_code' 
			dw_card.setitem(1,'department_code',ls_null)
		case else
		
	end choose	
end if
end event

event constructor;call super::constructor;this.of_setsort( true )
this.inv_sort.of_setcolumnheader( true )

this.of_setparmlinkage( TRUE )
inv_parmlinkage.of_setlinkagetype( "card" )

this.inv_parmlinkage.of_setparm("rep_id", -1,"retrieve,dw,find")
this.inv_parmlinkage.of_setlinkage("rep_id", "rep_id", "retrieve,find")


inv_parmlinkage.of_setretrieveforreselect(TRUE)




end event

event buttonclicked;call super::buttonclicked;// ************************************************
// Modified: 	18.03.2021	by: Gronskiy
//     What: 	SYBASE-7757 $$HEX8$$1e044804380431043a04300420001621$$ENDHEX$$21 ($$HEX12$$410432044f0437044c0420003c0435043604340443042000$$ENDHEX$$AIS $$HEX2$$38042000$$ENDHEX$$CDP)
// ************************************************
decimal{0}	ld_null, ldec_id_dover
string 		ls_find
long 			ll_find, ll_rc
string			ls_cdp_key
string			ls_null
string ls_exmessage, ls_exname //SYBASE-7757
datawindowchild ldw_ag

if row < 1 then return

dw_card.accepttext ()
SetNull (ls_null) ;  setNull (ld_null)

Try //SYBASE-7757 Set Try
	choose case lower(dwo.name)
	case 'b_delete'
		this.SetItem(row, "ag_id", ld_null)
		
	case 	'b_add'
		ls_cdp_key	=	this.getitemstring(1,'cdp_key')	
		IF Len(ls_cdp_key)>0 then
			uf_updateentityrequest(0)
			cb_save.event clicked( )
		END IF
		
	case  'b_cdp'
	//$$HEX10$$1c0438044504300439043b043e04320420001004$$ENDHEX$$.$$HEX1$$2104$$ENDHEX$$. 25.08.2011 $$HEX2$$21043c04$$ENDHEX$$.$$HEX7$$3704300434043004470438042000$$ENDHEX$$SYBASE-194 $$HEX2$$38042000$$ENDHEX$$SYBASE-317
		of_fill_edo()
	
	//$$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 26.12.2011 $$HEX1$$3304$$ENDHEX$$. Sybase-722
	//$$HEX22$$1e0431043d0443043b0435043d0438043504200034043e0432043504400435043d043d043e04410442043804$$ENDHEX$$
	case 'bt_del_sign'
		this.SetItem (row, "id_dover", ld_null)
		// SYBASE-16086 $$HEX53$$14043e044004300431043e0442043a04300420003f0440043e04460435043404430440044b042000330435043d0435044004300446043804380420003e0442044704350442043e04320420004104200043044704350442043e043c0420001c0427041404200020002000$$ENDHEX$$ABogachenkov 18.03.2025   
		this.Object.id_edover[row] = ld_null
		this.Object.dover_type[row] = ld_null
		
	//$$HEX26$$1e0431043d0443043b0435043d043804350420003f043e0434043f0438044104380420003f043004400442043d04350440043004$$ENDHEX$$
	case 'bt_del_partner_sign'
		this.SetItem (row, "partner_sign", ls_null)	
		this.Object.legate_id[row] = ld_null		// SYBASE-16086  ABogachenkov 18.03.2025
		this.Object.partner_dover_type[row] = ld_null
		
	//$$HEX32$$1e0431043d043e0432043b0435043d0438043504200041043f04380441043a043004200034043e0432043504400435043d043d043e0441044204350439040900$$ENDHEX$$
	case 'bt_refresh'
		ldec_id_dover = -1
		if dw_card.object.rep_state[1] ='N' then
			uf_get_sign_ao (ldec_id_dover)
		end if
	
	//$$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 13.01.2012 $$HEX1$$3304$$ENDHEX$$. Sybase-696
	//$$HEX13$$1f043e04380441043a0420003f043e043b04380441043e043204$$ENDHEX$$
	case 'bt_find_pol'
		
		ls_find = trim(nvl(this.object.find_policy[1],''))
		if ls_find <>'' then
			ls_find ="num_agreement like '"+ls_find+"'"
			ll_find = dw_list.find( ls_find, 1, dw_list.rowcount( ) )
			if ll_find > 0 then 
				dw_list.selectrow( 0, false)
				dw_list.scrolltorow( ll_find)
				dw_list.setrow(ll_find)
					dw_list.selectrow(ll_find, true)
			end if 
		end if	
		
	case 'b_audit'
		of_audit()
		
	case 'b_all_ag'
		//SUPRT-12203 ABogachenkov 28.02.2025
		if dw_card.GEtChild ("ag_id", ldw_ag) = 1 then
			ll_rc = ldw_ag.setfilter (is_rawFilter)
			ldw_ag.filter ()
			dw_card.Modify ("ag_id.dddw.Lines=10")	// $$HEX21$$470442043e0431044b0420003f043e044f04320438043b0441044f04200041043f04380441043e043a04$$ENDHEX$$, $$HEX18$$350441043b04380420003e043d04200031044b043b0420003f044304410442043e043904$$ENDHEX$$
		end if
		
	End choose
	
//Catch ( SoapException e1 )	
//	ls_exmessage = e1.GetMessage()
//	ls_exname = 'SoapException'
Catch (PBXRuntimeError e2)	
	ls_exmessage = e2.GetMessage()
	ls_exname = 'PBXRuntimeError'
Catch (RuntimeError e3)
	ls_exmessage = e3.GetMessage()
	ls_exname = 'RuntimeError'
Finally
	If len(ls_exmessage) > 0 Then MessageBox(ls_exname,ls_exmessage)	
End Try
end event

event pfc_update;long	ll_row, ll_r, ll_ag_id, ll_state, ll_rep_id
string	ls_state, ls_info, ls_error
datawindowchild ldw_ag
integer	li_new_com_pay_type_id, li_com_pay_type_id

ll_row = this.getrow()
if ll_row <= 0 then return -1

if this.AcceptText() <> 1 then return -1

		

if nvl(this.GetItemString(ll_row, "rep_com_type"), "") = "C" and & 
		nvl(this.GetItemString(ll_row, "rep_type"), "") <> "S" and & 
		nvl(this.GetItemDecimal(ll_row, "flag_official"), 0) = 0 then
	
	ll_ag_id = this.GEtItemDecimal(ll_row, "ag_id")
	ls_info = ""
	
	if nvl(ll_ag_id, -1) > 0  then
		If this.GetChild("ag_id", ldw_ag)  = 1 then
			ll_r = ldw_ag.Find("mis_ag_id = " + string(ll_ag_id), 1, ldw_ag.rowcount())
			if ll_r > 0 then
				ls_state = nvl(ldw_ag.GetItemString(ll_r, "state"),   "0")
				if ls_state = '0'  then
					ls_info = "$$HEX22$$14043e0433043e0432043e04400420003d04350420003004320442043e044004380437043e04320430043d04$$ENDHEX$$."
				elseif ls_state = '2' then
					ls_info = "$$HEX16$$14043e0433043e0432043e044004200037043004320435044004480435043d04$$ENDHEX$$."
				elseif ls_state = '3' then
					ls_info = "$$HEX18$$14043e0433043e0432043e044004200040043004410442043e04400433043d0443044204$$ENDHEX$$."
				end if
			else
				ls_info = "$$HEX17$$14043e0433043e0432043e04400420003d04350420003d0430043904340435043d04$$ENDHEX$$"
			end if		
		end if
	else
		ls_info = "$$HEX16$$14043e0433043e0432043e04400420003d043504200037043004340430043d04$$ENDHEX$$."
	end if
	
	if ls_info <> "" then
		if Messagebox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", ls_info + "~r~r$$HEX21$$1f0440043e0434043e043b043604380442044c04200041043e044504400430043d0435043d0438043504$$ENDHEX$$?", Question!, YEsNo!) <> 1  then return -1
	end if
	
end if

li_com_pay_type_id = nvl(this.GEtItemDecimal(ll_row, "com_pay_type_id", Primary!, TRUE) , 1)
li_new_com_pay_type_id = nvl(this.GEtItemDecimal(ll_row, "com_pay_type_id", Primary!, FALSE) , 1)
ll_rep_id = this.GetItemDecimal(ll_row, "rep_id")



if li_com_pay_type_id <> li_new_com_pay_type_id  and (li_new_com_pay_type_id = 3 or li_com_pay_type_id = 3) THEN
	If MessageBox("$$HEX5$$1e044204470435044204$$ENDHEX$$", "$$HEX42$$1f043e043c0435043d044f0442044c042000420438043f0420003e043f043b04300442044b04200032043e04200032044104350445042000370430043f04380441044f04450420003e0442044704350442043004$$ENDHEX$$?", Question!, YesNo!) = 1  then
		if li_new_com_pay_type_id <> 3 then li_new_com_pay_type_id = 1
		update ais_commission set sale_accept = :li_new_com_pay_type_id
		from ais_commission where rep_id = :ll_rep_id
		using sqlca;
		
		if sqlca.sqlcode <> 0 then
			ls_error = sqlca.sqlerrtext
			sqlca.of_rollback()
			MessageBox("$$HEX6$$1e044804380431043a043004$$ENDHEX$$", ls_error)
			return  -1
		end if
	end if
end if
//$$HEX29$$1e0431043d043e0432043b044f0435043c0420003f0435044704300442044c042000430420003f043e0441044004350434043d0438043a043004$$ENDHEX$$
uf_set_stamp()	
	
return super::event pfc_update(ab_accepttext, ab_resetflag)
end event

event retrieveend;call super::retrieveend;datawindowchild ldw_audit
decimal ld_rep_id
long ll_row

//Sybase-558 PolusVl 07/10/2011
if rowcount > 0 Then 
	// SYBASE-4025 $$HEX12$$13043e043b043e0432043004470435043204300420000900$$ENDHEX$$
	//	of_fill_confirm(getItemNumber(1,"rep_id"))
	IF this.GetChild("confirm_date", ldw_audit) = 1 THEN
		ld_rep_id = this.object.rep_id[1]
		IF NVL(ld_rep_id, 0) > 0 THEN
			ldw_audit.SetTransObject(sqlca)
			IF ldw_audit.Retrieve(ld_rep_id) > 0 THEN
				ll_row = ldw_audit.Find("new_rep_state  = 'A' or new_rep_state  = 'X'", 1, ldw_audit.rowcount())
				IF ll_row > 0 THEN 
					 this.object.confirm_date[1] = ldw_audit.GetItemDatetime (ll_row, "log_date")
					 this.object.confirm_name[1] =  ldw_audit.GetItemString(ll_row, "login")
				END IF
			END IF
		END IF
	END IF
	uf_get_stamp()
end if	



end event

event itemchanged;call super::itemchanged;DataWindowChild ldwc
long 	ll_find
long 	ll_ag_id, ll_partner_dover_type
long 	ll_our_subj_id
int 	li_sign_elec
dec{0} ld_null

if row < 1 then return 

ib_need_save=true

choose case lower (dwo.name)
	case 'id_dover'	
		this.GetChild ('id_dover', ldwc)
		ll_find = ldwc.find ('id='+ data, 1, ldwc.rowcount())
		if ll_find > 0 then
			this.object.fix_poln[row] = ldwc.getitemdecimal( ll_find, 'fix_poln') 
			this.object.dover_id_state[row] =ldwc.getitemdecimal( ll_find, 'id_state') 
			this.object.dover_date_from[row] =ldwc.getitemdatetime( ll_find, 'date_from') 
			this.object.dover_date_to[row] =ldwc.getitemdatetime( ll_find, 'date_to') 
			this.object.dover_date_cancel[row] =ldwc.getitemdatetime( ll_find, 'date_cancel') 
			// SYBASE-16086 $$HEX53$$14043e044004300431043e0442043a04300420003f0440043e04460435043404430440044b042000330435043d0435044004300446043804380420003e0442044704350442043e04320420004104200043044704350442043e043c0420001c0427041404200020002000$$ENDHEX$$ABogachenkov 18.03.2025   
			this.Object.id_edover[row] = ldwc.getitemdecimal (ll_find, 'id_edover')
			
			// $$HEX83$$330430043b043e0447043a04430420001c042704140420003f0440043e0441044204300432043b044f0442044c04200042043e043b044c043a043e04200034043b044f0420004d043b0435043a04420440043e043d043d044b044504200030043a0442043e043204200038043b0438042000350441043b0438042000430420003f043004400442043d04350440043004200042043e043604350420001c042704140420002000$$ENDHEX$$19.05.2025 $$HEX27$$3f043e04200040043504370443043b044c0442043004420430043c0420004d043a0441043f043b044304300442043004460438043804$$ENDHEX$$
			li_sign_elec = this.object.sign_elec[row]
			ll_partner_dover_type = nvl (this.Object.partner_dover_type[row], 1)
			
			if (li_sign_elec = 1 or ll_partner_dover_type = 2) and not isNull (this.Object.id_edover[row]) then
				this.Object.dover_type[row] = 2		//$$HEX3$$1c0427041404$$ENDHEX$$
			else
				this.Object.dover_type[row] = 1		//$$HEX21$$310443043c04300436043d0430044f04200034043e0432043504400435043d043d043e04410442044c04$$ENDHEX$$
			end if
			
		else
			setNull (ld_null)
			this.Object.id_edover[row] = ld_null
			this.Object.dover_type[row] = ld_null
		end if	
		
	case 'partner_sign'
		// SYBASE-16086 $$HEX53$$14043e044004300431043e0442043a04300420003f0440043e04460435043404430440044b042000330435043d0435044004300446043804380420003e0442044704350442043e04320420004104200043044704350442043e043c0420001c0427041404200020002000$$ENDHEX$$ABogachenkov 18.03.2025 
		this.GetChild ('partner_sign', ldwc)
		ll_find = ldwc.getRow ()
		if ll_find > 0 and ll_find <= ldwc.rowCount () then
			this.Object.legate_id[row] = ldwc.getitemDecimal (ll_find, 'legate_id')
			this.Object.partner_dover_type[row] = ldwc.getitemNUmber (ll_find, 'dover_type')
			
			// $$HEX41$$350441043b043804200032044b043104400430043b04380420003f0440043504340441044204300432043804420435043b044f0420003f043004400442043d043504400430042000410420001c0427041404$$ENDHEX$$, $$HEX58$$3004200041043e042000410442043e0440043e043d044b04200013042004210420003e043d04200031043504370420001c0427041404200038043b0438042000330430043b043e0447043a04300420001c042704140420003d043504200043044104420430043d043e0432043b0435043d043004$$ENDHEX$$, 
			// $$HEX24$$42043e042000330430043b043e0447043a04430420001c042704140420003d0435042000410442043004320438043c04$$ENDHEX$$, $$HEX39$$3004200032044b043404300435043c04200041043e043e043104490435043d04380435042000410420003f0440043504340443043f04400435043604340435043d04380435043c04090020002000$$ENDHEX$$19.05.2025 $$HEX27$$3f043e04200040043504370443043b044c0442043004420430043c0420004d043a0441043f043b044304300442043004460438043804$$ENDHEX$$
			if this.Object.partner_dover_type[row] = 2 and not isNull (this.Object.id_dover[row]) then
				if isNull (this.Object.id_edover[row]) then
					MessageBox ('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX43$$230420003f043e0434043f043804410430043d0442043004200041043e042000410442043e0440043e043d044b04200013042004210420003e04420441044304420441044204320443043504420420001c0427041404$$ENDHEX$$', Exclamation!) 
					
				elseif nvl (this.Object.dover_type[row],1) <> 2 then
					MessageBox ('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX51$$230420003f043e0434043f043804410430043d0442043004200041043e042000410442043e0440043e043d044b04200013042004210420003d04350420003f0440043e0441044204300432043b0435043d0430042000330430043b043e0447043a0430042000$$ENDHEX$$"$$HEX3$$1c0427041404$$ENDHEX$$"', Exclamation!) 
				end if
			end if
		end if
		
	case 'ag_id'	
		ll_ag_id = this.GetItemNumber( 1, 'ag_id', Primary!, True)
		li_sign_elec = this.GetItemNumber( 1, 'sign_elec', Primary!, False)

		// $$HEX43$$14043b044f0420002d043b0435043a04420440043e043d043d043e0433043e04200010043a044204300420003c0435043d044f0442044c04200034043e0433043e0432043e04400420003d0435043b044c0437044f04$$ENDHEX$$!
		IF MessageBox("$$HEX15$$1a043004400442043e0447043a04300420003e0442044704350442043004$$ENDHEX$$.", "$$HEX49$$12044b04200041043e04310438044004300435044204350441044c0420003f043e043c0435043d044f0442044c0420003004330435043d04420441043a0438043904200034043e0433043e0432043e0440042000320420001e044204470435044204$$ENDHEX$$-$$HEX4$$30043a0442043504$$ENDHEX$$. $$HEX21$$12044b04200033043e0442043e0432044b0420004d0442043e0420004104340435043b04300442044c04$$ENDHEX$$?", Question!, YesNo!) = 2 THEN
			return 1
		end if
		
		//this.GetChild('ag_id' , ldwc)
		//ll_find = ldwc.find('ag_id='+data, 1 , ldwc.rowcount())
		if string(ll_ag_id) <> data and li_sign_elec = 1 then
			// $$HEX43$$14043b044f0420002d043b0435043a04420440043e043d043d043e0433043e04200010043a044204300420003c0435043d044f0442044c04200034043e0433043e0432043e04400420003d0435043b044c0437044f04$$ENDHEX$$!
			if SQLCA.LogId = "SerdyAn" or SQLCA.LogId = "EhktoIr" then
				MessageBox ( "$$HEX15$$1a043004400442043e0447043a04300420003e0442044704350442043004$$ENDHEX$$.", &
							"$$HEX50$$14043b044f0420002d043b0435043a04420440043e043d043d043e0433043e04200010043a04420430042000340440044304330438043c0420003c0435043d044f0442044c04200034043e0433043e0432043e04400420003d0435043b044c0437044f04$$ENDHEX$$! $$HEX12$$1d043e042000120430043c0420003c043e0436043d043e04$$ENDHEX$$!", Information!, OK!)
				//$$HEX9$$120430043c0420003c043e0436043d043e04$$ENDHEX$$
			else
				//$$HEX18$$100420003e044104420430043b044c043d044b043c0420003d0435043b044c0437044f04$$ENDHEX$$!
				MessageBox ( "$$HEX15$$1a043004400442043e0447043a04300420003e0442044704350442043004$$ENDHEX$$.", &
							"$$HEX43$$14043b044f0420002d043b0435043a04420440043e043d043d043e0433043e04200010043a044204300420003c0435043d044f0442044c04200034043e0433043e0432043e04400420003d0435043b044c0437044f04$$ENDHEX$$!", StopSign!, OK!)
				//$$HEX27$$1d04300434043e0420003204350440043d04430442044c04200041044204300440044b043904200034043e0433043e0432043e044004$$ENDHEX$$.
				this.SetItem(row,"ag_id", ll_ag_id)
				return 2
			end if
		end if
		
	case 'our_subj_id'	
		ll_our_subj_id = this.GetItemNumber( 1, 'our_subj_id', Primary!, True)
		li_sign_elec = this.GetItemNumber( 1, 'sign_elec', Primary!, False)
		//this.GetChild('ag_id' , ldwc)
		//ll_find = ldwc.find('ag_id='+data, 1 , ldwc.rowcount())
		if string(ll_our_subj_id) <> data and li_sign_elec = 1 then
			// $$HEX43$$14043b044f0420002d043b0435043a04420440043e043d043d043e0433043e04200010043a044204300420003c0435043d044f0442044c04200034043e0433043e0432043e04400420003d0435043b044c0437044f04$$ENDHEX$$!
			MessageBox ( "$$HEX15$$1a043004400442043e0447043a04300420003e0442044704350442043004$$ENDHEX$$.", &
						"$$HEX44$$14043b044f0420002d043b0435043a04420440043e043d043d043e0433043e04200010043a044204300420003c0435043d044f0442044c0420003a043e043c043f0430043d0438044e0420003d0435043b044c0437044f04$$ENDHEX$$!", StopSign!, OK!)
			//$$HEX27$$1d04300434043e0420003204350440043d04430442044c04200041044204300440044b043904200034043e0433043e0432043e044004$$ENDHEX$$.
			this.SetItem(row,"our_subj_id", ll_our_subj_id)
			return 2
		end if
		
	case else
		
end choose

end event

event pfc_populatedddw;call super::pfc_populatedddw;//<!-- SYBASE-9498 $$HEX46$$3f043e04340431043e04400420003f043e0434043f043804410430043d0442043e04320420003204200030043a0442044b04200041043e042000410442043e0440043e043d044b0420003f043004400442043d043504400430042000$$ENDHEX$$20-03-2023 Gronskiy
any la_rep_id
long ll_ret

dw_card.getchild(as_colname, adwc_obj)
adwc_obj.settransobject(sqlca)
this.inv_parmlinkage.of_getparmvalue( 'rep_id', la_rep_id)

sqlca.autocommit = true
ll_ret = adwc_obj.Retrieve(dec(la_rep_id))
sqlca.autocommit = false

return ll_ret
//-->
end event

event itemerror;call super::itemerror;LONG			ll_ag_id

ll_ag_id = this.GetItemNumber( 1, 'ag_id', Primary!, True)

IF lower(dwo.name) = 'ag_id' THEN
	SetText(STRING(ll_ag_id))
	return 1
end if
end event

type rb_direktor from radiobutton within w_middleman_report_card
integer x = 2743
integer y = 320
integer width = 969
integer height = 64
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = "$$HEX25$$14043504420430043b04380437043004460438044f0420003f043e04200034043804400435043a0442043e04400430043c04$$ENDHEX$$"
end type

event clicked;any la_id
decimal{0} ldec_id
long ll_row
if this.checked then
	//lds = create datastore
	dw_list.of_write_layout()
	dw_list.inv_parmlinkage.of_getparmvalue( "rep_id", la_id)
	cb_delete.enabled = false
	dw_list.DataObject = "d_osago_direktor_xls"
	dw_list.settransobject(sqlca)
	dw_list.of_read_layout()
	
	dw_list.post event ue_display()
	//ldec_id = dec(la_id)
	//messagebox('',string(ldec_id))
	//ll_row = dw_list.retrieve(ldec_id)
//	lds.getfullstate( lb)
//dw_1.setfullstate( lb)
//		dw_list.SetTransObject(sqlca)
//		
//	
//	dw_list.event ue_display()
//destroy lds
end if	
	
end event

type rb_detail_policy from radiobutton within w_middleman_report_card
integer x = 2725
integer y = 408
integer width = 969
integer height = 64
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = "$$HEX22$$14043504420430043b04380437043004460438044f0420003f043e0420003f043e043b043804410430043c04$$ENDHEX$$"
boolean checked = true
end type

event clicked;if this.checked then
	dw_list.of_write_layout()
	
	dw_list.DataObject = "d_osago_report_detail"
	cb_delete.enabled = true
	dw_list.SetTransObject(sqlca)
	
	dw_list.of_read_layout()
	dw_list.post event ue_display()
end if		
end event

type dw_audit from u_dw within w_middleman_report_card
event ue_closedw pbm_syscommand
boolean visible = false
integer x = 3502
integer y = 352
integer width = 110
integer height = 92
integer taborder = 80
boolean titlebar = true
string title = "$$HEX19$$1004430434043804420420003f043e04200034043e043a0443043c0435043d04420443042000$$ENDHEX$$CDP"
string dataobject = "d_cdp_audit"
boolean controlmenu = true
end type

event ue_closedw;If ( commandtype = 61536 ) Then
	This.Reset()
	This.Visible = False
End If	

If ( Message.WordParm = 61458 ) Then
	Message.Processed 		= True
	Message.ReturnValue 	= 0
End If

end event

event constructor;call super::constructor;SetTransObject( SQLCA )
SetRowFocusIndicator( Hand! )

of_SetSort(True)
inv_sort.of_SetColumnHeader(True)

end event

type dw_cdp_list from u_dw within w_middleman_report_card
event ue_close_dw pbm_syscommand
boolean visible = false
integer x = 3707
integer y = 360
integer width = 101
integer height = 84
integer taborder = 70
boolean titlebar = true
string title = "$$HEX29$$21043f04380441043e043a042000410441044b043b043e043a0420003d043004200034043e043a0443043c0435043d0442044b04200032042000$$ENDHEX$$CDP"
string dataobject = "ds_ws_cdp_list"
boolean controlmenu = true
boolean hscrollbar = true
boolean ib_isupdateable = false
end type

event ue_close_dw;If ( commandtype = 61536 ) Then
	This.Reset()
	This.Visible = False
End If	

If ( Message.WordParm = 61458 ) Then
	Message.Processed 		= True
	Message.ReturnValue 	= 0
End If

end event

event constructor;call super::constructor;SetRowFocusIndicator( Hand! )
end event

event doubleclicked;call super::doubleclicked;Inet 		li_inet_base
String		ls_url

If ( ( dwo.type = 'column' ) And ( row > 0 ) ) Then
	ls_url = this.getItemString( row, 'documentlink' )
	If ( ( Not ( IsNull( ls_url ) ) ) Or ( ls_url <> '' ) ) Then
		GetContextService( 'Internet', li_inet_base )
		li_inet_base.HyperlinkToURL( ls_url )
	End If	
End If	
end event

type cb_show_agr from u_cb within w_middleman_report_card
boolean visible = false
integer x = 2715
integer y = 2272
integer width = 293
integer height = 112
integer taborder = 120
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "       $$HEX2$$14042104$$ENDHEX$$"
end type

event clicked;call super::clicked;// SYBASE-17221  $$HEX29$$14043e044004300431043e0442043a043004200038043d044204350440044404350439044104300420003e0442044704350442043e0432042000$$ENDHEX$$($$HEX18$$3c043e044204380432043004460438043e043d043d044b043504200030043a0442044b04$$ENDHEX$$) ABogachenkov 21.07.2025
dec{0} ldec_repid

if dw_list.RowCount () < 1 or dw_list.DataObject <> 'd_motivact_detail' then return

ldec_repid = dw_card.object.rep_id[1]
	
openWithParm (w_motivact_add_agreement, string (ldec_repid))

end event

type gb_osago from groupbox within w_middleman_report_card
integer x = 2674
integer y = 224
integer width = 1143
integer height = 256
integer taborder = 60
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = "$$HEX16$$120438043404200034043504420430043b043804370430044604380438042000$$ENDHEX$$($$HEX5$$1e042104100413041e04$$ENDHEX$$+)"
end type

type dw_1 from u_dw within w_middleman_report_card
integer y = 1252
integer width = 4311
integer height = 1208
integer taborder = 20
string dataobject = "d_ais_report_card"
boolean vscrollbar = false
boolean border = false
boolean livescroll = false
end type

