HA$PBExportHeader$w_middleman_commission_b2b.srw
$PBExportComments$$$HEX42$$1e043a043d043e04200032044b0431043e044004300420003a043e043c0438044104410438043904200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$.
forward
global type w_middleman_commission_b2b from w_sheet
end type
type pb_ag_find from u_pb within w_middleman_commission_b2b
end type
type cbx_all_base from checkbox within w_middleman_commission_b2b
end type
type st_policy_filter from statictext within w_middleman_commission_b2b
end type
type ddlb_policy_filter from dropdownlistbox within w_middleman_commission_b2b
end type
type cb_sellers_report_auto from commandbutton within w_middleman_commission_b2b
end type
type cb_sellers_comm_auto from commandbutton within w_middleman_commission_b2b
end type
type st_2 from statictext within w_middleman_commission_b2b
end type
type cbx_ignore_original from checkbox within w_middleman_commission_b2b
end type
type cb_report_auto_cons from commandbutton within w_middleman_commission_b2b
end type
type st_1 from statictext within w_middleman_commission_b2b
end type
type cb_report_auto_agent from commandbutton within w_middleman_commission_b2b
end type
type cb_comm_auto from commandbutton within w_middleman_commission_b2b
end type
type p_11 from picture within w_middleman_commission_b2b
end type
type p_10 from picture within w_middleman_commission_b2b
end type
type p_9 from picture within w_middleman_commission_b2b
end type
type p_8 from picture within w_middleman_commission_b2b
end type
type p_7 from picture within w_middleman_commission_b2b
end type
type p_6 from picture within w_middleman_commission_b2b
end type
type p_5 from picture within w_middleman_commission_b2b
end type
type p_4 from picture within w_middleman_commission_b2b
end type
type p_3 from picture within w_middleman_commission_b2b
end type
type p_2 from picture within w_middleman_commission_b2b
end type
type p_1 from picture within w_middleman_commission_b2b
end type
type sle_mid_name from singlelineedit within w_middleman_commission_b2b
end type
type st_mid_name from statictext within w_middleman_commission_b2b
end type
type cb_import_act from u_cb within w_middleman_commission_b2b
end type
type cb_dep from u_cb within w_middleman_commission_b2b
end type
type cbx_full from checkbox within w_middleman_commission_b2b
end type
type cbx_ignore_date from checkbox within w_middleman_commission_b2b
end type
type cbx_ignore from checkbox within w_middleman_commission_b2b
end type
type cb_report from u_cb within w_middleman_commission_b2b
end type
type ddlb_state from dropdownlistbox within w_middleman_commission_b2b
end type
type cb_state from u_cb within w_middleman_commission_b2b
end type
type st_state from statictext within w_middleman_commission_b2b
end type
type cb_close from u_cb_cancel within w_middleman_commission_b2b
end type
type cb_filter from u_cb_applyfilter within w_middleman_commission_b2b
end type
type cb_save from u_cb_save within w_middleman_commission_b2b
end type
type cb_excel from u_cb within w_middleman_commission_b2b
end type
type cb_add from u_cb_add within w_middleman_commission_b2b
end type
type cb_delete from u_cb_delete within w_middleman_commission_b2b
end type
type dw_list from u_dw within w_middleman_commission_b2b
end type
type cb_select_all from u_cb within w_middleman_commission_b2b
end type
type cbx_null from checkbox within w_middleman_commission_b2b
end type
type gb_1 from groupbox within w_middleman_commission_b2b
end type
type gb_2 from groupbox within w_middleman_commission_b2b
end type
type cb_edit from u_cb_edit within w_middleman_commission_b2b
end type
type gb_3 from groupbox within w_middleman_commission_b2b
end type
type dw_insure_kind from u_dw within w_middleman_commission_b2b
end type
type dw_reception_area from u_dw within w_middleman_commission_b2b
end type
type dw_filter from u_dw within w_middleman_commission_b2b
end type
type st_datetest from statictext within w_middleman_commission_b2b
end type
end forward

global type w_middleman_commission_b2b from w_sheet
integer x = 214
integer y = 221
integer width = 5573
integer height = 2276
string title = "$$HEX26$$12043e0437043d0430043304400430043604340435043d043804350420003f043e0441044004350434043d0438043a043e043204$$ENDHEX$$"
boolean ib_disableclosequery = true
event ue_apply_rights ( )
event type integer ue_change_for_cb ( )
event type integer ue_find_ag_id ( integer ai_update,  boolean ab_wo_ag_only,  boolean ai_show_result )
event type long ue_find_ag_id_one ( long al_row,  integer ai_update,  boolean ab_wo_ag_only,  ref string as_msg )
pb_ag_find pb_ag_find
cbx_all_base cbx_all_base
st_policy_filter st_policy_filter
ddlb_policy_filter ddlb_policy_filter
cb_sellers_report_auto cb_sellers_report_auto
cb_sellers_comm_auto cb_sellers_comm_auto
st_2 st_2
cbx_ignore_original cbx_ignore_original
cb_report_auto_cons cb_report_auto_cons
st_1 st_1
cb_report_auto_agent cb_report_auto_agent
cb_comm_auto cb_comm_auto
p_11 p_11
p_10 p_10
p_9 p_9
p_8 p_8
p_7 p_7
p_6 p_6
p_5 p_5
p_4 p_4
p_3 p_3
p_2 p_2
p_1 p_1
sle_mid_name sle_mid_name
st_mid_name st_mid_name
cb_import_act cb_import_act
cb_dep cb_dep
cbx_full cbx_full
cbx_ignore_date cbx_ignore_date
cbx_ignore cbx_ignore
cb_report cb_report
ddlb_state ddlb_state
cb_state cb_state
st_state st_state
cb_close cb_close
cb_filter cb_filter
cb_save cb_save
cb_excel cb_excel
cb_add cb_add
cb_delete cb_delete
dw_list dw_list
cb_select_all cb_select_all
cbx_null cbx_null
gb_1 gb_1
gb_2 gb_2
cb_edit cb_edit
gb_3 gb_3
dw_insure_kind dw_insure_kind
dw_reception_area dw_reception_area
dw_filter dw_filter
st_datetest st_datetest
end type
global w_middleman_commission_b2b w_middleman_commission_b2b

type variables
boolean ib_view_mode   			// $$HEX17$$3f04400430043204300420003d04300420003f0440043e0441043c043e0442044004$$ENDHEX$$
boolean ib_edit_mode			// $$HEX23$$3f04400430043204300420003d043004200040043504340430043a044204380440043e04320430043d0438043504$$ENDHEX$$
boolean ib_delete_mode			// $$HEX17$$3f04400430043204300420003d04300420004304340430043b0435043d0438043504$$ENDHEX$$
boolean ib_edit_sum_mode		// $$HEX29$$3f04400430043204300420003d043004200040043504340430043a044204380440043e04320430043d04380435042000410443043c043c044b04$$ENDHEX$$
boolean ib_b2b_mode			// $$HEX6$$40043504360438043c042000$$ENDHEX$$"$$HEX7$$22041e041b042c041a041e042000$$ENDHEX$$B2B"
string 	is_id_filial        			// $$HEX18$$4104420440043e043a043004200041043e0434043504400436043004490430044f042000$$ENDHEX$$subj_id $$HEX33$$440438043b04380430043b043e04320420003f044004380420003c043d043e043604350441044204320435043d043d043e043c04200032044b0431043e0440043504$$ENDHEX$$
string 	is_id_department      // $$HEX18$$4104420440043e043a043004200041043e0434043504400436043004490430044f042000$$ENDHEX$$ais_dep_id $$HEX37$$3f043e043404400430043704340435043b043d043804390420003f044004380420003c043d043e043604350441044204320435043d043d043e043c04200032044b0431043e0440043504$$ENDHEX$$

string 	is_filter_agent 			// $$HEX42$$4104420440043e043a043004200041043e043404350440043604380442042000420435043a0443044904380439042000440438043b044c0442044004200034043b044f0420003004330435043d0442043e043204$$ENDHEX$$
string 	is_filter_null 			// $$HEX46$$4104420440043e043a043004200041043e043404350440043604380442042000420435043a0443044904380439042000440438043b044c044204400420003f043e043a0430043704300420003a043e043c0438044104410438043804$$ENDHEX$$
string 	is_filter_dep 				//$$HEX44$$4104420440043e043a043004200041043e0434043504400436043804420420003f043e043404400430043704340435043b0435043d0438044f04200034043b044f042000440438043b044c04420440043004460438043804$$ENDHEX$$
string		is_filter_wdateto = ''  // $$HEX50$$4104420440043e043a043004200041043e043404350440043604380442042000420438043f042000440438043b044c0442044004300446043804380420003f043e04200034043004420435042000430432043e043b044c043d0435043d0438044f042000$$ENDHEX$$($$HEX34$$42043e043b044c043a043e04200034043b044f0420003f0440043e0434043004320446043e04320420003804200041043e0442044004430434043d0438043a043e043204$$ENDHEX$$)
string   is_policy_filter=''	 	// $$HEX42$$41043e043404350440043604380442042000420435043a0443044904380439042000440438043b044c0442044004200034043b044f0420003f043e043a0430043704300420003f043e043b04380441043e043204$$ENDHEX$$
string   is_policy_filter_def ='$$HEX3$$120441043504$$ENDHEX$$'+ space (70) +'&&%' //'$$HEX17$$22043e043b044c043a043e04200030043a044204430430043b044c043d044b043504$$ENDHEX$$'+ space (50) +'&&flag_not_actual <= 0' // $$HEX38$$440438043b044c0442044004200034043b044f0420003f043e043a0430043704300420003f043e043b04380441043e04320420003f043e04200043043c043e043b04470430043d0438044e04$$ENDHEX$$

string		is_insure_kind


boolean	ib_wdateto_enable = false
int  ii_change_for_cb = 0 //SYBASE-19051 $$HEX20$$3f0440043e043204350440043a04300420003f043e04320442043e0440043d043e0433043e042000$$ENDHEX$$(>0) $$HEX10$$380437043c0435043d0435043d04380439042000$$ENDHEX$$
end variables

forward prototypes
public function integer uf_change_status_enabled (string as_status, long row)
public function integer uf_apply_rights ()
public function integer uf_generate_report ()
public function string get_find_value (string as_target, boolean ab_full)
public subroutine of_setlist_agent_type (string as_com_type)
public subroutine of_set_wdateto_enable (string as_agent_type)
public function string of_dwlist_filter_define ()
public subroutine of_set_filter_wdateto (string as_work_date_dn)
public subroutine of_set_insure_kind ()
public subroutine of_set_reception_area ()
public function integer uf_check_work_date (ref datastore ads_com)
public subroutine of_show_rowcount ()
public function integer uf_report_error (string s_error, boolean lb_autocommit)
public subroutine uf_report_show (long ll_count_original, long ll_rowcount_selected, string s_title)
public function integer uf_report ()
public function string of_get_describe_evaluate (datawindow dw, string snameobject, string snameproperty, long lrow)
public function integer uf_gen_old ()
public function integer uf_report_generate (long ll_group, long ll_spid, string ls_host_name, string ls_user_name, datetime ldt_generation_start, long ld_rep_id, long ll_count_original, long ll_rowcount_selected, boolean lb_autocommit, integer li_flag_external, string ls_cover_name_list, long ld_company_id, long ll_rowcount, long ll_selected, string ls_user_rep_number, n_ds ds_dataobr)
public function integer uf_report_get_cover_name_list (integer ll_group, ref string ls_cover_name_list, ref boolean lb_autocommit)
public function string uf_set_update_foundation (string as_old, string as_new, boolean ab_new_first)
end prototypes

event ue_apply_rights();boolean lb_ok, lb_admin

long	    ll_max

ib_view_mode   = TRUE 					// $$HEX17$$3f04400430043204300420003d04300420003f0440043e0441043c043e0442044004$$ENDHEX$$
ib_edit_mode = FALSE					// $$HEX23$$3f04400430043204300420003d043004200040043504340430043a044204380440043e04320430043d0438043504$$ENDHEX$$
ib_delete_mode = FALSE				// $$HEX17$$3f04400430043204300420003d04300420004304340430043b0435043d0438043504$$ENDHEX$$
ib_edit_sum_mode = FALSE			// $$HEX29$$3f04400430043204300420003d043004200040043504340430043a044204380440043e04320430043d04380435042000410443043c043c044b04$$ENDHEX$$
ib_b2b_mode	 = FALSE					// $$HEX6$$40043504360438043c042000$$ENDHEX$$"$$HEX7$$22041e041b042c041a041e042000$$ENDHEX$$B2B"


ll_max = gds_user_rights.rowcount()
if ll_max <= 0 then ll_max = 1

lb_admin = (gds_user_rights.Find("item_code='ADMIN' and det_code = 'admin'", 1, ll_max) > 0 )

IF gds_user_rights.Find("item_code='DATA' and det_code = 'com_type' and (det_value = 'COM' or det_value = '%')", 1, ll_max) > 0 THEN

	ib_edit_mode = (gds_user_rights.Find("item_code='COM' and (det_code  =  'edit' or det_code = 'full')", 1, ll_max) > 0 )
	ib_edit_mode = (ib_edit_mode or lb_admin)
	
	ib_view_mode = (NOT ib_edit_mode)
	
	ib_delete_mode = (gds_user_rights.Find("item_code='COM' and (det_code  =  'delete' or det_code = 'full')", 1, ll_max) > 0 )
	ib_delete_mode = (ib_delete_mode or lb_admin)
	
	ib_edit_sum_mode = (gds_user_rights.Find("item_code='COM' and (det_code  =  'edit_sum' or det_code = 'full')", 1, ll_max) > 0 )
	ib_edit_sum_mode = (ib_edit_sum_mode or lb_admin)

END IF


// B2B
ib_b2b_mode= (gds_user_rights.Find("item_code='DATA' and det_code = 'b2b' and det_value = 'Y'", 1, ll_max) > 0  and & 
					  gds_user_rights.Find("item_code='DATA' and det_code = 'b2b' and det_value <> 'Y'", 1, ll_max) <= 0)
IF 	ib_b2b_mode THEN
	dw_filter.SetItem(1, "b2b", "YES")
	dw_filter.Modify("com_type.Protect=1 exclude_system.Protect=1 b2b.Protect=1 system.protect=1 flag_official.Protect=1")
	cbx_ignore.enabled = FALSE
	cbx_ignore_date.enabled = FALSE
	
elseif dw_filter.GEtItemDecimal(1, "company_id") = 1 then
	dw_filter.SetItem(1, "b2b", "NO")
ELSE
	dw_filter.SetItem(1, "b2b", "%")
END IF


// $$HEX3$$1a043e043b04$$ENDHEX$$-$$HEX16$$32043e0420004004300437043d044b0445042000410438044104420435043c04$$ENDHEX$$
gds_user_rights.SetFilter("item_code = 'DATA' and det_code = 'system' and checked = 1")
gds_user_rights.Filter()
IF gds_user_rights.rowcount()  = 1 THEN
	if nvl(gds_user_rights.GEtItemString(1, "det_value"), '%') <> "%"  then
		dw_filter.SetItem(1, "system", gds_user_rights.GEtItemString(1, "det_value"))
		dw_filter.Modify("system.protect=1")
	end if
END IF
					  
// $$HEX3$$1a043e043b04$$ENDHEX$$-$$HEX27$$32043e0420004004300437043d044b0445042000420438043f043e04320420003f043e0441044004350434043d0438043a043e043204$$ENDHEX$$
gds_user_rights.SetFilter("item_code = 'DATA' and det_code = 'entity_type_id' and checked = 1")
gds_user_rights.Filter()
IF gds_user_rights.rowcount()  = 1 THEN
	if nvl(gds_user_rights.GEtItemString(1, "det_value"), '%') <> "%"  then
		dw_filter.SetItem(1, "com_type", gds_user_rights.GEtItemString(1, "det_value"))
		dw_filter.Modify("com_type.protect=1")
	end if
END IF


ddlb_state.Enabled = (ib_edit_mode )
cb_state.Enabled = (ib_edit_mode )
cb_edit.Enabled = (ib_edit_sum_mode )
cb_save.Enabled = (ib_edit_mode)



// $$HEX19$$240438043b044c044204400420003f043e04200043043c043e043b04470430043d0438044e04$$ENDHEX$$
gds_user_rights.SetFilter("checked = 1")
gds_user_rights.Filter()


end event

event type integer ue_change_for_cb();//SYBASE-19051 $$HEX15$$1f0440043e043204350440043a0430042000260411042000200424042000$$ENDHEX$$2026 04.2026 20260317 Gronskiy
int li_res = 0

If gnv_app.ib_change_for_cb Then li_res = 1
If li_res = 0 Then return li_res

If ii_change_for_cb = 0 Then //$$HEX20$$1f043504400432044b043904200032044b0437043e043204200041043e0431044b04420438044f04$$ENDHEX$$
ii_change_for_cb++
li_res = 1 
dw_filter.dataobject = "d_mid_com_filter_cb"
dw_filter.settransobject(sqlca)

//$$HEX17$$220438043f0420001a04120420000900090009000900090009000900090009000900$$ENDHEX$$- footer
//$$HEX22$$1f043e043404400430043704340435043b0435043d0438043504200009000900090009000900090009000900$$ENDHEX$$- footer
//$$HEX17$$1a0430043d0430043b04200009000900090009000900090009000900090009000900$$ENDHEX$$- footer
//$$HEX3$$470435043a04$$ENDHEX$$-$$HEX5$$31043e043a0441042000$$ENDHEX$$"$$HEX3$$21043f044004$$ENDHEX$$.$$HEX2$$11044004$$ENDHEX$$." 						- footer
//$$HEX6$$210440043e043a0420004404$$ENDHEX$$-$$HEX1$$4f04$$ENDHEX$$.$$HEX3$$3e0442044704$$ENDHEX$$. 								- footer
//$$HEX3$$470435043a04$$ENDHEX$$-$$HEX5$$31043e043a0441042000$$ENDHEX$$"$$HEX11$$1e04340438043d04200041043f04380441043e043a04$$ENDHEX$$"
//cbx_full.visible = false
//$$HEX3$$470435043a04$$ENDHEX$$-$$HEX5$$31043e043a0441042000$$ENDHEX$$"$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$"
gb_1.visible = false
cbx_ignore_original.visible = false
//$$HEX20$$1f043e0441044004350434043d0438043a0420002000090009000900090009000900090009000900$$ENDHEX$$- footer
//$$HEX7$$400430043704340435043b042000$$ENDHEX$$"$$HEX25$$18043d0434043804320438043404430430043b044c043d0430044f04200044043e0440043c043004200030043a0442043004$$ENDHEX$$" 	- footer

//$$HEX3$$470435043a04$$ENDHEX$$-$$HEX5$$31043e043a0441042000$$ENDHEX$$"$$HEX15$$31043504370420003f0440043e043204350440043a043804200030043304$$ENDHEX$$. $$HEX8$$34043e0433043e0432043e0440043004$$ENDHEX$$
cbx_ignore.visible = false
//$$HEX3$$470435043a04$$ENDHEX$$-$$HEX5$$31043e043a0441042000$$ENDHEX$$"$$HEX29$$31043504370420003f0440043e043204350440043a04380420003404300442044b042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$"
cbx_ignore_date.visible = false
//$$HEX3$$470435043a04$$ENDHEX$$-$$HEX5$$31043e043a0441042000$$ENDHEX$$"$$HEX19$$42043e043b044c043a043e0420003d0435043d0443043b04350432044b04350420001a041204$$ENDHEX$$"
cbx_null.visible = false

//$$HEX13$$1f043e043404400430043704340435043b0435043d0438043504$$ENDHEX$$
cb_dep.visible = false
p_2.visible = false

//$$HEX30$$1d04300420003e0441043d043e04320430043d043804380420003a0430044004420438043d043a043804200032042000370430043404300447043504$$ENDHEX$$
st_mid_name.visible = false
sle_mid_name.visible = false

//$$HEX6$$1004330435043d0442044b04$$ENDHEX$$, $$HEX12$$3a043e043d04410443043b044c04420430043d0442044b04$$ENDHEX$$
//$$HEX9$$1f0440043e0434043004320446044b042000$$ENDHEX$$(2 $$HEX2$$48044204$$ENDHEX$$.)
//$$HEX6$$1004330435043d0442044b04$$ENDHEX$$
//$$HEX12$$1a043e043d04410443043b044c04420430043d0442044b04$$ENDHEX$$
gb_3.visible = false
st_2.visible = false
cb_comm_auto.visible = false
cb_sellers_comm_auto.visible = false
st_1.visible = false
cb_report_auto_agent.visible = false
cb_report_auto_cons.visible = false
cb_sellers_report_auto.visible = false

//
st_policy_filter.y = 120
ddlb_policy_filter.y = 180
ddlb_policy_filter.x = st_policy_filter.x
cbx_full.x = st_policy_filter.x
cb_report.x += -600
p_3.x += -600
cb_import_act.x += -600
p_4.x += -600
gb_2.width +=-600

this.width += -1000
cb_save.x += 1000
p_10.x += 1000
cb_close.x += 1000
p_11.x += 1000

//$$HEX6$$120420004404300439043b04$$ENDHEX$$
cb_excel.visible = false
p_5.visible = false
cb_delete.x = cb_edit.x 
p_7.x = p_6.x
cb_edit.x = cb_excel.x 
p_6.x = p_5.x
End If

//$$HEX13$$1f043e043404400430043704340435043b0435043d0438043504$$ENDHEX$$
dw_list.object.dep_full_name.visible = false
dw_list.object.dep_full_name_t.visible = false
//$$HEX12$$1a0430043d0430043b0420003f0440043e04340430043604$$ENDHEX$$
dw_list.object.recep_name.visible = false
dw_list.object.recep_name_t.visible = false
//$$HEX12$$140430044204300420004004350435044104420440043004$$ENDHEX$$
dw_list.object.reestr_date.visible = false
dw_list.object.reestr_date_t.visible = false
//$$HEX12$$1a0442043e0420003f044004380432044f04370430043b04$$ENDHEX$$
dw_list.object.link_user.visible = false
dw_list.object.link_user_t.visible = false
//$$HEX13$$140430044204300420003f044004380432044f0437043a043804$$ENDHEX$$
dw_list.object.link_datetime.visible = false
dw_list.object.link_datetime_t.visible = false
//$$HEX7$$1d043e043c043504400420003f04$$ENDHEX$$/$$HEX9$$3f0420003f043b0430044204350436043004$$ENDHEX$$
dw_list.object.paym_info.visible = false
dw_list.object.paym_info_t.visible = false
//$$HEX18$$1d04300437043d043004470435043d043804350420003f043b0430044204350436043004$$ENDHEX$$
dw_list.object.purpose.visible = false
dw_list.object.purpose_t.visible = false
//$$HEX11$$1c0443043b044c044204380434044004300439043204$$ENDHEX$$
dw_list.object.comp_multidrive.visible = false
dw_list.object.comp_multidrive_t.visible = false
//ID $$HEX12$$3f043b043004420435043604300420003204200021041204$$ENDHEX$$
dw_list.object.payment_id.visible = false
dw_list.object.payment_id_t.visible = false
//$$HEX10$$1f043b043004420435043b044c04490438043a04$$ENDHEX$$
dw_list.object.who_payed.visible = false
dw_list.object.who_payed_t.visible = false
//$$HEX14$$21044204300442044304410420001a04120420003204200016041804$$ENDHEX$$
dw_list.object.state_reversat.visible = false
dw_list.object.state_reversat_t.visible = false
//ID $$HEX17$$3f043b0430044204350436043004200032042000410438044104420435043c043504$$ENDHEX$$
dw_list.object.coll_id.visible = false
dw_list.object.coll_id_t.visible = false
//$$HEX8$$1004320442043e04200032043a043b04$$ENDHEX$$. $$HEX7$$320420003e044204470435044204$$ENDHEX$$
dw_list.object.upderwriter_accept.visible = false
dw_list.object.upderwriter_accept_t.visible = false
//$$HEX7$$220438043f0420001a0412042000$$ENDHEX$$($$HEX4$$20043e043b044c04$$ENDHEX$$)
dw_list.object.mode.visible = false
dw_list.object.mode_t.visible = false
//$$HEX13$$21044204300442044304410420003e0442044704350442043004$$ENDHEX$$
dw_list.object.rep_state.visible = false
dw_list.object.rep_state_t.visible = false
//$$HEX6$$1e0442044704350442042000$$ENDHEX$$($$HEX22$$34043204300420003e04340438043d0430043a043e0432044b0439042000410442043e043b04310446043004$$ENDHEX$$, $$HEX17$$3d04300434043e0420004104420430043204380442044c0420003e04340438043d04$$ENDHEX$$) = rep_number
dw_list.object.report_name.visible = false 
dw_list.object.report_name_t.visible = false
//$$HEX14$$210443043c043c04300420003f043b04300442043504360430042000$$ENDHEX$$($$HEX22$$34043204300420003e04340438043d0430043a043e0432044b0439042000410442043e043b04310446043004$$ENDHEX$$, $$HEX17$$3d04300434043e0420004104420430043204380442044c0420003e04340438043d04$$ENDHEX$$) = pp_sum_rur
dw_list.object.pp_sum.visible = false 
dw_list.object.pp_sum_t.visible = false
//$$HEX14$$120430043b044e044204300420003f043b0430044204350436043004$$ENDHEX$$
dw_list.object.pp_currency.visible = false 
dw_list.object.pp_currency_t.visible = false


If dw_list.dataobject = 'd_broker_commission_list'  Then
	//$$HEX9$$210440043e043a04200044043e0440043c04$$ENDHEX$$. $$HEX6$$3e0442044704350442043004$$ENDHEX$$
	dw_list.object.generation_point.visible = false
	dw_list.object.generation_point_t.visible = false
	//$$HEX11$$1304400443043f043f04380440043e0432043a043004$$ENDHEX$$
	dw_list.object.group_num.visible = false
	dw_list.object.group_num_t.visible = false
End If	

//$$HEX18$$170430043304400443043704380442044c0420003804370420004404300439043b043004$$ENDHEX$$
cb_import_act.visible = false
p_4.visible = false

end event

event type integer ue_find_ag_id(integer ai_update, boolean ab_wo_ag_only, boolean ai_show_result);// SYBASE-19995  ABogachenkov 28.09.2026  $$HEX25$$180441043f044004300432043b0435043d043804350420003a043e043c043804410441043804390420003104350437042000$$ENDHEX$$AG_ID
//   ai_update - $$HEX16$$3f043004400430043c04350442044004200034043b044f04200025041f042000$$ENDHEX$$usp_refind_ag_id_commission:
//           1 - $$HEX38$$3e043f0440043504340435043b04380442044c04200010041404200034043b044f0420003a043e043c04380441044104380438042000380420003e0431043d043e043204380442044c042000$$ENDHEX$$ag_id $$HEX17$$34043b044f0420003a043e043c043804410441043804380420003204200011041404$$ENDHEX$$
//           0 - $$HEX20$$42043e043b044c043a043e0420003e043f0440043504340435043b04380442044c04200010041404$$ENDHEX$$
// 
long   ll_row, ll_cnt=0, ll_rc
dec{0} ld_com_id
string ls_log='', ls_info, ls_old_ag_id

str_array_str  lsts_info

ll_row = dw_list.GetSelectedRow (0)
if ll_row <= 0 then 
	if ai_show_result then messageBox ('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX28$$1d043504200032044b043104400430043d043e0420003d04380420003e0434043d043e04390420003a043e043c0438044104410438043804$$ENDHEX$$.', Exclamation!)
	return 0
end if

SetPointer (HourGlass!)

sqlca.of_setAutocommit ()

DO WHILE (ll_row > 0)
	
	// ue_find_ag_id_one (ll_row, /*integer ai_update*/, /*boolean ab_wo_ag_only*/, /*ref string as_msg */)	
	//   ai_update - $$HEX16$$3f043004400430043c04350442044004200034043b044f04200025041f042000$$ENDHEX$$usp_refind_ag_id_commission:
	//           1 - $$HEX38$$3e043f0440043504340435043b04380442044c04200010041404200034043b044f0420003a043e043c04380441044104380438042000380420003e0431043d043e043204380442044c042000$$ENDHEX$$ag_id $$HEX17$$34043b044f0420003a043e043c043804410441043804380420003204200011041404$$ENDHEX$$
	//           0 - $$HEX20$$42043e043b044c043a043e0420003e043f0440043504340435043b04380442044c04200010041404$$ENDHEX$$
	//   ab_wo_ag_only = true - $$HEX13$$3e043f0440043504340435043b044f0442044c04200010041404$$ENDHEX$$, $$HEX27$$42043e043b044c043a043e042000350441043b04380420003e043d0420003d04350420003e043f0440043504340435043b0435043d04$$ENDHEX$$. 
	//                 $$HEX5$$150441043b0438042000$$ENDHEX$$ai_update = 1, $$HEX10$$42043e0420003204410435043304340430042000$$ENDHEX$$ab_wo_ag_only = true
	//   $$HEX9$$12043e043704400430044904300435044204$$ENDHEX$$:              
	//      1 - $$HEX9$$1004140420003d0430043904340435043d04$$ENDHEX$$, mis_ag_id $$HEX13$$320420003f043504400435043c0435043d043d043e0439042000$$ENDHEX$$ls_info
	//      0 - $$HEX9$$1d043504200037043004340430043d042000$$ENDHEX$$com_id, $$HEX18$$1d04350420003a043e043c0438044104410438044f0420003004330435043d0442043004$$ENDHEX$$/$$HEX8$$310440043e043a043504400430042000$$ENDHEX$$($$HEX9$$3d04350420003e044804380431043a043004$$ENDHEX$$)
	//     -1 - $$HEX12$$1004140420003d04350420003d0430043904340435043d04$$ENDHEX$$, $$HEX21$$3f0440043804470438043d0430042000320420003f043504400435043c0435043d043d043e0439042000$$ENDHEX$$ls_info
	//     -2 - com_id $$HEX14$$3d04350420003d0430043904340435043d0420003204200011041404$$ENDHEX$$
	//     -3 - $$HEX10$$1e044804380431043a0438042000110414042000$$ENDHEX$$(exec $$HEX4$$38043b0438042000$$ENDHEX$$Update ais_commission)
	
	ll_rc = this.event ue_find_ag_id_one (ll_row, ai_update, ab_wo_ag_only, ls_info)
	
	if ll_rc = 1 then ll_cnt ++
		
	if ai_show_result then
		ls_old_ag_id = nvl (string (dw_list.object.ag_id[ll_row]), 'null')
		
		ls_log += string (dw_list.object.com_id[ll_row]) + char(9) + ls_old_ag_id + char(9) + trim (ls_info) + char(13) + char(10)
		//ls_log += string (ld_com_id) + char(9) + trim (ls_info) + char(13) + char(10)
	end if
	
	ll_row = dw_list.GetSelectedRow (ll_row)
LOOP

sqlca.of_restoreAutocommit ()

if ai_show_result then
	lsts_info.info = 'SyntaxFromSQL'
//	lsts_info.arg[1] = "select [Com Id] = '1234567890', [MIS_AG_ID $$HEX23$$38043b043804200041043e043e043104490435043d043804350420003e04310420003e044804380431043a043504$$ENDHEX$$] = replicate (' ', 512)"
	lsts_info.arg[1] = "select [Com Id] = '1234567890', [$$HEX9$$1804410445043e0434043d044b0439042000$$ENDHEX$$AG_ID] = '1234567890', [MIS_AG_ID $$HEX23$$38043b043804200041043e043e043104490435043d043804350420003e04310420003e044804380431043a043504$$ENDHEX$$] = replicate (' ', 512)"
	lsts_info.arg[2] = "style(type=grid) "
	lsts_info.arg[3] = '$$HEX38$$20043504370443043b044c044204300442044b0420003e043f0440043504340435043b0435043d0438044f04200010041404200034043b044f0420003a043e043c0438044104410438043904$$ENDHEX$$'+ '#w3500#h1528' // $$HEX24$$3704300433043e043b043e0432043e043a042000380420004004300437043c04350440044b0420003e043a043d043004$$ENDHEX$$
	lsts_info.arg[4] = ls_log
	lsts_info.arg[5] = 'header0'   // $$HEX31$$32044b044004300432043d043804320430043d043804350420003704300433043e043b043e0432043a043e04320420003a043e043b043e043d043e043a04$$ENDHEX$$: 0 $$HEX2$$13202000$$ENDHEX$$Left, 1 $$HEX2$$13202000$$ENDHEX$$Right, 2 $$HEX2$$13202000$$ENDHEX$$Center
	
	openWithParm (w_show_load_motivact_info, lsts_info)
end if

return ll_cnt

end event

event type long ue_find_ag_id_one(long al_row, integer ai_update, boolean ab_wo_ag_only, ref string as_msg);// SYBASE-19995  ABogachenkov 30.09.2026  $$HEX25$$180441043f044004300432043b0435043d043804350420003a043e043c043804410441043804390420003104350437042000$$ENDHEX$$AG_ID
// 
//   ai_update - $$HEX16$$3f043004400430043c04350442044004200034043b044f04200025041f042000$$ENDHEX$$usp_refind_ag_id_commission:
//           1 - $$HEX38$$3e043f0440043504340435043b04380442044c04200010041404200034043b044f0420003a043e043c04380441044104380438042000380420003e0431043d043e043204380442044c042000$$ENDHEX$$ag_id $$HEX17$$34043b044f0420003a043e043c043804410441043804380420003204200011041404$$ENDHEX$$
//           0 - $$HEX20$$42043e043b044c043a043e0420003e043f0440043504340435043b04380442044c04200010041404$$ENDHEX$$
//   ab_wo_ag_only = true - $$HEX13$$3e043f0440043504340435043b044f0442044c04200010041404$$ENDHEX$$, $$HEX27$$42043e043b044c043a043e042000350441043b04380420003e043d0420003d04350420003e043f0440043504340435043b0435043d04$$ENDHEX$$. $$HEX5$$150441043b0438042000$$ENDHEX$$ai_update = 1, $$HEX10$$42043e0420003204410435043304340430042000$$ENDHEX$$ab_wo_ag_only = true
//                 
//   !!!!!!    $$HEX10$$420440043504310443043504420441044f042000$$ENDHEX$$sqlca.autocommit = true $$HEX14$$34043b044f0420004004300431043e0442044b04200025041f042000$$ENDHEX$$usp_refind_ag_id_commission

long   ll_rc
dec{0} ld_com_id
string ls_info='', ls_updf='???'

if ai_update = 1 then ab_wo_ag_only = true

if dw_list.object.com_type[al_row] <> 'A' and dw_list.object.com_type[al_row] <> 'B' then
	as_msg = '$$HEX18$$1d04350420003a043e043c0438044104410438044f0420003004330435043d0442043004$$ENDHEX$$/$$HEX7$$310440043e043a04350440043004$$ENDHEX$$.'
	return 0
end if
if ab_wo_ag_only and not isNull (dw_list.object.ag_id[al_row]) then
	as_msg = '$$HEX16$$10041404200043043604350420003e043f0440043504340435043b0435043d04$$ENDHEX$$.'
	return 0
end if

ld_com_id = dw_list.object.com_id[al_row]
ls_info = space (512)

// $$HEX12$$3e043f0440043504340435043b0438043c04200010041404$$ENDHEX$$
ll_rc = sqlca.usp_refind_ag_id_commission (ld_com_id, ai_update, ls_info)
	// $$HEX10$$12043e0437043204400430044904300435044204$$ENDHEX$$: 
	//      1 - $$HEX9$$1004140420003d0430043904340435043d04$$ENDHEX$$, mis_ag_id $$HEX13$$320420003f043504400435043c0435043d043d043e0439042000$$ENDHEX$$ls_info (@err_msg)
	//      0 - $$HEX9$$1d043504200037043004340430043d042000$$ENDHEX$$com_id, $$HEX18$$1d04350420003a043e043c0438044104410438044f0420003004330435043d0442043004$$ENDHEX$$/$$HEX8$$310440043e043a043504400430042000$$ENDHEX$$($$HEX9$$3d04350420003e044804380431043a043004$$ENDHEX$$)
	//     -1 - $$HEX12$$1004140420003d04350420003d0430043904340435043d04$$ENDHEX$$, $$HEX21$$3f0440043804470438043d0430042000320420003f043504400435043c0435043d043d043e0439042000$$ENDHEX$$ls_info (@err_msg)
	//     -2 - com_id $$HEX14$$3d04350420003d0430043904340435043d0420003204200011041404$$ENDHEX$$
	//     -3 - $$HEX10$$1e044804380431043a0438042000110414042000$$ENDHEX$$(exec $$HEX4$$38043b0438042000$$ENDHEX$$Update ais_commission)

if SQLCA.sqlcode <> 0 then
	ll_rc = -3
	ls_info = "$$HEX10$$1e044804380431043a0430042000110414042000$$ENDHEX$$usp_refind_ag_id_commission: "+ sqlca.sqlerrtext
end if
if ll_rc = 1 and ai_update = 1 then
	// $$HEX27$$3e0431043d043e04320438043c04200038043d044404430420003f043e0420001004140420003204200041043f04380441043a043504$$ENDHEX$$, $$HEX17$$3204200011041404200043043604350420003e0431043d043e04320438043b043804$$ENDHEX$$
	// $$HEX19$$41044204300442044304410420001004140420003204200041043f04380441043a0435042000$$ENDHEX$$state_ag $$HEX15$$3f043e043a04300420003d0435042000420440043e043304300435043c04$$ENDHEX$$
	
	dw_list.object.ag_id[al_row] = dec (trim (ls_info))
	//dw_list.SetItemStatus (al_row, "ag_id", Primary!, NotModified!)		// $$HEX8$$3f043e043b04350420003d0435042000$$ENDHEX$$Updatable
	
	if dw_list.object.state[al_row] = 'N' then
		// $$HEX24$$150441043b04380420001004140420003d0430043904340435043d042000380420004104420430044204430441042000$$ENDHEX$$'N', update_foundation $$HEX16$$3c043e0433043b043e0420003e0431043d0443043b04380442044c0441044f04$$ENDHEX$$. $$HEX13$$12043e0437044c043c0435043c04200038043704200011041404$$ENDHEX$$
		select update_foundation into :ls_updf from ais_commission where com_id = :ld_com_id ;
		
		if sqlca.sqlcode <> 0 then
			MessageBox ("$$HEX9$$1e044804380431043a043004200011041404$$ENDHEX$$", "$$HEX17$$1e044804380431043a04300420003f043e043b044304470435043d0438044f042000$$ENDHEX$$update_foundation $$HEX4$$34043b044f042000$$ENDHEX$$com_id = " + string (ld_com_id) + &
							": ~n" + sqlca.sqlerrtext)	
		else
			if trim (nvl (ls_updf,'')) = '' then
				dw_list.object.update_foundation[al_row] = ls_updf
				dw_list.SetItemStatus (al_row, "update_foundation", Primary!, NotModified!)
			end if
		end if
	end if
end if

as_msg = trim (ls_info)
return ll_rc


end event

public function integer uf_change_status_enabled (string as_status, long row);//========================================================
// $$HEX50$$240443043d043a04460438044f0420003f0440043e043204350440044f0435044204200032043e0437043c043e0436043d043e04410442044c04200032044b0441044204300432043b0435043d0438044f04200041044204300442044304410430042000$$ENDHEX$$"$$HEX7$$1f04400438043d044f0442043e04$$ENDHEX$$/$$HEX8$$2304340435044004360430043d043e04$$ENDHEX$$"
// $$HEX52$$1204200041043b044304470430043504200032043e0437043c043e0436043d043e04410442043804200032044b0441044204300432043b0435043d0438044f0420004104420430044204430441043004200032043e04370432044004300449043004350442042000$$ENDHEX$$1 $$HEX2$$38042000$$ENDHEX$$-1 $$HEX18$$320420003f0440043e044204380432043d043e043c04200041043b044304470430043504$$ENDHEX$$
//========================================================
integer	li_res
string		ls_com_type, ls_date_begin, ls_date, ls_state
decimal	ld_ag_id, ld_com_id
datetime	ld_paym_date
decimal 	ld_upd_com_sum
string		ls_system,		&
				ls_log_id
decimal		ld_correct_com_id

li_res = 1

//if row > 0 and (as_status = 'R' or as_status = 'B'  or as_status = 'W') then
if row > 0 and (as_status = 'R' or as_status = 'B'   ) then
	MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX51$$1f0435044004350432043e043404200032042000340430043d043d044b043904200041044204300442044304410420003d043504200040043004370440043504480435043d042000320420004004430447043d043e043c04200040043504360438043c043504$$ENDHEX$$")
	return -1
end if

ld_upd_com_sum	   = dw_list.GetItemDecimal(row, "upd_com_sum")
ls_system			= dw_list.GetItemstring(row, "system")
ld_correct_com_id = nvl(dw_list.GetItemDecimal(row, "correct_com_id"),0)
//ls_log_id			= UPPER(sqlca.logid)


//IF (UPPER(sqlca.logid) <> 'EHKTOIR' AND UPPER(sqlca.logid) <> 'KORYAYU' ) AND ld_upd_com_sum<0 AND UPPER(ls_system)='AVT' THEN
//SUPRT-10540 06-09-2024 Gurin - 	$$HEX19$$34043e043104300432043b0435043d044b0420003204200041043f04380441043e043a042000$$ENDHEX$$BogdaAl1 $$HEX2$$38042000$$ENDHEX$$MargiAl BOGDAL1 MARGIAL
IF ( UPPER(sqlca.logid) <> 'BOGDAL1' AND UPPER(sqlca.logid) <> 'MARGIAL' AND  UPPER(sqlca.logid) <> 'EHKTOIR' AND UPPER(sqlca.logid) <> 'KORYAYU' AND UPPER(sqlca.logid) <> 'VOROBOL' AND UPPER(sqlca.logid) <> 'SHUSTNA' AND UPPER(sqlca.logid) <> 'KUTYREK' AND UPPER(sqlca.logid) <> 'SERDYAN' AND UPPER(sqlca.logid) <> 'IBOGAKOV' AND UPPER(sqlca.logid) <> 'KHLEBKS' AND UPPER(sqlca.logid) <> 'DAVYDYU1') AND ld_upd_com_sum<0 AND UPPER(ls_system)='AVT' THEN  // $$HEX23$$22041e041b042c041a041e04200014041b042f0420002204150421042204180420041e04120410041d0418042f04$$ENDHEX$$
//IF (ls_log_id <> 'BOGDAL1' AND <> 'MARGIAL' AND ls_log_id <> 'EHKTOIR' AND ls_log_id <> 'EHKTOIR' AND ls_log_id <> 'KORYAYU' AND ls_log_id <> 'VOROBOL' AND ls_log_id <> 'SHUSTNA' AND ls_log_id <> 'KUTYREK' AND ls_log_id <> 'SERDYAN' AND ls_log_id <> 'IBOGAKOV' AND ls_log_id <> 'KHLEBKS' ) AND ld_upd_com_sum<0 AND UPPER(ls_system)='AVT' THEN  // $$HEX23$$22041e041b042c041a041e04200014041b042f0420002204150421042204180420041e04120410041d0418042f04$$ENDHEX$$
	MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX37$$2304200032043004410420003d043504420420003f0440043004320420003d043004200032044b043f043e043b043d0435043d043804350420003e043f04350440043004460438043804$$ENDHEX$$")
	return -1
END IF 

//IF  (UPPER(sqlca.logid) <> 'EHKTOIR' AND UPPER(sqlca.logid) <> 'KORYAYU' ) AND ld_upd_com_sum<0 AND ld_correct_com_id>0  THEN
//SUPRT-10540 06-09-2024 Gurin - 	$$HEX19$$34043e043104300432043b0435043d044b0420003204200041043f04380441043e043a042000$$ENDHEX$$BogdaAl1 $$HEX2$$38042000$$ENDHEX$$MargiAl BOGDAL1 MARGIAL
IF  (UPPER(sqlca.logid) <> 'BOGDAL1' AND UPPER(sqlca.logid) <> 'MARGIAL' AND UPPER(sqlca.logid) <> 'EHKTOIR' AND UPPER(sqlca.logid) <> 'KORYAYU' AND UPPER(sqlca.logid) <> 'VOROBOL' AND UPPER(sqlca.logid) <> 'SHUSTNA' AND UPPER(sqlca.logid) <> 'KUTYREK' AND UPPER(sqlca.logid) <> 'SERDYAN' AND UPPER(sqlca.logid) <> 'IBOGAKOV' AND UPPER(sqlca.logid) <> 'KHLEBKS' AND UPPER(sqlca.logid) <> 'DAVYDYU1') AND ld_upd_com_sum<0 AND ld_correct_com_id>0  THEN  // $$HEX23$$22041e041b042c041a041e04200014041b042f0420002204150421042204180420041e04120410041d0418042f04$$ENDHEX$$
	MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX37$$2304200032043004410420003d043504420420003f0440043004320420003d043004200032044b043f043e043b043d0435043d043804350420003e043f04350440043004460438043804$$ENDHEX$$")
	return -1
END IF 
ls_com_type = dw_list.GetItemString(row, 'com_type')
//$$HEX65$$14043b044f0420003a043e043c043804410441043804390420001004330435043d0442043e04320420003d0435043b044c0437044f0420003c0435043d044f0442044c04200041044204300442044304410420003d04300420001f04400438043d044f0442043e04200038043b04380420002304340435044004360430043d043e04$$ENDHEX$$, $$HEX32$$350441043b04380420003d04350442042000100414042000320420003a043e043c04380441044104380438042000380420003f044204380447043a0430042000$$ENDHEX$$"$$HEX32$$11043504370420003f0440043e043204350440043a04380420001004330435043d04420441043a043e0433043e04200014043e0433043e0432043e0440043004$$ENDHEX$$" $$HEX14$$3d043504200043044104420430043d043e0432043b0435043d043004$$ENDHEX$$.
//if row > 0 and (as_status = 'A' or as_status = 'D') and dw_list.DataObject = "d_agent_commission_list"  then
if row > 0 and (as_status = 'A' or as_status = 'D') and ls_com_type = "A" then
	ld_ag_id = dw_list.GetItemDecimal(row, "ag_id")
	if nvl(ld_ag_id, 0) <= 0 and cbx_ignore.checked = FALSE then li_res = -1
	if li_res = -1 then	
		MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX65$$14043b044f0420003a043e043c043804410441043804390420001004330435043d0442043e04320420003d0435043b044c0437044f0420003c0435043d044f0442044c04200041044204300442044304410420003d04300420001f04400438043d044f0442043e04200038043b04380420002304340435044004360430043d043e04$$ENDHEX$$~r~n$$HEX32$$350441043b0438042000320420003a043e043c043804410441043804380420003d04350442042000100414042000380420003f044204380447043a0430042000$$ENDHEX$$'$$HEX15$$11043504370420003f0440043e043204350440043a043804200030043304$$ENDHEX$$. $$HEX8$$34043e0433043e0432043e0440043004$$ENDHEX$$' $$HEX14$$3d043504200043044104420430043d043e0432043b0435043d043004$$ENDHEX$$.")
		return -1
	end if
end if
//$$HEX50$$1f0440043e043204350440043a04300420003404300442044b0420003d043004470430043b043004200034043504390441044204320438044f04200034043e0433043e0432043e04400430042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$.
//$$HEX44$$1d0435043b044c0437044f0420003c0435043d044f0442044c04200041044204300442044304410420003d04300420001f04400438043d044f0442043e04200038043b04380420002304340435044004360430043d043e04$$ENDHEX$$, $$HEX76$$350441043b0438042000340430044204300420003d043004470430043b043004200034043504390441044204320438044f04200034043e0433043e0432043e04400430042000410442044004300445043e04320430043d0438044f0420003d043504200043043a043004370430043d043004200038043b043804200031043e043b044c04480435042000420435043a044304490435043904$$ENDHEX$$
//$$HEX9$$380420003f044204380447043a0430042000$$ENDHEX$$'$$HEX29$$11043504370420003f0440043e043204350440043a04380420003404300442044b042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$' $$HEX14$$3d043504200043044104420430043d043e0432043b0435043d043004$$ENDHEX$$.
if row > 0 and (as_status = 'A' or as_status = 'D')  then
	ls_date_begin = dw_list.GetItemString(row, "date_begin")
	ls_date = Mid(ls_date_begin, 7) + '-' + MID(ls_date_begin, 4, 2) + '-'  + MID(ls_date_begin, 1, 2)
	if NOT IsDate(ls_date) and cbx_ignore_date.checked = FALSE then li_res = -1
	if Date(ls_date) > Today() and cbx_ignore_date.checked = FALSE then li_res = -1
	if li_res = -1 then	
		MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX44$$1d0435043b044c0437044f0420003c0435043d044f0442044c04200041044204300442044304410420003d04300420001f04400438043d044f0442043e04200038043b04380420002304340435044004360430043d043e04$$ENDHEX$$~r~n$$HEX59$$350441043b0438042000320420003a043e043c043804410441043804380420003d043504420420003404300442044b042000410442044004300445043e04320430043d0438044f04200038043b04380420003e043d043004200031043e043b044c04480435042000420435043a044304490435043904$$ENDHEX$$~r~n$$HEX9$$380420003f044204380447043a0430042000$$ENDHEX$$'$$HEX29$$11043504370420003f0440043e043204350440043a04380420003404300442044b042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$' $$HEX14$$3d043504200043044104420430043d043e0432043b0435043d043004$$ENDHEX$$.")
		return -1
	end if
end if


ls_state = dw_list.GetItemString(row, 'state')

//IF row >0 and gnv_app.ib_admin_role = FALSE  and (as_status = 'A'  or ls_state = 'W'  ) and (dw_list.GetItemString(row, 'system') = 'AVT') and li_res = 1 then
//	ls_com_type = dw_list.GetItemString(row, 'com_type')
//	IF ls_state = 'W' then 
//		IF ls_com_type <> 'B' then 
//			li_res = -1
//		ELSE
//			IF not (ls_com_type = 'B' and  nvl(dw_list.GetItemDecimal(row, 'sale_accept'), 0) = 3) then
//				li_res = -1
//			end if
//		end if
//	end if
//	IF li_res = -1 and (UPPER(sqlca.logid) = 'KORYAYU'  OR & 
//							UPPER(sqlca.logid) = 'EHKTOIR'  OR & 
//							UPPER(sqlca.logid) = 'HOLINOK'  OR & 
//							UPPER(sqlca.logid) = 'MISCHKE'  ) then li_res = 1
//end if

return li_res
end function

public function integer uf_apply_rights ();boolean lb_ok, lb_admin

long	    ll_max

ib_view_mode   = TRUE 					// $$HEX17$$3f04400430043204300420003d04300420003f0440043e0441043c043e0442044004$$ENDHEX$$
ib_edit_mode = FALSE					// $$HEX23$$3f04400430043204300420003d043004200040043504340430043a044204380440043e04320430043d0438043504$$ENDHEX$$
ib_delete_mode = FALSE				// $$HEX17$$3f04400430043204300420003d04300420004304340430043b0435043d0438043504$$ENDHEX$$
ib_edit_sum_mode = FALSE			// $$HEX29$$3f04400430043204300420003d043004200040043504340430043a044204380440043e04320430043d04380435042000410443043c043c044b04$$ENDHEX$$
ib_b2b_mode	 = FALSE					// $$HEX6$$40043504360438043c042000$$ENDHEX$$"$$HEX7$$22041e041b042c041a041e042000$$ENDHEX$$B2B"


ll_max = gds_user_rights.rowcount()
if ll_max <= 0 then ll_max = 1

lb_admin = (gds_user_rights.Find("item_code='ADMIN' and det_code = 'admin'", 1, ll_max) > 0 )

IF gds_user_rights.Find("item_code='DATA' and det_code = 'com_type' and (det_value = 'COM' or det_value = '%')", 1, ll_max) > 0 THEN

	ib_edit_mode = (gds_user_rights.Find("item_code='COM' and (det_code  =  'edit' or det_code = 'full')", 1, ll_max) > 0 )
	ib_edit_mode = (ib_edit_mode or lb_admin)
	
	ib_view_mode = (NOT ib_edit_mode)
	
	ib_delete_mode = (gds_user_rights.Find("item_code='COM' and (det_code  =  'delete' or det_code = 'full')", 1, ll_max) > 0 )
	ib_delete_mode = (ib_delete_mode or lb_admin)
	
	ib_edit_sum_mode = (gds_user_rights.Find("item_code='COM' and (det_code  =  'edit_sum' or det_code = 'full')", 1, ll_max) > 0 )
	ib_edit_sum_mode = (ib_edit_sum_mode or lb_admin)

END IF


// B2B
ib_b2b_mode= (gds_user_rights.Find("item_code='DATA' and det_code = 'b2b' and det_value = 'Y'", 1, ll_max) > 0  and & 
					  gds_user_rights.Find("item_code='DATA' and det_code = 'b2b' and det_value <> 'Y'", 1, ll_max) <= 0)
IF 	ib_b2b_mode THEN
	
END IF


// $$HEX3$$1a043e043b04$$ENDHEX$$-$$HEX16$$32043e0420004004300437043d044b0445042000410438044104420435043c04$$ENDHEX$$
gds_user_rights.SetFilter("item_code = 'DATA' and det_code = 'system' and checked = 1")
gds_user_rights.Filter()
IF gds_user_rights.rowcount()  = 1 THEN
	if nvl(gds_user_rights.GEtItemString(1, "det_value"), '%') <> "%"  then
		dw_filter.SetItem(1, "system", gds_user_rights.GEtItemString(1, "det_value"))
		dw_filter.Modify("system.protect=1")
	end if
END IF
					  
// $$HEX3$$1a043e043b04$$ENDHEX$$-$$HEX27$$32043e0420004004300437043d044b0445042000420438043f043e04320420003f043e0441044004350434043d0438043a043e043204$$ENDHEX$$
gds_user_rights.SetFilter("item_code = 'DATA' and det_code = 'entity_type_id' and checked = 1")
gds_user_rights.Filter()
IF gds_user_rights.rowcount()  = 1 THEN
	if nvl(gds_user_rights.GEtItemString(1, "det_value"), '%') <> "%"  then
		dw_filter.SetItem(1, "com_type", gds_user_rights.GEtItemString(1, "det_value"))
		dw_filter.Modify("com_type.protect=1")
	end if
END IF


// $$HEX19$$240438043b044c044204400420003f043e04200043043c043e043b04470430043d0438044e04$$ENDHEX$$
gds_user_rights.SetFilter("checked = 1")
gds_user_rights.Filter()


return 0

end function

public function integer uf_generate_report ();long		ll_row,  ll_r, ll_rowcount
any		la_value, la_group, la_cover_name_list
decimal	ld_company_id, ld_rep_id, ld_entity_id, ld_entity_id_prev
string		ls_user_rep_number, ls_error, ls_cover_name_list
integer		li_res
datastore 	lds_com, lds_result
window   	lwnd_result
boolean   lb_autocommit
// SYBASE-3330
integer 	li_ignore_closed_period 
string		ls_closed_period_info, ls_num_agreement 	 
long		ll_closed_count		
decimal 	ld_com_sum,ld_com_id,ld_prior_rep_id,ld_bill_id
datetime ld_paym_date
boolean	lb_check_work_date
int			li_flag_external
any 		la_flag_external
string		ls_agent_type
int			ll_spid, ll_spid_db
int			li_debug
//SYBASE-5707
long		ll_in_original
long 		ll_count_original
//SYBASE-7595
long		ll_com_id
string		ls_com_type
string		ls_update_foundation, ls_update_foundation_new
long 		ll_row_for_original_check
boolean	lb_update
long		ll_rowcount_selected
LONG		ll_group
long		ll_rowcount_all
long		ll_Selected
long		ll_Current_row
string		is_MicroHelp
string		ls_host_name
string		ls_user_name
datetime ldt_report_ready_dt
datetime ldt_report_start_dt
datetime ldt_generation_start
string		ls_generation_step
DECIMAL		ldc_all_filials
integer		li_check_group_6		//$$HEX57$$1f0440043e043204350440043a043004200040043004370440043504480435043d0438044f0420003d04300420004004300431043e04420443042000410420003304400443043f043f04420440043e0432043a043e04390420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$
integer		li_check_group_6_sum
date       ld_today  // $$HEX12$$420435043a044304490430044f0420003404300442043004$$ENDHEX$$
string     ls_cover_name_list_by_entity   // $$HEX12$$3f043e043a0440044b044204380435042000380437042000$$ENDHEX$$ais_cover_type_subj_id.cover_name $$HEX3$$3f043e042000$$ENDHEX$$entity_id 

 
//SYBASE-5543 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2019-07-11. $$HEX25$$23043f0440043e044104420438043c0420003a043e04340420004d0442043e0439042000440443043d043a04460438043804$$ENDHEX$$.
//$$HEX26$$21043e044504400430043d044f0435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit $$HEX19$$3804200032044b0441044204300432043b044f0435043c042000350433043e04200032042000$$ENDHEX$$TRUE, $$HEX20$$470442043e0431044b0420003d04350420003f0430044004380442044c0441044f04200041042000$$ENDHEX$$sqlca.of_rollback() $$HEX2$$38042000$$ENDHEX$$sqlca.of_commit()
lb_autocommit = sqlca.AutoCommit
sqlca.AutoCommit = TRUE

// $$HEX10$$1f0440043e043204350440044f0435043c042000$$ENDHEX$$trancount
//decimal 	 ld_trancount
//ld_trancount = 0
//sqlca.usp_get_trancount( ld_trancount)
//this.usp_get_trancount(ld_trancount)

ls_error = ""
// $$HEX38$$1f0440043e043204350440044f0435043c04200034043e044104420443043f0420003d043004200044043e0440043c04380440043e04320430043d0438043504200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$
choose case dw_list.dataobject 
	case 'd_agent_commission_list'	, 'd_all_commission_list'
		if NOT ( gnv_app.ib_admin_role or gnv_app.ib_form_report ) then
			//MessageBox('$$HEX3$$100418042104$$ENDHEX$$2','$$HEX42$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d0430042000330435043d04350440043004460438044e04200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$')
			//return -1
			ls_error =  "$$HEX42$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d0430042000330435043d04350440043004460438044e04200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$!"
			GOTO ERROR_EXIT
		end if	
	case else
end choose

// $$HEX24$$1f0440043e043204350440043a043004200047043804410442043e0442044b042000340430043d043d044b0445042000$$ENDHEX$$
if dw_list.ModifiedCount() > 0  or dw_list.DeletedCount() > 0 then
	//MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX20$$140430043d043d044b043504200031044b043b0438042000380437043c0435043d0435043d044b04$$ENDHEX$$.~r$$HEX27$$1d0435043e04310445043e04340438043c043e04200041043e044504400430043d04380442044c042000340430043d043d044b043504$$ENDHEX$$!")
	//return 0
	ls_error =  "$$HEX62$$140430043d043d044b04350420003204200041043f04380441043a04350420003a043e043c0438044104410438043904200031044b043b0438042000380437043c0435043d0435043d044b0420003f043e0441043b0435042000330435043d0435044004300446043804380420003e0442044704510442043e043204$$ENDHEX$$.~r" + &
	"$$HEX39$$1d0435043e04310445043e04340438043c043e0420003e0431043d043e043204380442044c042000340430043d043d044b04350420003f043e0420003a043e043c0438044104410438044f043c04$$ENDHEX$$!"
	GOTO ERROR_EXIT
end if

//$$HEX28$$270438044204300435043c0420003a043e043b043804470435044104420432043e042000370430043f043804410435043904200032042000$$ENDHEX$$DW
ll_rowcount_all = dw_list.RowCount ()
//$$HEX5$$150441043b0438042000$$ENDHEX$$ll_rowcount_all = 0, $$HEX35$$37043d04300447043804420420003204200041043f04380441043a04350420003d043504420420003d04380420003e0434043d043e0439042000370430043f04380441043804$$ENDHEX$$
if ll_rowcount_all <= 0 then 
	 //MessageBox("$$HEX15$$21043f04380441043e043a0420003a043e043c0438044104410438043904$$ENDHEX$$", "$$HEX37$$1204200041043f04380441043a04350420003a043e043c043804410441043804390420003d043504420420003d04380420003e0434043d043e0439042000370430043f04380441043804$$ENDHEX$$", StopSign!, OK!)
	//return 0
	ls_error =  "$$HEX37$$1204200041043f04380441043a04350420003a043e043c043804410441043804390420003d043504420420003d04380420003e0434043d043e0439042000370430043f04380441043804$$ENDHEX$$!"
	GOTO ERROR_EXIT
end if
//$$HEX5$$150441043b0438042000$$ENDHEX$$ll_rowcount_all > 0, $$HEX40$$37043d04300447043804420420003204200041043f04380441043a04350420003504410442044c04200045043e0442044f04200031044b0420003e0434043d0430042000370430043f04380441044c04$$ENDHEX$$.

//$$HEX29$$1a043e043b043804470435044104420432043e04200032044b04340435043b0435043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$.
ll_Selected = long(dw_list.describe("evaluate('sum( if(isselected(), 1, 0) for all)',1)"))
ll_Current_row = 0

// $$HEX35$$1f0440043e043204350440044f0435043c0420003d0430043b043804470438043504200032044b043104400430043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$
//$$HEX37$$270438044204300435043c0420003d043e043c043504400420003f043504400432043e043904200032044b04340435043b0435043d043d043e0439042000370430043f04380441043804$$ENDHEX$$
ll_row = dw_list.GetSelectedRow(0)
if ll_row <= 0 then ll_row = dw_list.getrow()
if ll_row <= 0 then 
	//return 0
	ls_error =  "$$HEX21$$1d0435044204200032044b043104400430043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$!"
	GOTO ERROR_EXIT
end if
ll_row_for_original_check = ll_row
ll_count_original=0
ll_rowcount = 0
//SYBASE-5707 $$HEX19$$1f0440043e043204350440043a04300420001e0440043804330438043d0430043b043e043204$$ENDHEX$$
//datetime ldt_report_ready_dt
//datetime ldt_report_start_dt
//datetime ldt_generation_start

lb_update = False
//$$HEX40$$1204400435043c044f04200034043b044f0420003b043e0433043004200031043504400451043c04200042043e043b044c043a043e042000410420004104350440043204350440043004200011041404$$ENDHEX$$. 
//$$HEX29$$150441043b043804200031044004300442044c042000410420003b043e043a0430043b044c043d043e0433043e0420003a043e043c043f043004$$ENDHEX$$, $$HEX39$$31044b04320430044e04420420003f0440043e0431043b0435043c044b0420004104200032044b044704380441043b0435043d04380435043c04200038043d04420435044004320430043b043004$$ENDHEX$$.
//ldt_generation_start = datetime (today (), now ())
//ldt_report_start_dt = datetime (today (), now ())
select GetDate() INTO :ldt_report_start_dt from (select 'One' as 'X') T using sqlca;
ldt_generation_start = ldt_report_start_dt

//DO WHILE (ll_row > 0)
DO WHILE (ll_row_for_original_check > 0)		//$$HEX52$$180441043f043e043b044c043704430435043c042000340440044304330443044e0420003f043504400435043c0435043d043d0443044e04200034043b044f0420003f0440043e043204350440043a04380420003e0440043804330438043d0430043b043e043204$$ENDHEX$$.
	ll_Current_row = ll_Current_row + 1
	is_MicroHelp = "$$HEX19$$1f0440043e043204350440043a04300420003e0440043804330438043d0430043b043e043204$$ENDHEX$$: " + ". $$HEX21$$1e043104400430043104300442044b04320430044e0420004104420440043e043a044304200016212000$$ENDHEX$$" + string(ll_row_for_original_check) + " (" + string(ll_Current_row) + " $$HEX3$$380437042000$$ENDHEX$$" + string(ll_Selected) + ")"
	w_frame_ag.SetMicroHelp(is_MicroHelp)

	//SYBASE-7595 $$HEX10$$21044204300440044b04390420003a043e043404$$ENDHEX$$. $$HEX33$$2104470438044204300435043c042000370430043f04380441043804200041043e04200037043d043004470435043d04380435043c0420003f043e043b044f042000$$ENDHEX$$in_original = 2 ($$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$) $$HEX2$$32042000$$ENDHEX$$dw_list 	//$$HEX35$$150441043b04380420003504410442044c04200045043e0442044c0420003e0434043d0430042000420430043a0430044f0420003a043e043c0438044104410438044f042000$$ENDHEX$$- $$HEX21$$3e04420447045104420420003d043504200031044304340435044204200041043e043704340430043d04$$ENDHEX$$.
	
	//ll_in_original =  NVL(dw_list.object.in_original[ll_row],0) 
	//if ll_in_original=2 then
	//	ll_count_original++
	//end if
	
	//SYBASE-7595 2021-01-07 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX3$$100418042104$$ENDHEX$$. $$HEX23$$1f0440043e043204350440043a043004200037043d043004470435043d0438044f0420003f043e043b044f042000$$ENDHEX$$"$$HEX8$$1e0440043804330438043d0430043b04$$ENDHEX$$" $$HEX26$$320420001404210420003f04400438042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$
	//$$HEX30$$1f04400438042000330435043d04350440043004460438043804200030043a0442043e04320420003f043e0420003a043d043e043f043a0435042000$$ENDHEX$$"$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$" ($$HEX1$$3f04$$ENDHEX$$. 4)  
	// $$HEX34$$380420003f04400438042000330435043d0435044004300446043804380420003e0442044704350442043e04320420003f043e0420003a043d043e043f043a0435042000$$ENDHEX$$"$$HEX18$$170430043304400443043704380442044c0420003804370420004404300439043b043004$$ENDHEX$$" ($$HEX1$$3f04$$ENDHEX$$. 5)
	//$$HEX34$$1f04350440043504340420003f0440043e0446043504410441043e043c042000330435043d0435044004300446043804380420003e0442044704510442043e0432042000$$ENDHEX$$
	//$$HEX74$$3d0435043e04310445043e04340438043c043e0420003f0440043e043204350440044f0442044c0420001a04120420003d04300420003d0430043b04380447043804350420003e0440043804330438043d0430043b04300420003204200040043e0434043804420435043b044c0441043a043e043c04200034043e0433043e0432043e0440043504200038042000140421042000$$ENDHEX$$($$HEX25$$42043e043b044c043a043e042000320420003004320442043e04380437043e04320430043d043d044b044504200014042104$$ENDHEX$$, $$HEX31$$3e044104420430043b044c043d044b04350420004104420430044204430441044b0420001404210420003d0435042000420440043e043304300435043c04$$ENDHEX$$)
	//$$HEX19$$150441043b04380420003f043e043b04350420001e0440043804330438043d0430043b042000$$ENDHEX$$= $$HEX7$$1d04350420004104340430043d04$$ENDHEX$$, $$HEX16$$30042000420430043a04360435042000330430043b043e0447043a0430042000$$ENDHEX$$"$$HEX26$$12043a043b044e04470430044f0420001a0412042000310435043704200020003e0440043804330438043d0430043b043e043204$$ENDHEX$$" $$HEX10$$3d043504200030043a044204380432043d043004$$ENDHEX$$, 
	//$$HEX13$$42043e042000320420003a043e043b043e043d043a0435042000$$ENDHEX$$"$$HEX23$$1e0441043d043e04320430043d0438043504200034043b044f042000380437043c0435043d0435043d0438044f04$$ENDHEX$$" $$HEX18$$440438043a0441043804400443043504420441044f042000440440043004370430042000$$ENDHEX$$<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.> ($$HEX22$$150441043b0438042000420430043a043e0439042000420430043c04200035044904510420003d0435044204$$ENDHEX$$???). 
	//$$HEX68$$1f043e0441043b043504200032044b043f043e043b043d0435043d0438044f0420003f0440043e04460435043404430440044b0420003f043e043b044c0437043e0432043004420435043b044e0420003d0435043e04310445043e04340438043c043e04200032044b0432043504410442043804200041043e043e043104490435043d0438043504$$ENDHEX$$, $$HEX34$$470442043e04200031044b043b043804200032044b043104400430043d044b0420001a041204200031043504370420001e0440043804330438043d0430043b043e043204$$ENDHEX$$, $$HEX34$$34043b044f0420003d0438044504200041043e043704340430043d043804350420003e0442044704350442043e0432042000370430043f0440043504490435043d043e04$$ENDHEX$$. 
	//$$HEX44$$1d043e042000350441043b04380420002000330430043b043e0447043a0430042000320420003c043e043c0435043d0442042000370430043f04430441043a04300420003f0440043e04460435043404430440044b042000$$ENDHEX$$"$$HEX26$$12043a043b044e04470430044f0420001a0412042000310435043704200020003e0440043804330438043d0430043b043e043204$$ENDHEX$$" $$HEX7$$30043a044204380432043d043004$$ENDHEX$$, 
	//$$HEX49$$1204300436043d043e042000470442043e0431044b042000420430043a043804350420001a04120420003d04350420003c043504480430043b04380420003f0440043e04460435044104410443042000330435043d04350440043004460438043804$$ENDHEX$$,
	//$$HEX14$$37043d043004470435043d043804350420003f043e043b044f042000$$ENDHEX$$(in_original = 2) $$HEX9$$1e0440043804330438043d0430043b042000$$ENDHEX$$= $$HEX22$$1d04350420004104340430043d042000380433043d043e0440043804400443043504420441044f0420002000$$ENDHEX$$
	//$$HEX42$$38042000320441043504200032044b043104400430043d043d044b04350420001a041204200034043e043b0436043d044b0420003f043e043f043004410442044c042000320420003e0442044704350442044b04$$ENDHEX$$.
	ll_rowcount = ll_rowcount + 1
	ll_com_id = dw_list.GetItemNumber(ll_row_for_original_check, "com_id")			//$$HEX7$$270438044204300435043c042000$$ENDHEX$$ID $$HEX8$$3a043e043c0438044104410438043804$$ENDHEX$$
	ls_com_type = dw_list.GetItemString(ll_row_for_original_check, "com_type")		//$$HEX19$$270438044204300435043c042000420438043f0420003a043e043c0438044104410438043804$$ENDHEX$$
	ls_update_foundation = dw_list.GetItemString(ll_row_for_original_check, "update_foundation")
	ls_update_foundation_new = ""
	
	//$$HEX89$$42043e04200034043b044f0420003a043e043c043804410441043804390420001004330435043d0442043004200038042000110440043e043a04350440043004200032043a043b044e044704300435043c0420003f0440043e043204350440043a04430420003e0440043804330438043d0430043b043004200034043e0433043e0432043e044004300420003f043e0441044004350434043d0438043a043004200038042000350433043e04200014042104$$ENDHEX$$.

	// SYBASE-14327 $$HEX45$$14043e044004300431043e0442043a04300420003f0440043e043204350440043a04380420003e0420004104340430043d043d044b04450420003e0440043804330438043d0430043b0430044504200014042104200020002000$$ENDHEX$$03.07.2024   ABogachenkov   -->>
	// 
	// $$HEX4$$31044b043b043e04$$ENDHEX$$:
//	select distinct update_foundation_new = 
//		case 
//			when ac.entity_id is Null then "<$$HEX22$$1d04350420003e043f0440043504340435043b0451043d0420001f043e0441044004350434043d0438043a04$$ENDHEX$$.>"
//			when aed.flag_not_used = 'Y' then "<$$HEX20$$1f043e0441044004350434043d0438043a0420003d04350430043a044204380432043d044b043904$$ENDHEX$$.>" 
//			else 
//			  case  
//					when ac.com_type not in ('A', 'B') then "<$$HEX21$$1f04400438043d044f044204300420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$.>"	//"<$$HEX20$$1f0440043e043204350440044f0442044c0420001004140420003d04350420003d04300434043e04$$ENDHEX$$.>"
//					when eb.mis_ag_id is Null then "<$$HEX17$$120420003a043e043c043804410441043804380420003d0435044204200010041404$$ENDHEX$$.>"
//					when eb.state = '0' then "<$$HEX17$$1004140420003d04350420003004320442043e044004380437043e04320430043d04$$ENDHEX$$.>"
//					when eb.state = '3' then "<$$HEX32$$14043e0433043e0432043e0440042000410420003f043e0441044004350434043d0438043a043e043c04200040043004410442043e04400433043d0443044204$$ENDHEX$$.>"
//					when eb.state = '4' then "<$$HEX34$$14043e0433043e0432043e0440042000410420003f043e0441044004350434043d0438043a043e043c0420003d0435042000340435043904410442043204430435044204$$ENDHEX$$.>"
//					when eb.state = '1' and eb.in_original = 2 then "<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>"
//					when eb.state = '1' and ebds.in_original = 2 then "<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>"
//					when eb.state = '2' and eb.in_original = 2 then "<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>"
//					when eb.state = '2' and ebds.in_original = 2 then "<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>"
//					when eb.state = '1' then "<$$HEX21$$1f04400438043d044f044204300420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$.>"
//					when eb.state = '2' then "<$$HEX21$$1f04400438043d044f044204300420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$.>"
//					else "<$$HEX20$$21044204300442044304410420001004140420003d04350438043704320435044104420435043d04$$ENDHEX$$.>"
//			  end  
//		end
//	INTO :ls_update_foundation_new
//	FROM dbo.ais_commission ac
//	LEFT JOIN dbo.ais_entity_data aed ON aed.entity_id = ac.entity_id and aed.date_to is Null
//	LEFT JOIN dbo.ais_entity_basis eb ON eb.mis_ag_id = ac.ag_id
//	LEFT JOIN dbo.ais_entity_basis ebds on ebds.master_ag_id = eb.ag_id and ebds.state = '1' and ebds.in_original = 2
//	WHERE ac.com_id = :ll_com_id
//	using sqlca;
	
	// $$HEX28$$420435043f04350440044c04200043044704380442044b043204300435043c0420003d04350420003b044e0431043e043504200014042104$$ENDHEX$$, $$HEX27$$3004200041043e043e04420432043504420441044204320443044e044904350435042000430441043b043e04320438044f043c042000$$ENDHEX$$(SYBASE-14327):
	//
	// 1. $$HEX53$$340430044204300420003f043b0430044204350436043004200034043b044f0420003a043e043c043804410441043804380420003f043e043f0430043404300435044204200032042000410440043e043a04200034043504390441044204320438044f04200014042104$$ENDHEX$$,
	// 2. $$HEX12$$42043e043b044c043a043e04200014042104200041042000$$ENDHEX$$basis_type_id = 73 - $$HEX49$$14043e043f043e043b043d043804420435043b044c043d043e043504200041043e0433043b043004480435043d043804350420003d0430042000380437043c0435043d0435043d04380435042000420430044004380444043e04320420001a041204$$ENDHEX$$
	// 3. $$HEX16$$3f0440043e04340443043a0442042000320420003f043e043b04380441043504$$ENDHEX$$, $$HEX49$$3f043e0420003a043e0442043e0440043e043c04430420003f043e044104420443043f0438043b0420003f043b043004420435043604200041043e0432043f04300434043004350442042000410420003f0440043e04340443043a0442043e043c04$$ENDHEX$$, $$HEX29$$43043a043004370430043d043d044b043c04200032042000220430044004380444043004450420001a041204200034043b044f04200014042104$$ENDHEX$$
	
	select dbo.fn_ais_check_original_ag4comm (:ll_com_id) into :ls_update_foundation_new from (select 'One' as 'X') T ;
	
	if sqlca.sqlcode < 0 then
		//$$HEX25$$1e044804380431043a043004200032044b043f043e043b043d0435043d0438044f042000370430043f0440043e0441043004$$ENDHEX$$, $$HEX16$$3d0430042000320441044f043a0438043904200041043b044304470430043904$$ENDHEX$$.
		ls_error = "$$HEX45$$1e044804380431043a04300420003f043e043b044304470435043d0438044f042000340430043d043d044b04450420001004140420003804200014042104200034043b044f0420003a043e043c04380441044104380438042000$$ENDHEX$$com_id = " + string (ll_com_id) + &
						": ~nfn_ais_check_original_ag4comm ~n" + sqlca.sqlerrtext
		GOTO ERROR_EXIT
	end if
	// <<--
		
	if ls_update_foundation_new = "<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>" or ls_update_foundation_new = "<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>" then
		ll_count_original = ll_count_original + 1
		if pos(ls_update_foundation, "$$HEX18$$40043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>", 1) > 1 or pos(ls_update_foundation, "$$HEX18$$40043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>", 1) > 1 then
			//$$HEX12$$150441043b0438042000320420003f043e043b0435042000$$ENDHEX$$"update_foundation" $$HEX24$$43043604350420003504410442044c042000420430043a0430044f0420003f043e0434044104420440043e043a043004$$ENDHEX$$, $$HEX19$$42043e0420003d0438044704350433043e0420003d0435042000340435043b04300435043c04$$ENDHEX$$.
		else
			//$$HEX14$$150441043b0438042000420430043a043e04390420003d0435044204$$ENDHEX$$, $$HEX7$$34043e0431043004320438043c04$$ENDHEX$$.
			dw_list.SetItem (ll_row_for_original_check, "update_foundation", ls_update_foundation + " " + ls_update_foundation_new)
			dw_list.SetItem (ll_row_for_original_check, "update_user", sqlca.logid)
			lb_update = True	//$$HEX28$$3d043e0432044b04390420003a043e043c043c0435043d04420420003d04300434043e04200041043e044504400430043d04380442044c04$$ENDHEX$$.
		end if
	end if
	
	//ll_row = dw_list.GetSelectedRow(ll_row)
	ll_row_for_original_check = dw_list.GetSelectedRow (ll_row_for_original_check)
	
LOOP
// $$HEX16$$150441043b04380420003504410442044c042000370430043f04380441043804$$ENDHEX$$, $$HEX56$$430420003a043e0442043e0440044b04450420001e0440043804330438043d0430043b0420003d04350420004104340430043d042000380420003e04310420004d0442043e043c0420003d04350420003d0430043f043804410430043d043e042000320420003f043e043b0435042000$$ENDHEX$$"update_foundation", $$HEX22$$41043e044504400430043d0438043c0420003d043e0432044b04390420003a043e043c043c0435043d044204$$ENDHEX$$. 
ll_rowcount_selected = ll_rowcount
if lb_update then 
	if dw_list.Event pfc_update(true, false) = 1 then
		sqlca.of_commit()
		dw_list.ResetUpdate()
	else
		ls_error = sqlca.sqlerrtext
		sqlca.of_RollBack()
		ls_error =  "$$HEX56$$12044b043104400430043d043d044b0435042000370430043f04380441043804200041043e0434043504400436043004420420003d0435044104340430043d043d044b04350420003e0440043804330438043d0430043b044b04200034043e043a0443043c0435043d0442043e043204$$ENDHEX$$. ~r~n$$HEX42$$1e044804380431043a04300420003e0431043d043e0432043b0435043d0438044f0420003f043e043b044f0420001e0441043d043e04320430043d04380435042000380437043c0435043d0435043d0438043904$$ENDHEX$$.~r~n" + ls_error	
		//MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704510442043e043204$$ENDHEX$$.", "$$HEX43$$1e044804380431043a04300420003e0431043d043e0432043b0435043d0438044f0420003f043e043b044f0420001e0441043d043d043e04320430043d04380435042000380437043c0435043d0435043d0438043904$$ENDHEX$$:~r" + ls_error)	
		GOTO ERROR_EXIT
	end if
end if

//SYBASE-5707
ls_error =  "$$HEX17$$12044b043104400430043d043d044b0435042000370430043f043804410438042000$$ENDHEX$$($$HEX5$$32044104350433043e04$$ENDHEX$$: " + string(ll_rowcount_selected) + ") $$HEX40$$41043e0434043504400436043004420420003d0435044104340430043d043d044b04350420003e0440043804330438043d0430043b044b04200034043e043a0443043c0435043d0442043e0432042000$$ENDHEX$$(" + string(ll_count_original) + ")."
IF ll_count_original > 0 then
	//$$HEX13$$150441043b0438042000330430043b043e0447043a0430042000$$ENDHEX$$"$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$" $$HEX7$$30043a044204380432043d043004$$ENDHEX$$, 
	//$$HEX25$$42043e04200037043d043004470435043d043804350420003f043e043b044f0420001e0440043804330438043d0430043b04$$ENDHEX$$=$$HEX63$$1d04350420004104340430043d042000380433043d043e0440043804400443043504420441044f04200038042000320441043504200032044b043104400430043d043d044b04350420001a041204200034043e043b0436043d044b0420003f043e043f043004410442044c042000320420003e0442044704350442044b04$$ENDHEX$$.
	if cbx_ignore_original.checked then 
		//$$HEX17$$1f044204380447043a04300420003f043e0441044204300432043b0435043d043004$$ENDHEX$$, $$HEX18$$380433043d043e04400438044004430435043c0420003e044804380431043a0438042000$$ENDHEX$$"<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>" $$HEX2$$38042000$$ENDHEX$$"<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>"
		IF MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$",  ls_error + "~r~r$$HEX8$$130430043b043e0447043a0430042000$$ENDHEX$$'$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$' $$HEX7$$30043a044204380432043d043004$$ENDHEX$$.~r~r$$HEX28$$1f0440043e0434043e043b043604380442044c042000330435043d04350440043004460438044e0420003e0442044704350442043e043204$$ENDHEX$$, $$HEX20$$32043a043b044e04470430044f0420004d044204380420003a043e043c0438044104410438043804$$ENDHEX$$?", Question!, YesNo!) = 1 THEN
			//$$HEX9$$1e0431043d0443043b044f0435043c042000$$ENDHEX$$ls_error, $$HEX44$$420430043a0420003a0430043a0420003f043e043b044c0437043e0432043004420435043b044c04200040043504480438043b0420003f0440043e0434043e043b043604300442044c0420004004300431043e0442044304$$ENDHEX$$.
			ls_error = ""
		ELSE
			ls_error = ls_error + ' $$HEX35$$130435043d04350440043004460438044f0420003e044104420430043d043e0432043b0435043d04300420003f043e043b044c0437043e0432043004420435043b0435043c04$$ENDHEX$$.'
			GOTO ERROR_EXIT
		END IF
	else
		//$$HEX20$$1f044204380447043a04300420001d04150420003f043e0441044204300432043b0435043d043004$$ENDHEX$$, $$HEX61$$3a043e043c04380441044104380438042000410420003d0435044104340430043d043d044b043c04380420003e0440043804330438043d0430043b0430043c04380420003d043504200031044304340443044204200032043a043b044e04470435043d044b042000320420003e0442044704510442044b042000$$ENDHEX$$($$HEX7$$3e044804380431043a0438042000$$ENDHEX$$"<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>" $$HEX2$$38042000$$ENDHEX$$"<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>")
		IF MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$",  ls_error + "~r~r$$HEX8$$130430043b043e0447043a0430042000$$ENDHEX$$'$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$' $$HEX10$$3d043504200030043a044204380432043d043004$$ENDHEX$$.~r~r$$HEX28$$1f0440043e0434043e043b043604380442044c042000330435043d04350440043004460438044e0420003e0442044704350442043e043204$$ENDHEX$$, $$HEX17$$31043504370420004d0442043804450420003a043e043c0438044104410438043904$$ENDHEX$$?", Question!, YesNo!) = 1 THEN
			//$$HEX9$$1e0431043d0443043b044f0435043c042000$$ENDHEX$$ls_error, $$HEX44$$420430043a0420003a0430043a0420003f043e043b044c0437043e0432043004420435043b044c04200040043504480438043b0420003f0440043e0434043e043b043604300442044c0420004004300431043e0442044304$$ENDHEX$$.
			ls_error = ""
		ELSE
			ls_error = ls_error + ' $$HEX35$$130435043d04350440043004460438044f0420003e044104420430043d043e0432043b0435043d04300420003f043e043b044c0437043e0432043004420435043b0435043c04$$ENDHEX$$.'
			GOTO ERROR_EXIT
		END IF
	end if
end if
//----------------------------
select @@SPID, HOST_NAME(), suser_name(), GetDate() INTO :ll_spid, :ls_host_name, :ls_user_name, :ldt_report_ready_dt from (select 'One' as 'X') T using sqlca;
//ldt_report_start_dt = datetime (today (), now ())

//select @host_name = HOST_NAME()
//    -- $$HEX41$$170430043f043804480435043c042000320420003b043e0433042000340430043d043d044b04350420003f043e042000330435043d0435044004300446043804380420003e0442044704510442043e043204$$ENDHEX$$.
//datetime ldt_report_ready_dt
//datetime ldt_report_start_dt
//datetime ldt_generation_start

/*
--id, 
id_group, grouping, our_subj_id, entity_id, system, recep_name, insure_kind, com_currency
, com_type, ag_id, flag_official, com_sum, rep_id, rep_sum, com_count, storno_sum, info
, rep_number, sign_elec, id_dover
, generation_auto, report_ready_dt, rep_sum_new, storno_sum_new, spid, report_start_dt, register_operator, generation_start
, Report_time
*/

ls_generation_step = "$$HEX19$$1f0440043e043204350440043a04300420003e0440043804330438043d0430043b043e043204$$ENDHEX$$. "
insert dbo.ais_report_generate_log 
(id_group, grouping, our_subj_id, entity_id, system, recep_name, insure_kind, com_currency
	  , com_type, ag_id, flag_official, com_sum, rep_id, rep_sum, com_count, storno_sum
	  , info
	  , rep_number, sign_elec, id_dover, generation_auto
	  , report_ready_dt, rep_sum_new, storno_sum_new, spid, report_start_dt, register_operator, generation_start
	  , Report_time)
values (NULL, NULL, -1, -1, '%', NULL, NULL, NULL
	  , '%', NULL, NULL, NULL, NULL, NULL, :ll_rowcount_selected, NULL
	  , " <$$HEX1$$2004$$ENDHEX$$:" + case 0 when 1 then "$$HEX9$$22043504410442043e0432044b0439042000$$ENDHEX$$" else Null end + case 0 when 0 then "$$HEX6$$2004430447043d043e043904$$ENDHEX$$" when 1 then "$$HEX7$$1004320442043e043c0430044204$$ENDHEX$$" end 
			+ "; $$HEX1$$1f04$$ENDHEX$$:" + "golden" + "; $$HEX1$$2104$$ENDHEX$$:" + "DB" + "; H:" + :ls_host_name + "; SP:" + :ls_generation_step + :ls_error + ">"
	  , NULL, -1, NULL, 0
	  , :ldt_report_ready_dt, NULL, NULL, :ll_spid, :ldt_report_start_dt, :ls_user_name, :ldt_generation_start
	  , convert(datetime, cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60/24)*24 as varchar(2))
					+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60)*60 as varchar(2))
					+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60)*60 as varchar(2))
					+ "." + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt) - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000)*1000 as varchar(3)), 20)
)
using sqlca; 
IF sqlca.sqlcode <> 0 THEN
	ls_error =  "$$HEX49$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e0432042000$$ENDHEX$$" + ls_generation_step + "~r" + sqlca.sqlerrtext
	//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
	GOTO ERROR_EXIT
END IF
sqlca.of_commit()

//----------------------------
//$$HEX27$$1d04300434043e04200032043e0441044104420430043d043e043204380442044c04200037043d043004470435043d04380435042000$$ENDHEX$$ll_row, $$HEX45$$3e043d043e04200021043d043e043204300420003f0440043e043204350440044f0435043c0420003d0430043b043804470438043504200032044b043104400430043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$
//$$HEX19$$220435043f04350440044c0420004d0442043e0420003d04350420003d04430436043d043e04$$ENDHEX$$, ll_row $$HEX13$$3c044b0420003d0435042000420440043e043304300435043c04$$ENDHEX$$!!
//ll_row = dw_list.GetSelectedRow(0)
//if ll_row <= 0 then ll_row = dw_list.getrow()
//if ll_row <= 0 then 
//	//return 0
//	ls_error =  "$$HEX21$$1d0435044204200032044b043104400430043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$!"
//	GOTO ERROR_EXIT
//end if

// $$HEX41$$1f044b044204300435043c0441044f0420003e043f0440043504340435043b04380442044c0420003a043e043c043f0430043d0438044e0420003f043e04200043043c043e043b04470430043d0438044e04$$ENDHEX$$
if dw_list.inv_parmlinkage.of_getparmvalue("company_id", la_value) <> 1 then
	//MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX27$$1e044804380431043a04300420003e043f0440043504340435043b0435043d0438044f0420003a043e043c043f0430043d0438043804$$ENDHEX$$")
	//return 0
	ls_error =  "$$HEX28$$1e044804380431043a04300420003e043f0440043504340435043b0435043d0438044f0420003a043e043c043f0430043d04380438042000$$ENDHEX$$(1)."
	GOTO ERROR_EXIT
ELSE
	ld_company_id = Dec(la_value)
	
	IF nvl(ld_company_id, 0) = 0 then
		//if many then 1 or empty --Gurin
		//Select filial if no one message
		//MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX27$$1e044804380431043a04300420003e043f0440043504340435043b0435043d0438044f0420003a043e043c043f0430043d0438043804$$ENDHEX$$")
		//return 0
		ls_error =  "$$HEX28$$1e044804380431043a04300420003e043f0440043504340435043b0435043d0438044f0420003a043e043c043f0430043d04380438042000$$ENDHEX$$(2)."
		GOTO ERROR_EXIT
	end if
END IF
// $$HEX54$$1f043004400430043c043504420440044b04200034043b044f0420003e043a043d04300420004104200032044b0431043e0440043e043c04200041043f043e0441043e0431043004200044043e0440043c04380440043e04320430043d0438044f04200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$
//dw_list.inv_parmlinkage.of_setparmvalue("com_type", dw_list.GEtItemString(ll_row, "com_type"))	
dw_list.inv_parmlinkage.of_setparmvalue("com_type", dw_filter.GEtItemString(1, "com_type"))	//SYBASE-5543 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2019-06-05 $$HEX26$$1f043e04470435043c04430420003104400430043b04380420003d0435042000380437042000440438043b044c04420440043004$$ENDHEX$$?
dw_list.inv_parmlinkage.of_setparmvalue("rep_com_type", string(dw_filter.GEtItemDecimal(1, "flag_official")))
dw_list.inv_parmlinkage.of_setparmvalue("rep_group", -1)
dw_list.inv_parmlinkage.of_setparmvalue("rep_number", "")
dw_list.inv_parmlinkage.of_setparmvalue("all_filials", 0)	//SYBASE-9491 Gurin

//SYBASE-5543 $$HEX10$$1504340438043d044b043904200030043a044204$$ENDHEX$$-$$HEX12$$3e044204470435044204200034043b044f04200024041b04$$ENDHEX$$. $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2019-06-05. $$HEX17$$14043e0431043004320438043b0420003f043004400430043c043504420440042000$$ENDHEX$$"agent_typ"
ls_agent_type = string(dw_filter.GEtItemString(1, "agent_type"))
dw_list.inv_parmlinkage.of_setparmvalue("agent_type", ls_agent_type)

dw_list.inv_parmlinkage.of_setselectwindow("w_generate_report_accept", "w")

// $$HEX10$$1e0442043a0440044b043204300435043c042000$$ENDHEX$$RESPONSE $$HEX40$$3e043a043d043e0420004104200032044b0431043e0440043e043c04200041043f043e0441043e0431043004200044043e0440043c04380440043e04320430043d0438044f04200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$
dw_list.inv_parmlinkage.of_openselectwindow()
sqlca.AutoCommit = TRUE		//$$HEX21$$12043e0441044104420430043d043e04320438043c04200037043d043004470435043d04380435042000$$ENDHEX$$sqlca.AutoCommit = TRUE $$HEX20$$3f043e0441043b0435042000370430043a0440044b04420438044f0420003e043a043d0430042000$$ENDHEX$$"w_generate_report_accept", $$HEX11$$3e043d043e04200041043b0435044204300435044204$$ENDHEX$$!
if dw_list.inv_parmlinkage.of_getparmvalue("flag_external", la_flag_external) <> 1 then return 0
li_flag_external = nvl(Long(la_flag_external), -1)

// $$HEX21$$12043e0437043204400430044904300435043c044b04390420003f043004400430043c04350442044004$$ENDHEX$$: $$HEX19$$41043f043e0441043e043104200044043e0440043c04380440043e04320430043d0438044f04$$ENDHEX$$
IF dw_list.inv_parmlinkage.of_getparmvalue("rep_group", la_group) <> 1 then 
	ls_error =  "$$HEX45$$1e044804380431043a04300420003f0440043804200032044b0431043e0440043504200041043f043e0441043e0431043004200044043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043004$$ENDHEX$$."
	GOTO ERROR_EXIT
END IF

ll_group = nvl(Long(la_group), -1)

if ll_group < 0 then 
	//return 0
	ls_error =  "$$HEX36$$1d043504200032044b043104400430043d04200041043f043e0441043e043104200044043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043004$$ENDHEX$$."
	GOTO ERROR_EXIT
end if
ls_user_rep_number = ""

if ll_group = 0 then	// $$HEX31$$34043e043104300432043b0435043d0438043504200032042000410443044904350441044204320443044e0449043804390420003e044204470435044204$$ENDHEX$$
	if dw_list.inv_parmlinkage.of_getparmvalue("rep_id", la_value) <> 1 then return 0
	ld_rep_id = nvl(Dec(la_value),  - 1)
	if ld_rep_id <= 0 then
		//MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX15$$1e04420447043504420420003d043504200032044b043104400430043d04$$ENDHEX$$!")
		//return 0
		ls_error =  "$$HEX16$$1d043504200032044b043104400430043d0420003e0442044704350442042000$$ENDHEX$$~r~n$$HEX35$$34043b044f04200034043e043104300432043b0435043d0438044f04200032042000410443044904350441044204320443044e0449043804390420003e044204470435044204$$ENDHEX$$'!"
		GOTO ERROR_EXIT
	end if
	
	// $$HEX16$$1f0440043e043204350440043a04300420003e04420447043504420430042000$$ENDHEX$$SYBASE-2083 $$HEX14$$13043e043b043e043204300447043504320430042000150412042000$$ENDHEX$$23/01/2014
	li_res =  uf_check_report(dw_list, ld_rep_id)  
	IF li_res = -1   then 
		//return 0
		ls_error =  "$$HEX27$$1e044804380431043a04300420003f044004380420003f0440043e043204350440043a04350420003e04420447043504420430042000$$ENDHEX$$ID = " + string(ld_rep_id)
		GOTO ERROR_EXIT
	end if
	
elseif ll_group = 3 then  // $$HEX22$$340430043d043d044b043504200031043504370420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$, $$HEX18$$37043004340430043d0420003d043e043c043504400420003e0442044704350442043004$$ENDHEX$$
	if dw_list.inv_parmlinkage.of_getparmvalue("rep_number", la_value) <> 1 then 
		//return 0
		ls_error =  "$$HEX22$$140430043d043d044b043504200031043504370420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$, $$HEX32$$3d043e043c043504400420003e0442044704350442043004200037043004340430043d0420003f043e043b044c0437043e0432043004420435043b0435043c04$$ENDHEX$$. ~r~n$$HEX30$$1e044804380431043a04300420003f043e043b044304470435043d0438044f0420003d043e043c0435044004300420003e0442044704350442043004$$ENDHEX$$."
		GOTO ERROR_EXIT
	end if
	ls_user_rep_number = nvl(string(la_value), "")
	if ls_user_rep_number = "" then
		ls_error =  "$$HEX22$$140430043d043d044b043504200031043504370420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$.~r~n$$HEX21$$1d043504200037043004340430043d0420003d043e043c043504400420003e0442044704350442043004$$ENDHEX$$."
		GOTO ERROR_EXIT
	end if
end if

// SYBASE-14271 $$HEX12$$11043e04330430043a043e04320441043a04380439042000$$ENDHEX$$20.06.2024.
// $$HEX21$$12043e0437043204400430044904300435043c044b04390420003f043004400430043c04350442044004$$ENDHEX$$: $$HEX15$$41043f04380441043e043a0420003f043e043a0440044b04420438043904$$ENDHEX$$
IF ll_group = 6 then
	IF dw_list.inv_parmlinkage.of_getparmvalue("cover_name_list", la_cover_name_list) <> 1 then 
		ls_error =  "$$HEX33$$1e044804380431043a04300420003f0440043804200032044b0431043e0440043504200041043f04380441043a04300420003f043e043a0440044b04420438043904$$ENDHEX$$."
		GOTO ERROR_EXIT
	END IF
	
	ls_cover_name_list = nvl(String(la_cover_name_list), '$$HEX3$$120441043504$$ENDHEX$$')
	
	if Mid(ls_cover_name_list, 1, 4) = '$$HEX3$$120441043504$$ENDHEX$$;' then
		ls_cover_name_list = '$$HEX3$$120441043504$$ENDHEX$$'
	elseif Pos(lower(ls_cover_name_list),lower('$$HEX13$$1004320442043e043c043004420438044704350441043a043804$$ENDHEX$$')) > 0 then
		ls_cover_name_list = '$$HEX13$$1004320442043e043c043004420438044704350441043a043804$$ENDHEX$$'
	end if
END IF

//----------------------------------------------------------------------------------------------------------------------------
//		$$HEX29$$1804210425041e0414041d042b0415042000140410041d041d042b041504200014041b042f042000130415041d04150420041004260418041804$$ENDHEX$$
//----------------------------------------------------------------------------------------------------------------------------
// $$HEX8$$21043e0437043404300435043c042000$$ENDHEX$$datastore $$HEX29$$34043b044f042000370430043f0438044104380420003e0442043e043104400430043d043d044b04450420001a04120420003204200011041404$$ENDHEX$$
lds_com = create datastore
lds_com.DataObject =  'd_ds_user_commission_for_report'
lds_com.SetTransObject(sqlca)
												
SetPointer(HourGlass!)

// SYBASE-3330 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$.19.04.2016 $$HEX10$$40043004370440043504480435043d0438043504$$ENDHEX$$
IF gnv_app.ib_admin_role THEN
	li_ignore_closed_period = 0
ELSE
	li_ignore_closed_period = -1
END IF
ls_closed_period_info = ''  
ll_closed_count = 0
lb_check_work_date =  false
ll_Current_row = 0

// $$HEX29$$1a043e043f0438044004430435043c0420003e0442043e043104400430043d043d044b0435042000370430043f04380441043804200032042000$$ENDHEX$$datastore
//$$HEX66$$2104200041043504400432043504400430042000110414042000470438044204300435043c042000420435043a044304490443044e04200034043004420443042000380420003204400435043c044f04200034043b044f0420003b043e04330430042000330435043d0435044004300446043804380420003e0442044704510442043004$$ENDHEX$$.
//ldt_report_start_dt = datetime (today (), now ())
select GetDate() INTO :ldt_report_start_dt from (select 'One' as 'X') T using sqlca;

ld_today = Date(ldt_report_start_dt)
ld_entity_id_prev = 0
li_check_group_6_sum = 0
SetNull(ls_cover_name_list_by_entity)
//$$HEX37$$270438044204300435043c0420003d043e043c043504400420003f043504400432043e043904200032044b04340435043b0435043d043d043e0439042000370430043f04380441043804$$ENDHEX$$, $$HEX24$$3d0430042000320441044f043a0438043904200041043b04430447043004390420003504490451042000400430043704$$ENDHEX$$. $$HEX29$$200430043d043504350420003c044b0420004d0442043e04200047043804420430043b0438042000320420004104420440043e043a0435042000$$ENDHEX$$93
ll_row = dw_list.GetSelectedRow(0)

DO WHILE (ll_row > 0)
	ll_Current_row = ll_Current_row + 1
	is_MicroHelp = "$$HEX29$$1a043e043f0438044004430435043c0420003e0442043e043104400430043d043d044b0435042000370430043f04380441043804200032042000$$ENDHEX$$datastore: " + ". $$HEX21$$1e043104400430043104300442044b04320430044e0420004104420440043e043a044304200016212000$$ENDHEX$$" + string(ll_row) + " (" + string(ll_Current_row) + " $$HEX3$$380437042000$$ENDHEX$$" + string(ll_Selected) + ")"
	w_frame_ag.SetMicroHelp(is_MicroHelp)
	
	//SYBASE-14599 $$HEX63$$1e043304400430043d043804470435043d043804350420003d043004200044043e0440043c04380440043e04320430043d043804350420003e0442044704350442043e0432042000410420003304400443043f043f04380440043e0432043a043e04390420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$. 2024-07-23 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.
	//$$HEX54$$400430043704400435044804380442044c04200044043e0440043c04380440043e04320430043d043804350420003e0442044704350442043e043204200042043e043b044c043a043e04200034043b044f0420003f043e0441044004350434043d0438043a043e0432042000$$ENDHEX$$
	//$$HEX3$$10041e042000$$ENDHEX$$"$$HEX16$$1004120422041e042000240418041d0410041d0421042000110410041d041a04$$ENDHEX$$" (CB_id 2448119)  entity_id = 58173
	//$$HEX21$$10043a04460438043e043d04350440043d043e04350420003e043104490435044104420432043e042000$$ENDHEX$$"$$HEX5$$20041e041b042c042404$$ENDHEX$$" (CB_id 135335567)	entity_id = 6284
	if ll_group = 6 then
		ld_entity_id =  dw_list.object.entity_id[ll_row]
		
        if ld_entity_id <> ld_entity_id_prev then 
			li_check_group_6 = 0
		//$$HEX16$$34043b044f0420003304400443043f043f04420440043e0432043a0438042000$$ENDHEX$$6 ($$HEX12$$3f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$) $$HEX39$$3f0440043e043204350440044f0435043c0420003d0430043b04380447043804350420003f043e0441044004350434043d0438043a0430042000320420004204300431043b043804460435042000$$ENDHEX$$ais_cover_type_subj_id
		//select count(1) INTO :li_check_group_6 from dbo.ais_cover_type_subj_id T where T.entity_id = :ld_entity_id using sqlca;
		
		//$$HEX5$$150441043b0438042000$$ENDHEX$$entity_name = '$$HEX3$$120441043504$$ENDHEX$$', $$HEX13$$42043e0420003c043e0436043d043e0420003204410435043c04$$ENDHEX$$, $$HEX17$$38043d04300447043504200042043e043b044c043a043e042000420435043c042000$$ENDHEX$$entity_id, $$HEX17$$3a0442043e0420003504410442044c0420003204200041043f04380441043a043504$$ENDHEX$$.
		//$$HEX11$$2104350439044704300441042000420430043c042000$$ENDHEX$$"$$HEX13$$22043e043b044c043a043e04200041043f04380441043e043a04$$ENDHEX$$;$$HEX3$$120441043504$$ENDHEX$$"
		//$$HEX18$$23043104400430043b042000120441043504200014043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 20.08.2024 SYBASE-14769
		//select count(1) INTO :li_check_group_6 from dbo.ais_cover_type_subj_id T where T.entity_id = :ld_entity_id or T.entity_id = -1 and T.entity_name = '$$HEX3$$120441043504$$ENDHEX$$' using sqlca;
		//$$HEX23$$150441043b04380420003f043e0441044004350434043d0438043a0430042000420430043c0420003d0435044204$$ENDHEX$$, $$HEX20$$3a043e043c0438044104410438044e0420003d043504200032043a043b044e044704300435043c04$$ENDHEX$$.
			select cover_name INTO :ls_cover_name_list_by_entity from dbo.ais_cover_type_subj_id T 
			where entity_id = :ld_entity_id and date_from <= :ld_today and date_to >= :ld_today 
			using sqlca;

       		if sqlca.SQLCode = 100 then 
				SetNull(ls_cover_name_list_by_entity)		// $$HEX24$$3d0435044204200030043a044204430430043b044c043d043e0433043e0420003f043e043a0440044b04420438044f04$$ENDHEX$$
					
				select 1 INTO :li_check_group_6 from dbo.ais_cover_type_subj_id T where T.entity_id = :ld_entity_id using sqlca;
       			if sqlca.SQLCode = 100 then &
					 li_check_group_6 = 0
			else
				li_check_group_6 = 1
			end if
			
			li_check_group_6_sum = li_check_group_6_sum + nvl(li_check_group_6,0)	// $$HEX43$$34043b044f04200044043e0440043c043804400432043e0430043d0438044f04200034043804300433043d043e044104420438044704350441043a043e0433043e04200041043e043e043104490435043d0438044f04$$ENDHEX$$
			ld_entity_id_prev = ld_entity_id
	    end if // if ld_entity_id <> ld_entity_id_prev

		if li_check_group_6 = 0 then
			//$$HEX65$$14043e0431043004320438043c0420003a043e043c043c0435043d044204300440043804390420003e0420003d04350432043e0437043c043e0436043d043e04410442043804200041043e043704340430043d0438044f0420003e0442044704510442043e04320420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$
			dw_list.SetItem (ll_row, "comment", '$$HEX19$$120420003e04420447045104420420003d043504200032043a043b044e044704300435043c04$$ENDHEX$$. $$HEX29$$1f043e0441044004350434043d0438043a04300420003d043504420420003204200041043f044004300432043e0447043d0438043a0435042000$$ENDHEX$$"$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$"!')
			GOTO NEXT_ROW
			
		elseif IsNull(ls_cover_name_list_by_entity) then
			dw_list.SetItem (ll_row, "comment", '$$HEX19$$120420003e04420447045104420420003d043504200032043a043b044e044704300435043c04$$ENDHEX$$. $$HEX29$$1f043e0441044004350434043d0438043a0420003504410442044c0420003204200041043f044004300432043e0447043d0438043a0435042000$$ENDHEX$$"$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$", $$HEX50$$3d043e0420003d0435044204200034043504390441044204320443044e044904380445042000430441043b043e0432043804390420003d04300420003404300442044304200041043e043704340430043d0438044f0420003e0442044704350442043004$$ENDHEX$$!')
			GOTO NEXT_ROW
		else 
			dw_list.SetItem (ll_row, "comment", '$$HEX29$$12043a043b044e044704300435043c042000320420003e04420447045104420420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$. $$HEX29$$1f043e0441044004350434043d0438043a0420003504410442044c0420003204200041043f044004300432043e0447043d0438043a0435042000$$ENDHEX$$"$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$".')
		end if
	end if
	
	/*
	// SYBASE-11823 $$HEX57$$12043e0437043d0430043304400430043604340435043d043804350420003f043e0441044004350434043d0438043a043e04320420003f043e04370438044604380438042000210422041e0420041d041e04200034043b044f0420001a0412042000310440043e043a04350440043e043204$$ENDHEX$$.
	// $$HEX12$$11043e04330430043a043e04320441043a04380439042000$$ENDHEX$$11.03.2024 $$HEX5$$350441043b0438042000$$ENDHEX$$state_reversat = 2 - $$HEX21$$370430043f0438044104300442044c0420003a043e043c043c0435043d04420430044004380439042000$$ENDHEX$$"$$HEX23$$1a04120420003204200016041804200041044204300442044304410420001e0442043b043e04360435043d043e04$$ENDHEX$$".
	if NVL(dw_list.object.state_reversat[ll_row], 0) = 2 then
		
		ll_com_id = dw_list.object.com_id[ll_row]

		update dbo.correct_data set
			purpose = '$$HEX15$$1a0412042000320420001604180420004104420430044204430441042000$$ENDHEX$$"$$HEX8$$1e0442043b043e04360435043d043e04$$ENDHEX$$"'
		where com_id in (:ll_com_id /*, :ll_correct_com_id*/)
		using sqlca;	

	end if
	*/
	li_res = NVL(dw_list.object.state_reversat[ll_row], 0)
	// $$HEX35$$1e044204310438044004300435043c04200042043e043b044c043a043e042000430442043204350440043604340435043d043d044b0435042000370430043f04380441043804$$ENDHEX$$, $$HEX20$$3d043504200032043a043b044e04470435043d043d044b04350420003204200030043a0442044b04$$ENDHEX$$-$$HEX6$$3e0442044704350442044b04$$ENDHEX$$
	// SYBASE-11823 $$HEX57$$12043e0437043d0430043304400430043604340435043d043804350420003f043e0441044004350434043d0438043a043e04320420003f043e04370438044604380438042000210422041e0420041d041e04200034043b044f0420001a0412042000310440043e043a04350440043e043204$$ENDHEX$$.
	// $$HEX12$$11043e04330430043a043e04320441043a04380439042000$$ENDHEX$$11.03.2024 $$HEX16$$34043e0431043004320438043b042000430441043b043e043204380435042000$$ENDHEX$$state_reversat <> 2 - $$HEX12$$1d04150420001e042204110418042004100422042c042000$$ENDHEX$$($$HEX19$$3d043504200032043a043b044e044704300442044c042000320420003e044204470451044204$$ENDHEX$$) $$HEX8$$3a043e043c0438044104410438043804$$ENDHEX$$, $$HEX35$$38043c0435044e044904380435042000320420003604430440043d0430043b0435042000380437043c0435043d0435043d043804390420004104420430044204430441042000$$ENDHEX$$"$$HEX8$$1e0442043b043e04360435043d043e04$$ENDHEX$$".
	IF (dw_list.object.state[ll_row] = 'A' or dw_list.object.state[ll_row] = 'D') and NVL(dw_list.object.rep_id[ll_row], -1) <= 0 and NVL(dw_list.object.state_reversat[ll_row], 0) <> 2 THEN 
		
		//----------------------------------------------------------------------------------------------------------------
		// SYBASE-4860 $$HEX56$$14043e043104300432043b0435043d043804350420003c043504450430043d04380437043c043004200032044b0432043e043404300420003e044804380431043e043a0420003f04400438042000330435043d0435044004300446043804380420003e04420447043504420430042000$$ENDHEX$$($$HEX26$$34043004420430042000430432043e043b044c043d0435043d0438044f04200041043e0442044004430434043d0438043a043004$$ENDHEX$$) $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 24.05.2018 $$HEX1$$3304$$ENDHEX$$.
		//$$HEX56$$1f0440043e043204350440044f0435043c0420003d04430436043d043e0420003b04380420003104430434043504420420003a043e043d04420440043e043b043b04380440043e043204300442044c04200034043004420443042000430432043e043b043d0435043d0438044f040900$$ENDHEX$$
		//----------------------------------------------------------------------------------------------------------------
		if	dw_list.object.com_type[ll_row] ='S' or dw_list.object.com_type[ll_row] ='E' then lb_check_work_date = true
		//----------------------------------------------------------------------------------------------------------------
		// SYBASE-3330 $$HEX33$$11043b043e043a04380440043e0432043a043004200032044b043f043b043004420420001a041204200013043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$.19.04.2016
		//----------------------------------------------------------------------------------------------------------------
		IF li_ignore_closed_period <> 1 THEN
			li_res = uf_check_closed_period(-1, dw_list.object.com_id[ll_row],  ls_error)
		ELSE
			li_res = 1
		END IF
		IF li_res  = -2   THEN   // $$HEX10$$1e044804380431043a0430042000110414042000$$ENDHEX$$- $$HEX29$$3f04400435043a04400430044904300435043c0420004004300431043e0442044304200041042000370430043f0440043e04410430043c043804$$ENDHEX$$
			ls_error =  ls_error +  "~r~r$$HEX30$$12044b043f043e043b043d0435043d043804350420003e043f0435044004300446043804380420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$" 
			GOTO ERROR_EXIT
		ELSEIF li_res  < 0 THEN
			ls_num_agreement =  dw_list.object.num_agreement[ll_row] 
			ld_com_sum =  dw_list.object.upd_com_sum[ll_row] 
			ld_paym_date =  dw_list.object.payment_date[ll_row] 
			IF li_ignore_closed_period =0  THEN
				IF MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", ls_error + '~r'  +ls_num_agreement +', $$HEX3$$1a0412042000$$ENDHEX$$' + & 
												   string(ld_com_sum, '#,##0.00') + '$$HEX3$$400443043104$$ENDHEX$$. $$HEX3$$3e0442042000$$ENDHEX$$' + & 
												   string(ld_paym_date, 'dd.mm.yyyy') +  & 
													"~r~r$$HEX34$$12043a043b044e044704300442044c0420003f043e0434043e0431043d044b04350420003a043e043c04380441044104380438042000320420003e044204470435044204$$ENDHEX$$?", Question!, YesNo!)  = 1 THEN 
					li_ignore_closed_period = 1
				ELSE
					li_ignore_closed_period = -1
				END IF
			END IF
			IF li_ignore_closed_period = -1 THEN
				ll_closed_count = ll_closed_count + 1  // $$HEX3$$3a043e043b04$$ENDHEX$$-$$HEX25$$32043e04200031043b043e043a04380440043e04320430043d043d044b04450420003a043e043c0438044104410438043904$$ENDHEX$$
				IF ll_closed_count <= 20 THEN
					ls_closed_period_info = ls_closed_period_info + '~r'  +ls_num_agreement +', $$HEX3$$1a0412042000$$ENDHEX$$' + & 
												   string(ld_com_sum, '#,##0.00') + '$$HEX3$$400443043104$$ENDHEX$$. $$HEX3$$3e0442042000$$ENDHEX$$' + & 
												   string(ld_paym_date, 'dd.mm.yyyy')
				END IF
			END IF
		END IF
		
		//mol sy-15074
		//SUPRT-13419 AIS - $$HEX32$$320420003e04420447043504420420003d043504200034043e043104300432043b044f044e04420441044f0420003a043e043c04380441044104380438042000$$ENDHEX$$3881546  2025-06-19 $$HEX10$$21044304400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX22$$180441043f044004300432043b0435043d0420003a043e0434042000370430043f0440043e04410430042000$$ENDHEX$$($$HEX13$$43043104400430043b0420003a04300432044b0447043a043804$$ENDHEX$$), $$HEX18$$34043e043104300432043b0435043d0420003a043e043d04420440043e043b044c042000$$ENDHEX$$SQLCode
		ld_com_id = dw_list.object.com_id[ll_row]
		  SELECT ais_commission.prior_rep_id,   
					ais_commission.bill_id  
			 INTO :ld_prior_rep_id,   
					:ld_bill_id  
			 FROM ais_commission  
			WHERE ais_commission.com_id = :ld_com_id using sqlca;
			if sqlca.SQLCode < 0 then 
				dw_list.SetItem (ll_row, "comment", '$$HEX98$$1e044804380431043a043004200032044b043f043e043b043d0435043d0438044f042000370430043f0440043e044104300420001f04400438043d04300434043b04350436043804420420003b04380420003a043e043c0438044104410438044f0420003f044004350434043204300440043804420435043b044c043d043e043c044304200030043a0442044304200038043b0438042000410447043504420443042000420438043f043004200032043704300438043c043e0437043004470451044204$$ENDHEX$$!')
				GOTO NEXT_ROW
			end if
			if nvl(ld_prior_rep_id,0) <>0 or nvl(ld_bill_id,0) <>0 then
				dw_list.SetItem (ll_row, "comment", '$$HEX19$$120420003e04420447045104420420003d043504200032043a043b044e044704300435043c04$$ENDHEX$$. $$HEX60$$1f04400438043d04300434043b04350436043804420420003f044004350434043204300440043804420435043b044c043d043e043c044304200030043a0442044304200038043b0438042000410447043504420443042000420438043f043004200032043704300438043c043e0437043004470451044204$$ENDHEX$$!')
				GOTO NEXT_ROW
			end if
		//----------------------------------------------------------------------------------------------------------------		
		
		IF li_res = 1 or li_ignore_closed_period   = 1 THEN  // SYBASE-3330 $$HEX63$$1d0435044204200031043b043e043a04380440043e0432043a04380420003d043004200032044b043f043b0430044204430420001a041204200038043b04380420003504410442044c04200040043004370440043504480435043d04380435042000300434043c0438043d043804410442044004300442043e0440043004$$ENDHEX$$
			//SYBASE-7595 2021-01-07 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX3$$100418042104$$ENDHEX$$. $$HEX23$$1f0440043e043204350440043a043004200037043d043004470435043d0438044f0420003f043e043b044f042000$$ENDHEX$$"$$HEX8$$1e0440043804330438043d0430043b04$$ENDHEX$$" $$HEX4$$3204200010041404$$ENDHEX$$/$$HEX24$$1404210420003f04400438042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$
			//$$HEX34$$170430043d043e0432043e0420003f043504400435044704380442044b043204300435043c04200037043d043004470435043d043804350420003f043e043b044f042000$$ENDHEX$$
			ls_update_foundation = dw_list.GetItemString(ll_row, "update_foundation")
			if pos(ls_update_foundation, "$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>", 1) > 1 or pos(ls_update_foundation, "$$HEX18$$40043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>", 1) > 1 then
				//$$HEX26$$120420003a043e043c043804410441043804380420003504410442044c04200043043f043e043c0438043d0430043d0438043504$$ENDHEX$$, $$HEX20$$470442043e0420001e0440043804330438043d0430043b0420003d04350420004104340430043d04$$ENDHEX$$
				//$$HEX13$$150441043b0438042000330430043b043e0447043a0430042000$$ENDHEX$$"$$HEX26$$12043a043b044e04470430044f0420001a0412042000310435043704200020003e0440043804330438043d0430043b043e043204$$ENDHEX$$" $$HEX7$$30043a044204380432043d043004$$ENDHEX$$, $$HEX25$$42043e04200037043d043004470435043d043804350420003f043e043b044f0420001e0440043804330438043d0430043b04$$ENDHEX$$=$$HEX63$$1d04350420004104340430043d042000380433043d043e0440043804400443043504420441044f04200038042000320441043504200032044b043104400430043d043d044b04350420001a041204200034043e043b0436043d044b0420003f043e043f043004410442044c042000320420003e0442044704350442044b04$$ENDHEX$$.
				if cbx_ignore_original.checked then 
					//$$HEX17$$1f044204380447043a04300420003f043e0441044204300432043b0435043d043004$$ENDHEX$$, $$HEX18$$380433043d043e04400438044004430435043c0420003e044804380431043a0438042000$$ENDHEX$$"<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>" $$HEX2$$38042000$$ENDHEX$$"<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>"
				else
					//$$HEX7$$1f044204380447043a0438042000$$ENDHEX$$"$$HEX26$$12043a043b044e04470430044f0420001a0412042000310435043704200020003e0440043804330438043d0430043b043e043204$$ENDHEX$$" $$HEX3$$3d0435044204$$ENDHEX$$, $$HEX32$$4d044204430420003a043e043c0438044104410438044e042000320420003e04420447045104420420003d043504200032043a043b044e044704300435043c04$$ENDHEX$$.
					GOTO NEXT_ROW
				end if
			end if	
			ll_r = lds_com.InsertRow(0)
			if ll_r <= 0  then
				ls_error = "$$HEX48$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$. $$HEX14$$1a043e043f04380440043e04320430043d0438043504200032042000$$ENDHEX$$DS."
				GOTO ERROR_EXIT
			end if
			lds_com.SetItem(ll_r, "com_id", dw_list.object.com_id[ll_row])
			lds_com.SetItem(ll_r, "com_type", dw_list.object.com_type[ll_row])
			lds_com.SetItem(ll_r, "recep_name", dw_list.object.recep_name[ll_row])
			//lds_com.SetItem(ll_r, "entity_id", dw_list.object.entity_id[ll_row])
			//$$HEX67$$170430043f043e043b043d0438043c042000400435043a04320438043704380442044b04200034043b044f0420003f0440043e043204350440043a04380420003404300442044b042000430432043e043b044c043d0435043d0438044f04200048044204300442043d044b044504200041043e0442044004430434043d0438043a043e043204$$ENDHEX$$
			if	dw_list.object.com_type[ll_row] ='S' or dw_list.object.com_type[ll_row] ='E' then
				lds_com.SetItem(ll_r, "entity_name", dw_list.object.sale_name[ll_row])
				//lds_com.SetItem(ll_r, "entity_id", dw_list.object.entity_id[ll_row])
				lds_com.SetItem(ll_r, "work_date_to", dw_list.object.work_date_to[ll_row])
			end if
			IF  dw_list.object.com_type[ll_row] = 'A' THEN
				IF NVL(dw_list.object.b2b_policy[ll_row], "NO") = "YES" THEN
					lds_com.SetItem(ll_r, "b2b", 1)
				ELSE
					lds_com.SetItem(ll_r, "b2b", 0)
				END IF	
			ELSE
				lds_com.SetItem(ll_r, "b2b", 0)
			END IF
//$$HEX16$$34043b044f0420003304400443043f043f04420440043e0432043a0438042000$$ENDHEX$$6 ($$HEX12$$3f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$) $$HEX41$$41043e044504400430043d044f0435043c0420003f043e043a0440044b044204380435042000380420003a043e043d04420440043004330435043d0442043004200014043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 20.08.2024 SYBASE-14769
			if ll_group = 6 then
				lds_com.SetItem(ll_r, "entity_id", ld_entity_id) 
				
				if ls_cover_name_list = '$$HEX13$$1004320442043e043c043004420438044704350441043a043804$$ENDHEX$$' then
					lds_com.SetItem(ll_r, "cover_name", ls_cover_name_list_by_entity) 
				else
					lds_com.SetItem(ll_r, "cover_name", ls_cover_name_list) 
				end if	// ls_cover_name_list = '$$HEX13$$1004320442043e043c043004420438044704350441043a043804$$ENDHEX$$' 			
			end if	// ll_group = 6 
			lds_com.SetItem(ll_r, "spid",ll_spid)
		END IF
		
	END IF
	NEXT_ROW:
	ll_row = dw_list.GetSelectedRow(ll_row)
LOOP
ll_rowcount = lds_com.rowcount() 

if ll_group = 6 and ll_rowcount = 0 then
	if li_check_group_6_sum = 0 then
		ls_error =  '$$HEX47$$1d043504200032044b043104400430043d043e0420003d04380420003e0434043d043e0433043e0420003f043e0441044004350434043d0438043a043004200038043704200041043f044004300432043e0447043d0438043a0430042000$$ENDHEX$$"$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$"!'
	else
		ls_error =  '$$HEX26$$1f043e0441044004350434043d0438043a043804200038043704200041043f044004300432043e0447043d0438043a0430042000$$ENDHEX$$"$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$" $$HEX43$$3d043504200038043c0435044e044204200034043504390441044204320443044904350433043e042000430441043b043e04320438044f0420003d0430042000340430044204430420003e0442044704350442043004$$ENDHEX$$!'
	end if
	//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
	GOTO ERROR_EXIT
end if

//ldt_report_start_dt = datetime (today (), now ())
select GetDate() INTO :ldt_report_start_dt from (select 'One' as 'X') T using sqlca;
ls_generation_step = "$$HEX18$$1a043e043f0438044004430435043c042000370430043f04380441043804200032042000$$ENDHEX$$DS. "
select GetDate() INTO :ldt_report_ready_dt from (select 'One' as 'X') T using sqlca;
insert dbo.ais_report_generate_log 
(id_group, grouping, our_subj_id, entity_id, system, recep_name, insure_kind, com_currency
	  , com_type, ag_id, flag_official, com_sum, rep_id, rep_sum, com_count, storno_sum
	  , info
	  , rep_number, sign_elec, id_dover, generation_auto
	  , report_ready_dt, rep_sum_new, storno_sum_new, spid, report_start_dt, register_operator, generation_start
	  , Report_time)
values (NULL, :ll_group, -1, -1, '%', NULL, NULL, NULL
	  , '%', NULL, NULL, NULL, NULL, NULL, :ll_rowcount, NULL
	  , " <$$HEX1$$2004$$ENDHEX$$:" + case 0 when 1 then "$$HEX9$$22043504410442043e0432044b0439042000$$ENDHEX$$" else Null end + case 0 when 0 then "$$HEX6$$2004430447043d043e043904$$ENDHEX$$" when 1 then "$$HEX7$$1004320442043e043c0430044204$$ENDHEX$$" end 
			+ "; $$HEX1$$1f04$$ENDHEX$$:" + "golden" + "; $$HEX1$$2104$$ENDHEX$$:" + "DB" + "; H:" + :ls_host_name + "; SP:" + :ls_generation_step + :ls_error + ">"
	  , NULL, -1, NULL, 0
	  , :ldt_report_ready_dt, NULL, NULL, :ll_spid, :ldt_report_start_dt, :ls_user_name, :ldt_generation_start
	  , convert(datetime, cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60/24)*24 as varchar(2))
					+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60)*60 as varchar(2))
					+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60)*60 as varchar(2))
					+ "." + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt) - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000)*1000 as varchar(3)), 20)
)
//from (select 'One' as 'X') T 
using sqlca; 
IF sqlca.sqlcode <> 0 THEN
	ls_error =  "$$HEX49$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e0432042000$$ENDHEX$$" + ls_generation_step + "~r" + sqlca.sqlerrtext
	//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
	GOTO ERROR_EXIT
END IF
sqlca.of_commit()

//----------------------------------------------------------------------------------------------------------------
// SYBASE-3330 $$HEX33$$11043b043e043a04380440043e0432043a043004200032044b043f043b043004420420001a041204200013043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$.19.04.2016
//----------------------------------------------------------------------------------------------------------------
IF ll_closed_count > 0 THEN 
	ls_error = '$$HEX25$$12044b043f043b0430044204300420001a04120420003704300431043b043e043a04380440043e04320430043d0430042000$$ENDHEX$$( $$HEX36$$3f043b04300442043504360438042000370430043a0440044b0442044b0445042000440438043d0430043d0441043e0432044b04450420003f043504400438043e0434043e043204$$ENDHEX$$), $$HEX13$$32044104350433043e042000370430043f043804410435043904$$ENDHEX$$: ' +string(ll_closed_count) + ls_closed_period_info
	IF ll_closed_count > 20 THEN ls_error = ls_error + ' $$HEX3$$380420004204$$ENDHEX$$.$$HEX1$$3404$$ENDHEX$$....'
	ll_rowcount = lds_com.rowcount() 
	IF ll_rowcount  = 0 THEN  GOTO ERROR_EXIT

	IF MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$",  ls_error + "~r~r$$HEX28$$1f0440043e0434043e043b043604380442044c042000330435043d04350440043004460438044e0420003e0442044704350442043e043204$$ENDHEX$$?", Question!, YEsNo!) <> 1 THEN
		ls_error = '$$HEX35$$130435043d04350440043004460438044f0420003e044104420430043d043e0432043b0435043d04300420003f043e043b044c0437043e0432043004420435043b0435043c04$$ENDHEX$$.'
		GOTO ERROR_EXIT
	ELSE
		//$$HEX9$$1e0431043d0443043b044f0435043c042000$$ENDHEX$$ls_error, $$HEX44$$420430043a0420003a0430043a0420003f043e043b044c0437043e0432043004420435043b044c04200040043504480438043b0420003f0440043e0434043e043b043604300442044c0420004004300431043e0442044304$$ENDHEX$$.
		ls_error = ""
	END IF
END IF
//----------------------------------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------------------------------------
// SYBASE-4860 $$HEX56$$14043e043104300432043b0435043d043804350420003c043504450430043d04380437043c043004200032044b0432043e043404300420003e044804380431043e043a0420003f04400438042000330435043d0435044004300446043804380420003e04420447043504420430042000$$ENDHEX$$($$HEX26$$34043004420430042000430432043e043b044c043d0435043d0438044f04200041043e0442044004430434043d0438043a043004$$ENDHEX$$) $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 24.05.2018 $$HEX1$$3304$$ENDHEX$$.
//$$HEX52$$1f0440043e043204350440044f0435043c0420003d0430043b0438044704380435042000430432043e043b0435043d043d044b044504200041043e0442044004430434043d0438043a043e0432042000380420003f0440043e0434043004320446043e0432040900$$ENDHEX$$
//$$HEX26$$1f043e04200040043504370443043b044c0442043004420430043c0420004304340430043b044f0435043c042000380437042000$$ENDHEX$$ds $$HEX21$$34043b044f04200041043e043704340430043d0438044f0420003a043e043c0438044104410438043904$$ENDHEX$$
//----------------------------------------------------------------------------------------------------------------

if lb_check_work_date then
	li_res = uf_check_work_date(ref lds_com)
	if li_res < 0 then
		ls_error = "$$HEX31$$1e044804380431043a04300420003f0440043e043204350440043a04380420003404300442044b042000430432043e043b044c043d0435043d0438044f04$$ENDHEX$$."
		GOTO ERROR_EXIT
	end if	
end if
//$$HEX17$$12044b0445043e043404200034043b044f0420003e0442043b04300434043a043804$$ENDHEX$$
//If Handle(GetApplication()) = 0 then return 0

//----------------------------------------------------------------------------------------------------------------
// $$HEX13$$1f0440043e043204350440044f0435043c0420003a043e043b04$$ENDHEX$$-$$HEX21$$32043e0420003e0442043e043104400430043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$
ll_rowcount = lds_com.rowcount() 
if ll_rowcount<= 0 then
	if ll_group = 6 then
		ls_error = "$$HEX56$$1e04420441044304420441044204320443044e0442042000340430043d043d044b043504200034043b044f04200044043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043e04320420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$.~r~n" + & 
		"$$HEX86$$1e0442044704350442044b0420003f043e0420003f043e043a0440044b04420438044f043c04200032043e0437043c043e0436043d043e042000410444043e0440043c04380440043e043204300442044c04200042043e043b044c043a043e04200034043b044f0420003f043e0441044004350434043d0438043a043e043204200038043704200041043f04380441043a043004200040043004370440043504480435043d043d044b044504$$ENDHEX$$."
	else
		ls_error = "$$HEX43$$1e04420441044304420441044204320443044e0442042000340430043d043d044b043504200034043b044f04200044043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043e043204$$ENDHEX$$."
	end if
	GOTO ERROR_EXIT
end if

//sqlca.usp_get_trancount( ld_trancount)
// $$HEX24$$270438044104420438043c0420003204400435043c0435043d043d0443044e0420004204300431043b04380446044304$$ENDHEX$$
//DELETE FROM user_commission_for_report WHERE spid = @@SPID using sqlca;
DELETE FROM user_commission_for_report WHERE spid = :ll_spid using sqlca;
IF sqlca.sqlcode <> 0 THEN
	ls_error =  "$$HEX48$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$. $$HEX25$$2304340430043b0435043d043804350420003f0435044004350434042000330435043d043504400430044604380435043904$$ENDHEX$$.~r" + sqlca.sqlerrtext
	//sqlca.of_rollback()	-- ROLLBACK $$HEX70$$37043404350441044c0420003104350441043f043e043b043504370435043d042000420430043a0420003a0430043a04200032044b043f043e043b043d044f043b04300441044c0420003f0440043e044104420430044f0420003e043f04350440043004460438044f042000410420003e0434043d043e04390420004204300431043b043804460435043904$$ENDHEX$$. 
	//$$HEX20$$1e043d04300420003b04380431043e04200032044b043f043e043b043d0438043b04300441044c04$$ENDHEX$$, $$HEX8$$3b04380431043e0420003d0435044204$$ENDHEX$$. $$HEX21$$150441043b04380420003f0440043e04380437043e0448043b04300420003e044804380431043a043004$$ENDHEX$$, $$HEX45$$42043e0420003d0438044704350433043e0420004104340435043b0430043d043e0420003d043504200031044b043b043e042000380420003e0442043a04300442044b043204300442044c0420003d0435044704350433043e04$$ENDHEX$$.
	//$$HEX74$$2204400430043d04370430043a04460438044f04200034043b044f04200041043e0432043c043504410442043d043e0433043e04200032044b0432043e043b043d0435043d0438044f04200041043b043504340443044e0449043504390420003e043f043504400430044604380438042000420443044204200042043e043604350420003d04350420003d04430436043d043004$$ENDHEX$$. $$HEX38$$2d044204380420003e043f0435044004300446043804380420003d0435042000370430043204380441044f04420420003e0434043d04300420003e044204200034044004430433043e043904$$ENDHEX$$.
	GOTO ERROR_EXIT
END IF

//sqlca.usp_get_trancount( ld_trancount)

// $$HEX38$$21043e044504400430043d044f0435043c0420003e0442043e043104400430043d043d044b0435042000340430043d043d044b04350420003d04300420004104350440043204350440042000$$ENDHEX$$($$HEX7$$32043e0420003204400435043c04$$ENDHEX$$. $$HEX8$$4204300431043b043804460443042000$$ENDHEX$$user_commission_for_report)
is_MicroHelp = "$$HEX37$$21043e044504400430043d044f0435043c0420003e0442043e043104400430043d043d044b0435042000340430043d043d044b04350420003d0430042000410435044004320435044004$$ENDHEX$$."
w_frame_ag.SetMicroHelp(is_MicroHelp)
//ldt_report_start_dt = datetime (today (), now ())
select GetDate() INTO :ldt_report_start_dt from (select 'One' as 'X') T using sqlca;
IF lds_com.update(TRUE, TRUE) <> 1 THEN
	ls_error =  "$$HEX48$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$. $$HEX26$$21043e044504400430043d044f0435043c042000340430043d043d044b04350420003d0430042000410435044004320435044004$$ENDHEX$$. ~r" + sqlca.sqlerrtext
	//sqlca.of_rollback()	-- ROLLBACK $$HEX70$$37043404350441044c0420003104350441043f043e043b043504370435043d042000420430043a0420003a0430043a04200032044b043f043e043b043d044f043b04300441044c0420003f0440043e044104420430044f0420003e043f04350440043004460438044f042000410420003e0434043d043e04390420004204300431043b043804460435043904$$ENDHEX$$. 
	//$$HEX20$$1e043d04300420003b04380431043e04200032044b043f043e043b043d0438043b04300441044c04$$ENDHEX$$, $$HEX8$$3b04380431043e0420003d0435044204$$ENDHEX$$. $$HEX21$$150441043b04380420003f0440043e04380437043e0448043b04300420003e044804380431043a043004$$ENDHEX$$, $$HEX45$$42043e0420003d0438044704350433043e0420004104340435043b0430043d043e0420003d043504200031044b043b043e042000380420003e0442043a04300442044b043204300442044c0420003d0435044704350433043e04$$ENDHEX$$.
	GOTO ERROR_EXIT
END IF
// $$HEX21$$170430043a0440044b043204300435043c0420004204400430043d04370430043a04460438044e040900$$ENDHEX$$//$$HEX32$$150441043b0438042000320420003d043004470430043b0435042000440443043d043a0446043804380420003f043e044104420430043204380442044c042000$$ENDHEX$$sqlca.AutoCommit = TRUE, $$HEX23$$42043e0420004104420440043e043a04300420003d0438043604350420003d04350420003d04430436043d043004$$ENDHEX$$.
sqlca.of_commit()		//$$HEX16$$1d0430042000320441044f043a0438043904200041043b044304470430043904$$ENDHEX$$, $$HEX19$$3004200042043e04200041043b0435044204300435044204200038043d043e04330434043004$$ENDHEX$$.

ls_generation_step = "$$HEX26$$21043e044504400430043d044f0435043c042000340430043d043d044b04350420003d0430042000410435044004320435044004$$ENDHEX$$. "
select GetDate() INTO :ldt_report_ready_dt from (select 'One' as 'X') T using sqlca;
insert dbo.ais_report_generate_log 
(id_group, grouping, our_subj_id, entity_id, system, recep_name, insure_kind, com_currency
	  , com_type, ag_id, flag_official, com_sum, rep_id, rep_sum, com_count, storno_sum
	  , info
	  , rep_number, sign_elec, id_dover, generation_auto
	  , report_ready_dt, rep_sum_new, storno_sum_new, spid, report_start_dt, register_operator, generation_start
	  , Report_time)
values (NULL, :ll_group, -1, -1, '%', NULL, NULL, NULL
	  , '%', NULL, NULL, NULL, NULL, NULL, :ll_rowcount, NULL
	  , " <$$HEX1$$2004$$ENDHEX$$:" + case 0 when 1 then "$$HEX9$$22043504410442043e0432044b0439042000$$ENDHEX$$" else Null end + case 0 when 0 then "$$HEX6$$2004430447043d043e043904$$ENDHEX$$" when 1 then "$$HEX7$$1004320442043e043c0430044204$$ENDHEX$$" end 
			+ "; $$HEX1$$1f04$$ENDHEX$$:" + "golden" + "; $$HEX1$$2104$$ENDHEX$$:" + "DB" + "; H:" + :ls_host_name + "; SP:" + :ls_generation_step + :ls_error + ">"
	  , NULL, -1, NULL, 0
	  , :ldt_report_ready_dt, NULL, NULL, :ll_spid, :ldt_report_start_dt, :ls_user_name, :ldt_generation_start
	  , convert(datetime, cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60/24)*24 as varchar(2))
					+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60)*60 as varchar(2))
					+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60)*60 as varchar(2))
					+ "." + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt) - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000)*1000 as varchar(3)), 20)
)
//from (select 'One' as 'X') T 
using sqlca; 
IF sqlca.sqlcode <> 0 THEN
	ls_error =  "$$HEX49$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e0432042000$$ENDHEX$$" + ls_generation_step + "~r" + sqlca.sqlerrtext
	//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
	GOTO ERROR_EXIT
END IF
sqlca.of_commit()

//----------------------------------------------------------------------------------------------------------------------------
//  $$HEX16$$24043e0440043c04380440043e04320430043d04380435042000380441044504$$ENDHEX$$.$$HEX16$$340430043d043d044b044504200037043004320435044004480435043d043e04$$ENDHEX$$
//----------------------------------------------------------------------------------------------------------------------------
//sqlca.usp_get_trancount( ld_trancount)

//----------------------------------------------------------------------------------------------------------------------------
//		$$HEX15$$130415041d04150420041004260418042f04200010041a0422041e041204$$ENDHEX$$-$$HEX7$$1e0422042704150422041e041204$$ENDHEX$$
//----------------------------------------------------------------------------------------------------------------------------
// $$HEX8$$21043e0437043404300435043c042000$$ENDHEX$$datastore $$HEX22$$4104200040043504370443043b044c0442043004420430043c04380420004004300441044704350442043004$$ENDHEX$$, $$HEX28$$3e043d043e04200020003f043e044104420440043e0435043d043e0420003d04300420003f0440043e044604350434044304400435042000$$ENDHEX$$usp_generate_report_2013,
// $$HEX47$$320420003a043e0442043e0440043e043904200032044b043f043e043b043d044f043504420441044f0420003f0440043e044604350434044304400430042000330435043d04350440043004460438043804200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$.
// $$HEX13$$12043e0437043204400430044904300435043c044b0439042000$$ENDHEX$$recordset - $$HEX26$$40043504370443043b044c0442043004420420004004300431043e0442044b0420003f0440043e04460435043404430440044b04$$ENDHEX$$
//----------------------------------------------------------------------------------------------------------------------------
//SYBASE-9491 $$HEX5$$13044304400438043d04$$ENDHEX$$
//$$HEX22$$12044b043f043e043b043d044f043504420441044f0420003f0440043e044604350434044304400430042000$$ENDHEX$$dbo.usp_generate_report_2020_9490 $$HEX34$$410420003304400443043f043f04380440043e0432043a043e04390420003f043e042000440438043b04380430043b0430043c04200032043c043504410442043e042000$$ENDHEX$$
// dbo.usp_generate_report_2020
lds_result = CREATE datastore
lds_result.DataObject =  'd_ds_generate_report_result_9490'		
lds_result.SetTransObject(sqlca)

// $$HEX26$$21043e044504400430043d044f0435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit	//$$HEX39$$2d0442043e04200031044b043b043e0420004104340435043b0430043d043e04200032042000410430043c043e043c0420003d043004470430043b0435042000440443043d043a04460438043804$$ENDHEX$$.
//lb_autocommit = sqlca.AutoCommit
//sqlca.AutoCommit = TRUE

//sqlca.usp_get_trancount( ld_trancount)

// $$HEX26$$21043e04310441044204320435043d043d043e042000330435043d04350440043004460438044f04200030043a0442043e043204$$ENDHEX$$-$$HEX8$$3e0442044704350442043e0432042000$$ENDHEX$$($$HEX24$$32044b043f043e043b043d044f043504420441044f042000320420003f0440043e044604350434044304400435042000$$ENDHEX$$usp_generate_report_2013 $$HEX4$$34043b044f042000$$ENDHEX$$lds_result (d_ds_generate_report_result_9490)
is_MicroHelp = "$$HEX26$$21043e04310441044204320435043d043d043e042000330435043d04350440043004460438044f04200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$."
w_frame_ag.SetMicroHelp(is_MicroHelp)

//ldt_report_start_dt = datetime (today (), now ())
select GetDate() INTO :ldt_report_start_dt from (select 'One' as 'X') T using sqlca;
ls_generation_step = "$$HEX26$$21043e04310441044204320435043d043d043e042000330435043d04350440043004460438044f04200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$. $$HEX6$$1d043004470430043b043e04$$ENDHEX$$. "
select GetDate() INTO :ldt_report_ready_dt from (select 'One' as 'X') T using sqlca;
insert dbo.ais_report_generate_log 
(id_group, grouping, our_subj_id, entity_id, system, recep_name, insure_kind, com_currency
	  , com_type, ag_id, flag_official, com_sum, rep_id, rep_sum, com_count, storno_sum
	  , info
	  , rep_number, sign_elec, id_dover, generation_auto
	  , report_ready_dt, rep_sum_new, storno_sum_new, spid, report_start_dt, register_operator, generation_start
	  , Report_time)
values (NULL, :ll_group, -1, -1, '%', NULL, NULL, NULL
	  , '%', NULL, NULL, NULL, NULL, NULL, :ll_rowcount, NULL
	  , " <$$HEX1$$2004$$ENDHEX$$:" + case 0 when 1 then "$$HEX9$$22043504410442043e0432044b0439042000$$ENDHEX$$" else Null end + case 0 when 0 then "$$HEX6$$2004430447043d043e043904$$ENDHEX$$" when 1 then "$$HEX7$$1004320442043e043c0430044204$$ENDHEX$$" end 
			+ "; $$HEX1$$1f04$$ENDHEX$$:" + "golden" + "; $$HEX1$$2104$$ENDHEX$$:" + "DB" + "; H:" + :ls_host_name + "; SP:" + :ls_generation_step + :ls_error + ">"
	  , NULL, -1, NULL, 0
	  , :ldt_report_ready_dt, NULL, NULL, :ll_spid, :ldt_report_start_dt, :ls_user_name, :ldt_generation_start
	  , convert(datetime, cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60/24)*24 as varchar(2))
					+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60)*60 as varchar(2))
					+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60)*60 as varchar(2))
					+ "." + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt) - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000)*1000 as varchar(3)), 20)
)
//from (select 'One' as 'X') T 
using sqlca; 
IF sqlca.sqlcode <> 0 THEN
	ls_error =  "$$HEX49$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e0432042000$$ENDHEX$$" + ls_generation_step + "~r" + sqlca.sqlerrtext
	//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
	GOTO ERROR_EXIT
END IF
sqlca.of_commit()

// $$HEX57$$2204400430043d04370430043a04460438044f0420003e0442043a0440044b04320430043504420441044f04200038042000370430043a0440044b04320430043504420441044f042000320420004504400430043d0438043c043e04390420003f0440043e04460435043404430440043504$$ENDHEX$$.
li_debug = 0
//$$HEX4$$1f04400438042000$$ENDHEX$$li_debug = 0 @spid = ll_spid = 10 $$HEX51$$3f0435044004350434043004510442042000320420003f0440043e0446043504340443044004430420003f044004380437043d0430043a042000370430043f04430441043a04300420003804370420004d0442043e0433043e0420003e043a043d0430042000$$ENDHEX$$"$$HEX26$$12043e0437043d0430043304400430043604340435043d043804350420003f043e0441044004350434043d0438043a043e043204$$ENDHEX$$", $$HEX40$$37043d043004470435043d04380435042000410430043c043e0433043e0420003e043f0440043504340435043b044f043504420441044f042000320420003f0440043e04460435043404430440043504$$ENDHEX$$
//$$HEX4$$1f04400438042000$$ENDHEX$$li_debug = 1 @spid = ll_spid $$HEX30$$3f0435044004350434043004510442042000320420003f0440043e04460435043404430440044304200037043d043004470435043d04380435042000$$ENDHEX$$spid, $$HEX38$$470442043e0431044b042000370430043f04430441044204380442044c0420003504510420004004430447043a0430043c04380420003804370420001004400442043804370430043d043004$$ENDHEX$$
if li_debug = 0 then 
	ll_spid_db = ll_spid
	ll_spid = 10
	//$$HEX56$$1f0435044004350434043004340438043c0420003204400435043c044f0420003d043004470430043b0430042000330435043d0435044004300446043804380420003e0442044704510442043e0432042000320420003e043a043d04350420003a043e043c0438044104410438043904$$ENDHEX$$.
	ls_user_rep_number = string(ldt_generation_start, "yyyy-mm-dd hh:mm:ss.fff") + "#" + ls_user_rep_number			//16.06.2021 19:57:57.473
end if

//SYBASE-9490 Gurin
//ld_company_id $$HEX20$$3c043e04360435044204200038043c04350442044c04200037043d043004470435043d0438043504$$ENDHEX$$:
//	-1 $$HEX14$$3b044e04310430044f0420003a043e043c043f0430043d0438044f04$$ENDHEX$$
//	-2 $$HEX26$$32044b043104400430043d043e0420003d04350441043a043e043b044c043a043e0420003a043e043c043f0430043d0438043904$$ENDHEX$$
// $$HEX55$$3b044e0431043e04350420003f043e043b043e0436043804420435043b044c043d043e04350420004704380441043b043e0420003e0437043d0430044704300435044204200032044b044b043104400430043d043d0443044e0420003a043e043c043f0430043d0438044e042000$$ENDHEX$$($$HEX6$$440438043b04380430043b04$$ENDHEX$$) 
// $$HEX45$$150441043b0438042000320420003e043a043d0435042000130435043d04350440043004460438044f0420003e0442044704350442043e04320420003204350440043d0443043b043e0441044c0420003f043e043b0435042000$$ENDHEX$$"$$HEX20$$1104350437042000430447043504420430042000440438043b04380430043b04300420001a041204$$ENDHEX$$" $$HEX13$$41043e04200037043d043004470435043d04380435043c042000$$ENDHEX$$1, 
// $$HEX36$$42043e042000320420003f0440043e044104350434044304400435042000380441043f043e043b044c043704430435043c04200032044b043104400430043d043d043e0435042000$$ENDHEX$$ld_company_id $$HEX15$$34043b044f0420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$
IF dw_list.inv_parmlinkage.of_getparmvalue("all_filials", la_value) = 1 THEN
	ldc_all_filials = nvl(Dec(la_value),0) 
END IF

IF ll_group > 0 AND ldc_all_filials = 0 THEN		
	ld_company_id = 0
ELSE
	IF ldc_all_filials = 1 THEN
		IF dw_list.inv_parmlinkage.of_getparmvalue("company_id", la_value) = 1 THEN
			ld_company_id = Dec(la_value)
		END IF
	END IF
END IF

//string ls
//ls = 'company_id = ' + String(ld_company_id) + '~r' + ' ll_group = ' + String(ll_group) + '~r' + 'ld_rep_id = ' + String(ld_rep_id) + '~r' + 'user_rep_number = ' + String(ls_user_rep_number) + '~r' + 'SPID = ' + String(ll_spid)
//MessageBox('SPID' ,ls)
//return 0
//ll_rowcount = lds_result.Retrieve(ld_company_id,  ll_group, ld_rep_id, ls_user_rep_number, 1, li_flag_external, li_debug, ll_spid, ls_cover_name_list)
	ll_rowcount = lds_result.Retrieve(ld_company_id,  ll_group, ld_rep_id, ls_user_rep_number, 1, li_flag_external, li_debug, ll_spid, ls_cover_name_list)
	f_dwdebug(lds_result)

//ll_rowcount = lds_result.rowcount( )		//$$HEX22$$2104470438044204300435043c0420004704380441043b043e0420004104420440043e043a04200032042000$$ENDHEX$$DS, lds_result.Retrieve $$HEX11$$32043e04370432044004300449043004350442042000$$ENDHEX$$-1
// $$HEX7$$1f043e04470438043d0438043b04$$ENDHEX$$, $$HEX38$$320420003f0440043e04460435043404430440043504200031044b043b04300420003d0435043a0440043804420438044704350441043a0430044f0420003e044804380431043a0430042000$$ENDHEX$$- $$HEX39$$43043a043004370430043d0420003d043504410443044904350441044204320443044e04490438043904200038043d04340435043a04410420003a0420004204300431043b043804460435042000$$ENDHEX$$ais_commissions idx_com_id - $$HEX15$$370430043c0435043d0438043b042000350433043e0420003d0430042000$$ENDHEX$$PK_ais_commission.
//ll_rowcount - $$HEX30$$4104420430043b04300420003f043e043b0443044704300442044c0420004704380441043b043e04200020004104420440043e043a04200032042000$$ENDHEX$$lds_result
//execute dbo.usp_generate_report_2013
//@our_subj_id, 			numeric(10, 0)				ld_company_id				-- ID $$HEX21$$3a043e043c043f0430043d043804380420003f043e04200043043c043e043b04470430043d0438044e04$$ENDHEX$$
//@grouping, 				int = 0,                     	ll_group						-- $$HEX15$$220438043f0420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$:
//@rep_id, 					numeric(10, 0) = NULL	ld_rep_id						-- ID  $$HEX20$$410443044904350441044204320443044e044904350433043e0420003e0442044704350442043004$$ENDHEX$$, $$HEX30$$320420003a043e0442043e0440044b043904200031044304340443044204200034043e043104300432043b0435043d044b0420001a04120420002000$$ENDHEX$$($$HEX12$$42043e043b044c043a043e04200034043b044f0420002000$$ENDHEX$$@grouping = 0)
//@user_rep_number		varchar(32) = NULL		ls_user_rep_number		-- $$HEX12$$1d043e043c043504400420003e0442044704350442043004$$ENDHEX$$, $$HEX23$$37043004340430043d043d044b04390420003f043e043b044c0437043e0432043004420435043b0435043c042000$$ENDHEX$$($$HEX12$$42043e043b044c043a043e04200034043b044f0420002000$$ENDHEX$$@grouping = 3)
//@include_storno			int = 1						1                 				-- $$HEX43$$3f044004380437043d0430043a042000200032043a043b044e04470435043d0438044f0420003204200030043a0442044b042000410442043e0440043d04380440043e04320430043d043d044b04450420001a041204$$ENDHEX$$
//@flag_external			int = 0                   		li_flag_external				-- $$HEX37$$3f044004380437043d0430043a042000370430043f043e043b043d0435043d0438044f0420003d043e043c043504400430042000380420003404300442044b04200030043a0442043004$$ENDHEX$$. SYBASE-7122 2020-09-29 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 
//@debug 					int = NULL                     0								-- $$HEX5$$20043504360438043c04$$ENDHEX$$: $$HEX8$$3e0442043b04300434043a0438042000$$ENDHEX$$@debug = 1; NULL $$HEX4$$38043b0438042000$$ENDHEX$$0 - $$HEX13$$4004300431043e04470438043904200040043504360438043c04$$ENDHEX$$; 55 - $$HEX32$$3004320442043e043c043004420438044704350441043a0430044f042000330435043d04350440043004460438044f0420003e0442044704510442043e043204$$ENDHEX$$.
//@spid 						int = NULL                     Null							-- $$HEX25$$22043e043b044c043a043e04200034043b044f04200040043504360438043c04300420003e0442043b04300434043a043804$$ENDHEX$$, $$HEX9$$37043d043004470435043d04380435042000$$ENDHEX$$@spid $$HEX37$$3c043e0436043d043e0420003f043504400435043404300442044c042000470435044004350437042000320445043e0434043d043e04390420003f043004400430043c04350442044004$$ENDHEX$$, $$HEX12$$38043d04300447043504200031043504400451043c042000$$ENDHEX$$@@SPID

// -- $$HEX15$$220438043f0420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$:
// --      0  - $$HEX11$$3e044204410443044204410442043204430435044204$$ENDHEX$$, $$HEX30$$32043a043b044e04470435043d0438043504200032042000410443044904350441044204320443044e0449043804390420003e044204470435044204$$ENDHEX$$
// $$HEX14$$21044204300440044b0439042000320430044004380430043d044204$$ENDHEX$$.
// --      1  - $$HEX23$$3304400443043f043f04380440043e0432043a04300420003f043e0420003a043e043c043f0430043d0438043804$$ENDHEX$$, $$HEX10$$3f043e0441044004350434043d0438043a044304$$ENDHEX$$, $$HEX7$$410438044104420435043c043504$$ENDHEX$$, $$HEX16$$32043804340443042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$, $$HEX6$$320430043b044e0442043504$$ENDHEX$$, $$HEX7$$420438043f04430420001a041204$$ENDHEX$$, $$HEX2$$30043304$$ENDHEX$$.$$HEX8$$34043e0433043e0432043e0440044304$$ENDHEX$$
// --      2  - $$HEX23$$3304400443043f043f04380440043e0432043a04300420003f043e0420003a043e043c043f0430043d0438043804$$ENDHEX$$, $$HEX10$$3f043e0441044004350434043d0438043a044304$$ENDHEX$$, $$HEX6$$320430043b044e0442043504$$ENDHEX$$, $$HEX7$$420438043f04430420001a041204$$ENDHEX$$
// --      3  - $$HEX23$$3304400443043f043f04380440043e0432043a04300420003f043e0420003a043e043c043f0430043d0438043804$$ENDHEX$$, $$HEX6$$320430043b044e0442043504$$ENDHEX$$, $$HEX7$$420438043f04430420001a041204$$ENDHEX$$
//
// $$HEX13$$1d043e0432044b0439042000320430044004380430043d044204$$ENDHEX$$.
//1		$$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$, $$HEX8$$410438044104420435043c0430043c04$$ENDHEX$$, $$HEX29$$34043e0433043e0432043e04400430043c0420003804200032043804340430043c042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$
//2		$$HEX26$$3f043e0420003f043e0441044004350434043d0438043a0430043c0420003804200034043e0433043e0432043e04400430043c04$$ENDHEX$$
//3		$$HEX15$$31043504370420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$
//4		$$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$, $$HEX8$$410438044104420435043c0430043c04$$ENDHEX$$, $$HEX9$$34043e0433043e0432043e04400430043c04$$ENDHEX$$, $$HEX34$$32043804340430043c042000410442044004300445043e04320430043d0438044f042000380420003a0430043d0430043b0430043c0420003f0440043e04340430043604$$ENDHEX$$
//5		$$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$, $$HEX20$$410438044104420435043c0430043c0420003804200034043e0433043e0432043e04400430043c04$$ENDHEX$$
//
//$$HEX35$$220435043f04350440044c0420004d0442043e04200041043e043e0442043204350442044104420432044304420420003f043004400430043c0435044204400430043c042000$$ENDHEX$$DW - $$HEX16$$3c043e0436043d043e0420003a043e0434042000430431044004300442044c04$$ENDHEX$$!
//this.SetValue("rep_group", 1, "$$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$, $$HEX8$$410438044104420435043c0430043c04$$ENDHEX$$, $$HEX9$$34043e0433043e0432043e04400430043c04$$ENDHEX$$, $$HEX34$$32043804340430043c042000410442044004300445043e04320430043d0438044f042000380420003a0430043d0430043b0430043c0420003f0440043e04340430043604$$ENDHEX$$~t4")
//this.SetValue("rep_group", 2, "$$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$, $$HEX8$$410438044104420435043c0430043c04$$ENDHEX$$, $$HEX29$$34043e0433043e0432043e04400430043c0420003804200032043804340430043c042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$~t1")
//this.SetValue("rep_group", 3, "$$HEX26$$3f043e0420003f043e0441044004350434043d0438043a0430043c0420003804200034043e0433043e0432043e04400430043c04$$ENDHEX$$~t2")
//this.SetValue("rep_group", 4, "$$HEX15$$31043504370420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$~t3") 	// SYBASE-2796 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 20.04.2015 
//this.SetValue("rep_group", 5, "$$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$, $$HEX20$$410438044104420435043c0430043c0420003804200034043e0433043e0432043e04400430043c04$$ENDHEX$$~t5")

//@include_storno int = 1                 -- $$HEX43$$3f044004380437043d0430043a042000200032043a043b044e04470435043d0438044f0420003204200030043a0442044b042000410442043e0440043d04380440043e04320430043d043d044b04450420001a041204$$ENDHEX$$
is_MicroHelp = "$$HEX15$$130435043d04350440043004460438044f04200030043a0442043e043204$$ENDHEX$$-$$HEX17$$3e0442044704350442043e043204200037043004320435044004480435043d043004$$ENDHEX$$."
w_frame_ag.SetMicroHelp(is_MicroHelp)
//    ,system	varchar(3)
//    ,recep_name	varchar(32)
//    ,insure_kind	varchar(5)
//    ,com_currency	varchar(3)
//    ,com_type	char(1)

//ldt_report_start_dt = datetime (today (), now ())
select GetDate() INTO :ldt_report_start_dt from (select 'One' as 'X') T using sqlca;
ls_generation_step = "$$HEX15$$130435043d04350440043004460438044f04200030043a0442043e043204$$ENDHEX$$-$$HEX17$$3e0442044704350442043e043204200037043004320435044004480435043d043004$$ENDHEX$$. "
select GetDate() INTO :ldt_report_ready_dt from (select 'One' as 'X') T using sqlca;
insert dbo.ais_report_generate_log 
(id_group, grouping, our_subj_id, entity_id, system, recep_name, insure_kind, com_currency
	  , com_type, ag_id, flag_official, com_sum, rep_id, rep_sum, com_count, storno_sum
	  , info
	  , rep_number, sign_elec, id_dover, generation_auto
	  , report_ready_dt, rep_sum_new, storno_sum_new, spid, report_start_dt, register_operator, generation_start
	  , Report_time)
values (NULL, :ll_group, -1, -1, '%', NULL, NULL, NULL
	  , '%', NULL, NULL, NULL, NULL, NULL, :ll_rowcount, NULL
	  , " <$$HEX1$$2004$$ENDHEX$$:" + case 0 when 1 then "$$HEX9$$22043504410442043e0432044b0439042000$$ENDHEX$$" else Null end + case 0 when 0 then "$$HEX6$$2004430447043d043e043904$$ENDHEX$$" when 1 then "$$HEX7$$1004320442043e043c0430044204$$ENDHEX$$" end 
			+ "; $$HEX1$$1f04$$ENDHEX$$:" + "golden" + "; $$HEX1$$2104$$ENDHEX$$:" + "DB" + "; H:" + :ls_host_name + "; SP:" + :ls_generation_step + :ls_error + ">"
	  , NULL, -1, NULL, 0
	  , :ldt_report_ready_dt, NULL, NULL, :ll_spid_db, :ldt_report_start_dt, :ls_user_name, :ldt_generation_start
	  , convert(datetime, cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60/24)*24 as varchar(2))
					+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60)*60 as varchar(2))
					+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60)*60 as varchar(2))
					+ "." + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt) - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000)*1000 as varchar(3)), 20)
)
using sqlca; 

IF sqlca.sqlcode <> 0 THEN
	ls_error =  "$$HEX49$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e0432042000$$ENDHEX$$" + ls_generation_step + "~r" + sqlca.sqlerrtext
	//sqlca.of_rollback()
	//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
	GOTO ERROR_EXIT
END IF
sqlca.of_commit()

//$$HEX25$$1f043e04470435043c04430420004d0442043e042000340435043b0430043504420441044f04200037043404350441044c04$$ENDHEX$$, $$HEX25$$300420003d0435042000320420004504400430043d0438043c043e04390420003f0440043e04460435043404430440043504$$ENDHEX$$?
//$$HEX27$$1f0440043e044104420430043204380442044c04200037043d043004470435043d0438044f042000320420003f043e043b044f042000$$ENDHEX$$external_number	= rep_number, external_date = CONVERT(date, create_date) $$HEX8$$4204300431043b04380446044b042000$$ENDHEX$$ais_report
//$$HEX21$$350441043b04380420003204370432043504340435043d04300420003f044204380447043a0430042000$$ENDHEX$$"$$HEX27$$170430043f043e043b043d04380442044c0420003d043e043c04350440042000380420003404300442044304200030043a0442043004$$ENDHEX$$" $$HEX36$$320420003e043a043d043504200032044b0431043e044004300420003304400443043f043f04380440043e0432043a043804200034043b044f0420003e0442044704350442043004$$ENDHEX$$.
//SYBASE-7122 2020-09-29 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX51$$240443043d043a04460438043e043d0430043b0420003f043504400435043d043504410451043d042000320420003f0440043e044604350434044304400443042000330435043d0435044004300446043804380420003e0442044704510442043e0432042000$$ENDHEX$$(usp_generate_report_2013)
//int i
//if li_flag_external>0 then
//	for i=1 to ll_rowcount
//		ld_rep_id=lds_result.GetItemNumber(i,'rep_id')
//		UPDATE ais_report
//		SET external_number	= rep_number, external_date = CONVERT(date, create_date)
//		WHERE rep_id	=	:ld_rep_id and 
//					external_number IS NULL AND 
//					external_date IS NULL
//		using sqlca;
//		IF sqlca.sqlcode <> 0 THEN
//			ls_error =  "$$HEX24$$1e044804380431043a04300420003e0431043d043e0432043b0435043d0438044f0420003f043e043b04350439042000$$ENDHEX$$external_number $$HEX2$$38042000$$ENDHEX$$external_date $$HEX11$$34043b044f0420003e04420447043504420430042000$$ENDHEX$$ID = " + string(ld_rep_id) + "~r~n" + sqlca.sqlerrtext
//			GOTO ERROR_EXIT
//		END IF
//	next
//end if

//----------------------------------------------------------------------------------------------------------------------------
//  $$HEX25$$130435043d04350440043004460438044f04200030043a0442043e043204200037043004320435044004480435043d043004$$ENDHEX$$
//----------------------------------------------------------------------------------------------------------------------------

// $$HEX39$$2304340430043b044f0435043c0420003204410435042000340430043d043d044b04350420003804370420003204400435043c0435043d043d043e04390420004204300431043b04380446044b04$$ENDHEX$$
ls_generation_step = "$$HEX30$$2304340430043b044f0435043c042000340430043d043d044b04350420003f043e0441043b0435042000330435043d04350440043004460438043804$$ENDHEX$$."
//DELETE FROM user_commission_for_report WHERE spid = @@SPID using sqlca;
DELETE FROM user_commission_for_report WHERE spid = :ll_spid_db using sqlca;
IF sqlca.sqlcode <> 0 THEN
	ls_error =  "$$HEX48$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$. " + ls_generation_step + "~r" + sqlca.sqlerrtext
	//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
	GOTO ERROR_EXIT
END IF
sqlca.of_commit()

//----------------------------------------------------------------------------------------------------------------------------
// $$HEX23$$1e0442043e04310440043004360435043d0438043504200040043504370443043b044c044204300442043e043204$$ENDHEX$$
is_MicroHelp = "$$HEX23$$1e0442043e04310440043004360435043d0438043504200040043504370443043b044c044204300442043e043204$$ENDHEX$$."
w_frame_ag.SetMicroHelp(is_MicroHelp)

//ldt_report_start_dt = datetime (today (), now ())
select GetDate() INTO :ldt_report_start_dt from (select 'One' as 'X') T using sqlca;
ls_generation_step = "$$HEX23$$1e0442043e04310440043004360435043d0438043504200040043504370443043b044c044204300442043e043204$$ENDHEX$$. "
select GetDate() INTO :ldt_report_ready_dt from (select 'One' as 'X') T using sqlca;
insert dbo.ais_report_generate_log 
(id_group, grouping, our_subj_id, entity_id, system, recep_name, insure_kind, com_currency
	  , com_type, ag_id, flag_official, com_sum, rep_id, rep_sum, com_count, storno_sum
	  , info
	  , rep_number, sign_elec, id_dover, generation_auto
	  , report_ready_dt, rep_sum_new, storno_sum_new, spid, report_start_dt, register_operator, generation_start
	  , Report_time)
values (NULL, :ll_group, -1, -1, '%', NULL, NULL, NULL
	  , '%', NULL, NULL, NULL, NULL, NULL, :ll_rowcount, NULL
	  , " <$$HEX1$$2004$$ENDHEX$$:" + case 0 when 1 then "$$HEX9$$22043504410442043e0432044b0439042000$$ENDHEX$$" else Null end + case 0 when 0 then "$$HEX6$$2004430447043d043e043904$$ENDHEX$$" when 1 then "$$HEX7$$1004320442043e043c0430044204$$ENDHEX$$" end 
			+ "; $$HEX1$$1f04$$ENDHEX$$:" + "golden" + "; $$HEX1$$2104$$ENDHEX$$:" + "DB" + "; H:" + :ls_host_name + "; SP:" + :ls_generation_step + :ls_error + ">"
	  , NULL, -1, NULL, 0
	  , :ldt_report_ready_dt, NULL, NULL, :ll_spid_db, :ldt_report_start_dt, :ls_user_name, :ldt_generation_start
	  , convert(datetime, cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60/24)*24 as varchar(2))
					+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60)*60 as varchar(2))
					+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60)*60 as varchar(2))
					+ "." + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt) - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000)*1000 as varchar(3)), 20)
)
//from (select 'One' as 'X') T 
using sqlca; 
IF sqlca.sqlcode <> 0 THEN
	ls_error =  "$$HEX48$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$. " + ls_generation_step + "~r" + sqlca.sqlerrtext
	//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
	GOTO ERROR_EXIT
END IF
sqlca.of_commit()

//$$HEX37$$1f0440043e0441043c043e0442044004200040043504370443043b044c044204300442043e0432042000330435043d0435044004300446043804380420003e0442044704510442043004$$ENDHEX$$.
//$$HEX22$$1f043e043a04300420004d0442043e0420003e04410442043004320438043c04200037043404350441044c04$$ENDHEX$$, $$HEX23$$470442043e0431044b04200040043e0431043e04420420003d043504200041043b043e043c0430043b0441044f04$$ENDHEX$$. $$HEX22$$1f043e0442043e043c0420003f043504400435043d043504410435043c0420003f043e0441043b0435042000$$ENDHEX$$MessageBox
OpenWithParm ( lwnd_result, lds_result, "w_generate_report_result" )
// Retrieve $$HEX68$$41043f04380441043a04300420001a041204200032044b043f043e043b043d044f043504420441044f04200042043e043b044c043a043e04200034043b044f04200041043b044304470430044f04200041043e043704340430043d0438044f04200045043e0442044f04200031044b0420003e0434043d043e0433043e04200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$
if ll_rowcount > 0 then 
	//IF lds_result.Find("NOT IsNull(rep_id) ", 1, ll_rowcount) > 0 THEN	cb_filter.post event clicked()
	//$$HEX18$$1f043e043a043004360435043c04200032044104350420004104420440043e043a043804$$ENDHEX$$.
	if ll_group = 6 then
		//$$HEX16$$14043b044f0420003304400443043f043f04380440043e0432043a0438042000$$ENDHEX$$6 $$HEX42$$41043f04380441043e043a0420003a043e043c043804410441043804390420003d04350420003e0431043d043e0432043b044f0435043c0420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$.
	else
		IF ll_rowcount > 0 THEN	cb_filter.post event clicked()
	end if
end if
//----------------------------------------------------------------------------------------------------------------------------
ERROR_EXIT:
// $$HEX16$$150441043b04380420003e044804380431043a043004200031044b043b043004$$ENDHEX$$, $$HEX3$$42043e042000$$ENDHEX$$ls_error $$HEX8$$3d0435043f044304410442043e043504$$ENDHEX$$, $$HEX25$$32044b0432043e04340438043c04200041043e043e043104490435043d043804350420003e04310420004d0442043e043c04$$ENDHEX$$.
if ls_error <> "" then 
	MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$",  "608!~r" + ls_error)
else
	
	if ll_count_original > 0 then
		ls_error = "$$HEX17$$12044b043104400430043d043d044b0435042000370430043f043804410438042000$$ENDHEX$$($$HEX5$$32044104350433043e04$$ENDHEX$$: " + string(ll_rowcount_selected) + ") $$HEX28$$41043e04340435044004360430043b04380420001a041204200031043504370420003e0440043804330438043d0430043b043e0432042000$$ENDHEX$$(" + string(ll_count_original) + ")."
	else
		ls_error = "$$HEX17$$12044b043104400430043d043d044b0435042000370430043f043804410438042000$$ENDHEX$$($$HEX5$$32044104350433043e04$$ENDHEX$$: " + string(ll_rowcount_selected) + ") $$HEX30$$3d043504200041043e04340435044004360430043b04380420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$."
	end if
	//$$HEX13$$150441043b0438042000330430043b043e0447043a0430042000$$ENDHEX$$"$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$" $$HEX7$$30043a044204380432043d043004$$ENDHEX$$, $$HEX25$$42043e04200037043d043004470435043d043804350420003f043e043b044f0420001e0440043804330438043d0430043b04$$ENDHEX$$=$$HEX63$$1d04350420004104340430043d042000380433043d043e0440043804400443043504420441044f04200038042000320441043504200032044b043104400430043d043d044b04350420001a041204200034043e043b0436043d044b0420003f043e043f043004410442044c042000320420003e0442044704350442044b04$$ENDHEX$$.
	if cbx_ignore_original.checked and ll_count_original > 0 then 
		ls_error = ls_error + "~r~n$$HEX8$$130430043b043e0447043a0430042000$$ENDHEX$$'$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$' $$HEX12$$31044b043b043004200010041a042204180412041d041004$$ENDHEX$$.~r~n$$HEX35$$1a041204200031043504370420003e0440043804330438043d0430043b043e043204200032043a043b044e04470435043d044b042000320420003e0442044704510442044b04$$ENDHEX$$." 
	end if
	if not cbx_ignore_original.checked and ll_count_original > 0 then 
		ls_error = ls_error + "~r~n$$HEX8$$130430043b043e0447043a0430042000$$ENDHEX$$'$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$' $$HEX14$$31044b043b04300420001d04150410041a042204180412041d041004$$ENDHEX$$.~r~n$$HEX38$$1a041204200031043504370420003e0440043804330438043d0430043b043e0432042000320420003e0442044704510442044b0420001d041504200012041a041b042e04270415041d042b04$$ENDHEX$$." 
	end if
	
	MessageBox("$$HEX27$$130435043d04350440043004460438044f0420003e0442044704350442043e043204200037043004320435044004480435043d043004$$ENDHEX$$.",  ls_error, Information!)
end if
////$$HEX37$$1f0440043e0441043c043e0442044004200040043504370443043b044c044204300442043e0432042000330435043d0435044004300446043804380420003e0442044704510442043004$$ENDHEX$$.
////$$HEX22$$1f043e043a04300420004d0442043e04200037043404350441044c042000370430043a0440043e0435043c04$$ENDHEX$$, $$HEX23$$470442043e0431044b04200040043e0431043e04420420003d043504200041043b043e043c0430043b0441044f04$$ENDHEX$$.
//OpenWithParm ( lwnd_result, lds_result, "w_generate_report_result" )
//// Retrieve $$HEX68$$41043f04380441043a04300420001a041204200032044b043f043e043b043d044f043504420441044f04200042043e043b044c043a043e04200034043b044f04200041043b044304470430044f04200041043e043704340430043d0438044f04200045043e0442044f04200031044b0420003e0434043d043e0433043e04200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$
//if ll_rowcount > 0 then 
//	//IF lds_result.Find("NOT IsNull(rep_id) ", 1, ll_rowcount) > 0 THEN	cb_filter.post event clicked()
//	//$$HEX18$$1f043e043a043004360435043c04200032044104350420004104420440043e043a043804$$ENDHEX$$.
//	if ll_group = 6 then
//		//$$HEX16$$14043b044f0420003304400443043f043f04380440043e0432043a0438042000$$ENDHEX$$6 $$HEX42$$41043f04380441043e043a0420003a043e043c043804410441043804390420003d04350420003e0431043d043e0432043b044f0435043c0420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$.
//	else
//		IF ll_rowcount > 0 THEN	cb_filter.post event clicked()
//	end if
//end if
//
//$$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
sqlca.AutoCommit = lb_autocommit
//sqlca.usp_get_trancount( ld_trancount)

if IsValid(lds_com) then destroy lds_com
if IsValid(lds_result) then destroy lds_result
return 0												
end function

public function string get_find_value (string as_target, boolean ab_full);//$$HEX45$$240443043d043a04460438044f04200032043e0437043204400430044904300435044204200037043d043004470435043d043804350420004104420440043e043a043804200034043b044f0420003f043e04380441043a043004$$ENDHEX$$
//as_target - $$HEX17$$4104420440043e043a043004200034043b044f0420003f043e04380441043a043004$$ENDHEX$$
//ab_full - $$HEX54$$3e043104400430043104300442044b043204300442044c0420003f0440043e04460435043d0442044b04200038043b0438042000380441043a04300442044c0420003f043e04200042043e0447043d043e043c044304200041043e0432043f043004340435043d0438044e04$$ENDHEX$$
if ab_full then 
	return as_target
end if
if pos(as_target,'%')> 0 then 
else	
	as_target = '%'+as_target+'%'
end if
return as_target
end function

public subroutine of_setlist_agent_type (string as_com_type);//function: of_setlist_agent_type
//$$HEX33$$370430043404300451043c04200041043f04380441043e043a0420003f043e043404420438043f043e04320420003f043e0441044004350434043d0438043a043004$$ENDHEX$$, $$HEX8$$3204400430043c043a04300445042000$$ENDHEX$$Sybase-3676, $$HEX9$$12043e0440043e043d0438043d0420001004$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$., 29.11.2016
string	ls_com_type

dw_filter.ClearValues("agent_type")
ls_com_type	 = string(nvl(as_com_type, '%'))
if ls_com_type = 'B' or ls_com_type = '%' then
	dw_filter.SetValue("agent_type", 1, "$$HEX3$$320441043504$$ENDHEX$$~t")
	dw_filter.SetValue("agent_type", 2, "$$HEX2$$2e041b04$$ENDHEX$$~t$$HEX2$$2e041b04$$ENDHEX$$")
	dw_filter.SetValue("agent_type", 3, "$$HEX5$$1f0411041e042e041b04$$ENDHEX$$~t$$HEX5$$1f0411041e042e041b04$$ENDHEX$$")
	dw_filter.SetValue("agent_type", 4, "$$HEX7$$4404380437043b04380446043e04$$ENDHEX$$~t$$HEX7$$4404380437043b04380446043e04$$ENDHEX$$")
else
	dw_filter.SetValue("agent_type", 1, "$$HEX3$$320441043504$$ENDHEX$$~t")
	dw_filter.SetValue("agent_type", 2, "$$HEX5$$1f0411041e042e041b04$$ENDHEX$$~t$$HEX5$$1f0411041e042e041b04$$ENDHEX$$")
	dw_filter.SetValue("agent_type", 3, "$$HEX7$$4404380437043b04380446043e04$$ENDHEX$$~t$$HEX7$$4404380437043b04380446043e04$$ENDHEX$$")
end if 

return
end subroutine

public subroutine of_set_wdateto_enable (string as_agent_type);
/*
	$$HEX9$$1f043004400430043c043504420440042000$$ENDHEX$$"$$HEX15$$34043004420430042000430432043e043b044c043d0435043d0438044f04$$ENDHEX$$" $$HEX41$$34043e044104420443043f0435043d04200042043e043b044c043a043e04200034043b044f0420003f0440043e0434043e0432044604300420003804200041043e0442044004430434043d0438043a043004$$ENDHEX$$.
*/


dw_filter.object.work_date_to.Protect = not (as_agent_type = 'E' or as_agent_type = 'S')
dw_filter.object.work_date_dn.Protect = not (as_agent_type = 'E' or as_agent_type = 'S')

ib_wdateto_enable = (as_agent_type = 'E' or as_agent_type = 'S')

if ib_wdateto_enable = false then is_filter_wdateto = ''

return

end subroutine

public function string of_dwlist_filter_define ();string		ls_filter


ls_filter = ''

if trim(is_filter_agent) <> ''  then ls_filter = is_filter_agent

if trim(ls_filter) <> '' and trim(is_filter_null) <> '' then ls_filter += ' and '
ls_filter += is_filter_null

if trim(ls_filter) <> '' and  trim(is_filter_dep) <> '' then ls_filter += ' and '
ls_filter += is_filter_dep

if trim(ls_filter ) <> '' and trim(is_filter_wdateto) <> '' then ls_filter += ' and '
ls_filter += is_filter_wdateto

// SYBASE-17167  ABogachenkov  03.06.2025  $$HEX13$$3f043e043a043004370420003f043e043b04380441043e043204$$ENDHEX$$
if trim (ls_filter) <> '' and trim (is_policy_filter) <> '' then ls_filter += ' and '
ls_filter += is_policy_filter

return ls_filter
end function

public subroutine of_set_filter_wdateto (string as_work_date_dn);
is_filter_wdateto = ''
		
if ib_wdateto_enable = true then 
	choose case as_work_date_dn
		case '1'
			is_filter_wdateto = " date(work_date_to) = date('" + string(dw_filter.object.work_date_to[1]) + "') "
						
		case '2'
			is_filter_wdateto = " date(work_date_to) < date('" + string(dw_filter.object.work_date_to[1]) + "') "
						
		case '3'				
			is_filter_wdateto = " date(work_date_to) > date('" + string(dw_filter.object.work_date_to[1]) + "') "			
						
	end choose
end if

return

end subroutine

public subroutine of_set_insure_kind ();integer	li_i, li_row
string		ls_tip_temp

constant string		cntEnter = "~r~n"

dw_filter.object.insure_kind[1] = ''
dw_filter.object.insure_kind_key[1] = ''
ls_tip_temp = ''

li_row = dw_insure_kind.Find("insure_kind = '%'", 1, dw_insure_kind.RowCount())

if	dw_insure_kind.object.ichecked[li_row] = 1 then	//$$HEX12$$3f0440043e043204350440043a04300420003d0430042000$$ENDHEX$$"$$HEX3$$320441043504$$ENDHEX$$"
	dw_filter.object.insure_kind[1] = "%"
	dw_filter.object.insure_kind_key[1] = "'%'"
	ls_tip_temp = "$$HEX12$$3204410435042000320430044004380430043d0442044b04$$ENDHEX$$"
else																							//$$HEX9$$32044b0431043e0440043e0447043d043e04$$ENDHEX$$
	for li_i = 1 to dw_insure_kind.RowCount()
		if	dw_insure_kind.getitemdecimal(li_i, "ichecked") = 1 then 
			dw_filter.object.insure_kind[1] = dw_filter.object.insure_kind[1] + dw_insure_kind.getitemstring(li_i, "insure_kind") + ","
			dw_filter.object.insure_kind_key[1] = dw_filter.object.insure_kind_key[1] + "'" + dw_insure_kind.getitemstring(li_i, "insure_kind") + "',"
			ls_tip_temp = ls_tip_temp + dw_insure_kind.getitemstring(li_i, "insure_kind") + ","
			if len(Mid(ls_tip_temp, (len(ls_tip_temp) * sign(pos(Reverse(ls_tip_temp), Reverse(cntEnter))))  - pos(Reverse(ls_tip_temp), Reverse(cntEnter)), len(ls_tip_temp))) > 16 then ls_tip_temp += cntEnter	//$$HEX17$$3f043504400435043d043e04410420004104420440043e043a043804090009000900$$ENDHEX$$
		end if
	next
	//$$HEX23$$4304310438044004300435043c042000370430043f044f04420443044e042000320420003a043e043d0446043504$$ENDHEX$$
	if pos(dw_filter.object.insure_kind[1], ',', len(string(dw_filter.object.insure_kind[1])) - 1) > 0 then 
		dw_filter.object.insure_kind[1] = left(dw_filter.object.insure_kind[1], len(string(dw_filter.object.insure_kind[1])) - 1)
		dw_filter.object.insure_kind_key[1] = left(dw_filter.object.insure_kind_key[1], len(string(dw_filter.object.insure_kind_key[1])) - 1)		
		ls_tip_temp = left(ls_tip_temp, len(ls_tip_temp) - 1)
	end if
end if

dw_filter.object.insure_kind.Tooltip.Tip = ls_tip_temp
end subroutine

public subroutine of_set_reception_area ();integer	li_i, li_row
string		ls_tip_temp

constant string		cntEnter = "~r~n"

dw_filter.object.recep_name[1] = ''
dw_filter.object.recep_id[1] = ''
ls_tip_temp = ''

li_row = dw_reception_area.Find("recep_id = -1", 1, dw_reception_area.RowCount())

if	dw_reception_area.object.rchecked[li_row] = 1 then	//$$HEX12$$3f0440043e043204350440043a04300420003d0430042000$$ENDHEX$$"$$HEX3$$320441043504$$ENDHEX$$"
	dw_filter.object.recep_name[1] = '%'
	dw_filter.object.recep_id[1] = '-1'
	
	ls_tip_temp = "$$HEX12$$3204410435042000320430044004380430043d0442044b04$$ENDHEX$$"
else																							//$$HEX9$$32044b0431043e0440043e0447043d043e04$$ENDHEX$$
	for li_i = 1 to dw_reception_area.RowCount()
		if	dw_reception_area.getitemdecimal(li_i, "rchecked") = 1 then 
			dw_filter.object.recep_name[1] = dw_filter.object.recep_name[1] + dw_reception_area.getitemstring(li_i, "recep_name") + ","
			dw_filter.object.recep_id[1] = dw_filter.object.recep_id[1] + string(dw_reception_area.getitemdecimal(li_i, "recep_id")) + ","
			ls_tip_temp = ls_tip_temp + dw_reception_area.getitemstring(li_i, "recep_name") + ","
			if len(Mid(ls_tip_temp, (len(ls_tip_temp) * sign(pos(Reverse(ls_tip_temp), Reverse(cntEnter))))  - pos(Reverse(ls_tip_temp), Reverse(cntEnter)), len(ls_tip_temp))) > 100 then ls_tip_temp += cntEnter	//$$HEX17$$3f043504400435043d043e04410420004104420440043e043a043804090009000900$$ENDHEX$$
		end if
	next
	//$$HEX23$$4304310438044004300435043c042000370430043f044f04420443044e042000320420003a043e043d0446043504$$ENDHEX$$
	if pos(dw_filter.object.recep_name[1], ',', len(string(dw_filter.object.recep_name[1])) - 1) > 0 then 
		dw_filter.object.recep_name[1] = left(dw_filter.object.recep_name[1], len(string(dw_filter.object.recep_name[1])) - 1)
		dw_filter.object.recep_id[1]  = left(dw_filter.object.recep_id[1], len(string(dw_filter.object.recep_id[1])) - 1)
		ls_tip_temp = left(ls_tip_temp, len(ls_tip_temp) - 1)
	end if
end if

dw_filter.object.recep_name.Tooltip.Tip = ls_tip_temp
end subroutine

public function integer uf_check_work_date (ref datastore ads_com);//----------------------------------------------------------------------------------------------------------------
// SYBASE-4860 $$HEX56$$14043e043104300432043b0435043d043804350420003c043504450430043d04380437043c043004200032044b0432043e043404300420003e044804380431043e043a0420003f04400438042000330435043d0435044004300446043804380420003e04420447043504420430042000$$ENDHEX$$($$HEX26$$34043004420430042000430432043e043b044c043d0435043d0438044f04200041043e0442044004430434043d0438043a043004$$ENDHEX$$) $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 24.05.2018 $$HEX1$$3304$$ENDHEX$$.
//$$HEX52$$1f0440043e043204350440044f0435043c0420003d0430043b0438044704380435042000430432043e043b0435043d043d044b044504200041043e0442044004430434043d0438043a043e0432042000380420003f0440043e0434043004320446043e0432040900$$ENDHEX$$
//$$HEX26$$1f043e04200040043504370443043b044c0442043004420430043c0420004304340430043b044f0435043c042000380437042000$$ENDHEX$$ads_com $$HEX21$$34043b044f04200041043e043704340430043d0438044f0420003a043e043c0438044104410438043904$$ENDHEX$$
//----------------------------------------------------------------------------------------------------------------
long ll_rowcount, ll_row, ll_count_check
string ls_filter
string ls_day_check
decimal{0} ldec_entity_id
long i
string ls_entity_name
blob lbl
n_ds lds_check, lds_in
ll_rowcount = ads_com.rowcount()
if ll_rowcount < 1 then return 0
lds_check = create n_ds
lds_check.dataobject = 'd_generate_report_check'
lds_in = create n_ds
lds_in.dataobject = 'd_generate_report_check'
ls_day_check =string(RelativeDate(today(), -60),'yyyy-mm-dd')
ads_com.SetSort('entity_name a')
ads_com.Sort()
//$$HEX34$$1e044204440438043b044c04420440043e0432044b043204300435043c0420003a0440043804420438044704350441043a043804350420003e044804380431043a043804$$ENDHEX$$
ls_filter = "(if(IsNull(entity_name),'', entity_name) <> '') and (com_type in ('S','E')) and (if(Isnull(work_date_to), Date('2100-01-01'), work_date_to)<Date('"+ls_day_check+"'))"
ads_com.SetFilter(ls_filter)
ads_com.Filter()
ll_rowcount =  ads_com.rowcount()
if ll_rowcount > 0 then
	//$$HEX24$$1504410442044c0420003a0440043804420438044704350441043a043804350420003e044804380431043a0438042000$$ENDHEX$$- $$HEX28$$370430043f043e043b043d044f0435043c042000320420003e043a043d043e04200040043504370443043b044c044204300442043e043204$$ENDHEX$$
	ldec_entity_id = 0
	ls_entity_name =''
	for i = 1 to ll_rowcount
		if 	ls_entity_name <> nvl(ads_com.object.entity_name[i],'') then
			ls_entity_name = nvl(ads_com.object.entity_name[i],'')
			ll_row = lds_check.Insertrow( 0)
			lds_check.object.error_level[ll_row] = -1
			lds_check.object.error_text[ll_row] ='$$HEX22$$14043004420430042000430432043e043b044c043d0435043d0438044f04200031043e043b04350435042000$$ENDHEX$$60 $$HEX4$$34043d0435043904$$ENDHEX$$'
			//lds_check.object.entity_id[ll_row] =ldec_entity_id
			lds_check.object.entity_name[ll_row] = nvl(ads_com.object.entity_name[i],'')
		end if 	
	next	
end if	
//$$HEX37$$1f0440043e043204350440044f0435043c042000420435043f04350440044c0420003d0435043a0440043804420438044704350441043a043804350420003e044804380431043a043804$$ENDHEX$$
ads_com.SetFilter('')
ads_com.Filter()
ls_filter = "(if(IsNull(entity_name),'', entity_name) <> '') and (com_type in ('S','E')) and (if(Isnull(work_date_to), Date('1900-01-01'), work_date_to)>=Date('"+ls_day_check+"'))"
ads_com.SetFilter(ls_filter)
ads_com.Filter()
ll_rowcount =  ads_com.rowcount()
if ll_rowcount > 0 then
	//$$HEX26$$1504410442044c0420003d0435043a0440043804420438044704350441043a043804350420003e044804380431043a0438042000$$ENDHEX$$- $$HEX28$$370430043f043e043b043d044f0435043c042000320420003e043a043d043e04200040043504370443043b044c044204300442043e043204$$ENDHEX$$
	ldec_entity_id = 0
	ls_entity_name =''
	for i = 1 to ll_rowcount
		if 	ls_entity_name <> nvl(ads_com.object.entity_name[i],'') then
			ls_entity_name = nvl(ads_com.object.entity_name[i],'')
			ll_row = lds_check.Insertrow( 0)
			lds_check.object.error_level[ll_row] =0
			lds_check.object.error_text[ll_row] ='$$HEX22$$14043004420430042000430432043e043b044c043d0435043d0438044f0420003c0435043d04350435042000$$ENDHEX$$60 $$HEX4$$34043d0435043904$$ENDHEX$$'
			//lds_check.object.entity_id[ll_row] =ldec_entity_id
			lds_check.object.entity_name[ll_row] = nvl(ads_com.object.entity_name[i],'')
		end if 	
	next	
end if	
ads_com.SetFilter('')
ads_com.Filter()
if lds_check.rowcount( ) > 0 then
//$$HEX26$$1e0442043a0440044b043204300435043c0420003e043a043d043e04200040043504370443043b044c044204300442043e043204$$ENDHEX$$
	OpenWithParm(w_generate_report_check, lds_check) 
	
		if IsValid(Message.PowerObjectParm) then
			lds_in = Message.PowerObjectParm
		
	else
	//$$HEX25$$150441043b04380420003d0435044204200032044b043104400430043d043d044b04450420004104420440043e043a042000$$ENDHEX$$-  $$HEX30$$37043d043004470438044204200032044104350420003e044804380431043a0438042000380441043a043b044e04470430044e04420441044f040900$$ENDHEX$$
	lds_check.rowscopy( 1, lds_check.rowcount(),Primary!, lds_in, 1, Primary!)
	end if
	
//	lds_in.getfullstate( lbl)
//	dw_test.setfullstate( lbl)
//$$HEX54$$220435043f04350440044c042000380441043a043b044e04470438043c04200038043704200041043f04380441043a04300420001a04120420003a043e043c043804410441043804380420004d0442043804450420003f043e0441044004350434043d0438043a043e043204$$ENDHEX$$
ll_count_check = lds_in.rowcount()
if ll_count_check > 0 then
	for i = 1 to ll_count_check
		ls_filter = "(if(IsNull(entity_name),'', entity_name)= '"+nvl(lds_in.object.entity_name[i],'')+"') and (com_type in ('S','E'))"
		ads_com.SetFilter(ls_filter)
		ads_com.filter()
		if ads_com.rowcount()> 0 then
			ads_com.RowsMove(1, ads_com.rowcount(), Primary!, ads_com, 1, Delete!)
		end if
		ads_com.SetFilter('')
		ads_com.Filter()
	next
end if
//$$HEX11$$14043b044f0420003e0442043b04300434043a043804$$ENDHEX$$
//	ads_com.getfullstate( lbl)
//	dw_test.setfullstate( lbl)
end if
if isValid(lds_check) then destroy lds_check
if isValid(lds_in) then destroy lds_in
return 0
end function

public subroutine of_show_rowcount ();// SYBASE-17167  ABogachenkov  03.06.2025 $$HEX58$$34043b044f0420003a043e044004400435043a0442043d043e0433043e0420003f043e043a0430043704300420003a043e043b0438044704350441044204320430042000370430043f04380441043504390420003f043e0441043b0435042000440438043b044c04420440043004460438043804$$ENDHEX$$
w_frame lw_frame
string  ls_microhelp

//$$HEX49$$32044b0432043e04340438043c0420003d043e043c04350440042000420435043a0449043504390420004104420440043e043a0438042000380420003a043e043b043804470435044104420432043e0420004104420440043e043a04200032042000$$ENDHEX$$DW $$HEX11$$320420003c0438043a0440043e0445044d043b043f04$$ENDHEX$$
ls_microhelp = string (dw_list.getrow ())+'  / '+string (dw_list.RowCount ())
//w_frame_ag.SetMicroHelp (ls_microhelp)
lw_frame = gnv_app.of_getframe ()
if isValid (lw_frame) then
	lw_frame.post event pfc_microHelp (ls_microhelp)
end if

end subroutine

public function integer uf_report_error (string s_error, boolean lb_autocommit);if s_error <> "" then 
	MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$",  "608!~r" + s_error)
end if
sqlca.AutoCommit = lb_autocommit
return -1
										
end function

public subroutine uf_report_show (long ll_count_original, long ll_rowcount_selected, string s_title);String s_msg

	if s_Title = '' then s_Title = "$$HEX27$$130435043d04350440043004460438044f0420003e0442044704350442043e043204200037043004320435044004480435043d043004$$ENDHEX$$."
	if ll_count_original > 0 then
		s_msg = "$$HEX17$$12044b043104400430043d043d044b0435042000370430043f043804410438042000$$ENDHEX$$($$HEX5$$32044104350433043e04$$ENDHEX$$: " + string(ll_rowcount_selected) + ") $$HEX28$$41043e04340435044004360430043b04380420001a041204200031043504370420003e0440043804330438043d0430043b043e0432042000$$ENDHEX$$(" + string(ll_count_original) + ")."
	else
		s_msg = "$$HEX17$$12044b043104400430043d043d044b0435042000370430043f043804410438042000$$ENDHEX$$($$HEX5$$32044104350433043e04$$ENDHEX$$: " + string(ll_rowcount_selected) + ") $$HEX30$$3d043504200041043e04340435044004360430043b04380420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$."
	end if
	//$$HEX13$$150441043b0438042000330430043b043e0447043a0430042000$$ENDHEX$$"$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$" $$HEX7$$30043a044204380432043d043004$$ENDHEX$$, $$HEX25$$42043e04200037043d043004470435043d043804350420003f043e043b044f0420001e0440043804330438043d0430043b04$$ENDHEX$$=$$HEX63$$1d04350420004104340430043d042000380433043d043e0440043804400443043504420441044f04200038042000320441043504200032044b043104400430043d043d044b04350420001a041204200034043e043b0436043d044b0420003f043e043f043004410442044c042000320420003e0442044704350442044b04$$ENDHEX$$.
	if cbx_ignore_original.checked and ll_count_original > 0 then 
		s_msg = s_msg + "~r~n$$HEX8$$130430043b043e0447043a0430042000$$ENDHEX$$'$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$' $$HEX12$$31044b043b043004200010041a042204180412041d041004$$ENDHEX$$.~r~n$$HEX35$$1a041204200031043504370420003e0440043804330438043d0430043b043e043204200032043a043b044e04470435043d044b042000320420003e0442044704510442044b04$$ENDHEX$$." 
	end if
	if not cbx_ignore_original.checked and ll_count_original > 0 then 
		s_msg = s_msg + "~r~n$$HEX8$$130430043b043e0447043a0430042000$$ENDHEX$$'$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$' $$HEX14$$31044b043b04300420001d04150410041a042204180412041d041004$$ENDHEX$$.~r~n$$HEX38$$1a041204200031043504370420003e0440043804330438043d0430043b043e0432042000320420003e0442044704510442044b0420001d041504200012041a041b042e04270415041d042b04$$ENDHEX$$." 
	end if
	
	MessageBox( s_Title,  s_msg, Information!)

	
										
end subroutine

public function integer uf_report ();// SYBASE-17256  $$HEX1$$1204$$ENDHEX$$.$$HEX6$$270430043304300420002000$$ENDHEX$$30.06.2025  
//  $$HEX27$$240443043d043a04460438044f0420003f0440043e043804370432043e0434043804420420003f0440043e043204350440043a043804$$ENDHEX$$, $$HEX97$$370430043f0440043004480438043204300435044204200032044b0431043e04400420003304400443043f043f04380440043e0432043a04380420003e044204470435044204300420003804200032044b0437044b0432043004350442042000440443043d043a04460438044e042000330435043d0435044004300446043804380420003e044204470435044204300420003f043e04200032044b043104400430043d043d043e04390420003304400443043f043f04380440043e0432043a043504$$ENDHEX$$.
//  $$HEX11$$1f0440043804200032044b0431043e04400435042000$$ENDHEX$$"$$HEX22$$1f043e04200041043f044004300432043e0447043d0438043a0443042000310440043e043a04350440043004$$ENDHEX$$" $$HEX42$$440443043d043a04460438044f042000330435043d04350440043004460438043804200031044304340435044204200032044b0437044b043204300442044c0441044f04200032042000460438043a043b043504$$ENDHEX$$. $$HEX101$$14043e043a0443043c0435043d0442044b0420003104430434044304420420003e044204310438044004300442044c0441044f0420003f043e0420003304400443043f043f04380440043e0432043a0430043c042000380420003f043e0420003a043004360434043e04390420003304400443043f043f04380440043e0432043a043504200031044304340435044204200032044b0437044b043204300442044c0441044f042000440443043d043a04460438044f042000330435043d04350440043004460438043804$$ENDHEX$$.

Any la_value,  la_group, la_cover_name_list, la_flag_external
/*SYBASE-3330*/
Any la_flag_externa 

boolean   lb_autocommit
/*SYBASE-7595*/
boolean   lb_update

/*SYBASE-7595*/
DateTime ldt_report_start_dt, ldt_report_ready_dt, ldt_generation_start

Decimal ld_rep_id

Integer  li_res, li, li_Cnt, ll_rc
/*SYBASE-3330*/
Integer li_flag_external 

Long ll_row, ll_rowcount, ld_company_id 
/*SYBASE-3330*/
Long ll_spid
/*SYBASE-5707*/
Long ll_count_original
/*SYBASE-7595*/
Long ll_current_row, ll_selected, ll_rowcount_all, ll_com_id, ll_row_for_original_check, ll_rowcount_selected, ll_group  
/*SYBASE-17256*/
Long  ll_arrGroupBroker[] = {2,5,6}, ll_Cnt_all, ll_Cnt_error, ll_Cnt_Obr

String ls_error,  ls_user_rep_number, ls_cover_name_list, ls_info
/*SYBASE-3330*/
String ls_agent_type
/*SYBASE-7595*/
String  ls_com_type, ls_update_foundation, ls_update_foundation_new, is_MicroHelp, ls_host_name, ls_user_name, ls_generation_step
/*SYBASE-17256*/
String ls_TitleMsg

/*SYBASE-17256*/
n_ds ds_DataObr
 
	//SYBASE-17254 $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 2025-06-30 $$HEX63$$14043e04310430043204380442044c042000320430044004380430044204380432043d043e04410442044c0420003f044004380420004004430447043d043e0439042000330435043d0435044004300446043804380420003e0442044704350442043e04320420003f043e042000310440043e043a043504400430043c04$$ENDHEX$$
	// $$HEX37$$200430043704310438043204300435043c042000440443043d043a04460438044e0420003d04300420003d04350441043a043e043b044c043a043e042000470430044104420435043904$$ENDHEX$$, $$HEX93$$470442043e0431044b0420003204200041043b04430447043004350420003e0431044004300431043e0442043a043804200041043f04380441043a0430042000310440043e043a04350440043e04320420003e043104350441043f0435044704380442044c042000330435043d04350440043004460438044e0420003e0442044704350442043e043204200032042000460438043a043b04350420003f043e0420003304400443043f043f04380440043e0432043a0430043c04$$ENDHEX$$, $$HEX49$$41043e0433043b04300441043d043e042000340430043d043d044b043c0420003a043004360434043e0433043e042000310440043e043a0435044004300420003204200041043f04380441043a0435042000310440043e043a04350440043e043204$$ENDHEX$$.
	//SYBASE-5543 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2019-07-11. $$HEX25$$23043f0440043e044104420438043c0420003a043e04340420004d0442043e0439042000440443043d043a04460438043804$$ENDHEX$$.
	//$$HEX26$$21043e044504400430043d044f0435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit $$HEX19$$3804200032044b0441044204300432043b044f0435043c042000350433043e04200032042000$$ENDHEX$$TRUE, $$HEX20$$470442043e0431044b0420003d04350420003f0430044004380442044c0441044f04200041042000$$ENDHEX$$sqlca.of_rollback() $$HEX2$$38042000$$ENDHEX$$sqlca.of_commit()
	lb_autocommit = sqlca.AutoCommit
	sqlca.AutoCommit = TRUE
	
	// $$HEX10$$1f0440043e043204350440044f0435043c042000$$ENDHEX$$trancount
	//decimal 	 ld_trancount
	//ld_trancount = 0
	//sqlca.usp_get_trancount( ld_trancount)
	//this.usp_get_trancount(ld_trancount)
	
	ls_error = ""
	// $$HEX38$$1f0440043e043204350440044f0435043c04200034043e044104420443043f0420003d043004200044043e0440043c04380440043e04320430043d0438043504200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$
	choose case dw_list.dataobject 
		case 'd_agent_commission_list'	, 'd_all_commission_list'
			if NOT ( gnv_app.ib_admin_role or gnv_app.ib_form_report ) then
				//MessageBox('$$HEX3$$100418042104$$ENDHEX$$2','$$HEX42$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d0430042000330435043d04350440043004460438044e04200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$')
				//return -1
				ls_error =  "$$HEX42$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d0430042000330435043d04350440043004460438044e04200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$!"
				return uf_report_error(  ls_error, lb_autocommit )
			end if	
		case else
	end choose
	
	// $$HEX24$$1f0440043e043204350440043a043004200047043804410442043e0442044b042000340430043d043d044b0445042000$$ENDHEX$$
	if dw_list.ModifiedCount() > 0  or dw_list.DeletedCount() > 0 then
		//MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX20$$140430043d043d044b043504200031044b043b0438042000380437043c0435043d0435043d044b04$$ENDHEX$$.~r$$HEX27$$1d0435043e04310445043e04340438043c043e04200041043e044504400430043d04380442044c042000340430043d043d044b043504$$ENDHEX$$!")
		//return 0
		ls_error =  "$$HEX62$$140430043d043d044b04350420003204200041043f04380441043a04350420003a043e043c0438044104410438043904200031044b043b0438042000380437043c0435043d0435043d044b0420003f043e0441043b0435042000330435043d0435044004300446043804380420003e0442044704510442043e043204$$ENDHEX$$.~r" + &
		"$$HEX39$$1d0435043e04310445043e04340438043c043e0420003e0431043d043e043204380442044c042000340430043d043d044b04350420003f043e0420003a043e043c0438044104410438044f043c04$$ENDHEX$$!"
		return uf_report_error(  ls_error, lb_autocommit )
	end if
	
	//$$HEX28$$270438044204300435043c0420003a043e043b043804470435044104420432043e042000370430043f043804410435043904200032042000$$ENDHEX$$DW
	ll_rowcount_all = dw_list.RowCount ()
	//$$HEX5$$150441043b0438042000$$ENDHEX$$ll_rowcount_all = 0, $$HEX35$$37043d04300447043804420420003204200041043f04380441043a04350420003d043504420420003d04380420003e0434043d043e0439042000370430043f04380441043804$$ENDHEX$$
	if ll_rowcount_all <= 0 then 
		 //MessageBox("$$HEX15$$21043f04380441043e043a0420003a043e043c0438044104410438043904$$ENDHEX$$", "$$HEX37$$1204200041043f04380441043a04350420003a043e043c043804410441043804390420003d043504420420003d04380420003e0434043d043e0439042000370430043f04380441043804$$ENDHEX$$", StopSign!, OK!)
		//return 0
		ls_error =  "$$HEX37$$1204200041043f04380441043a04350420003a043e043c043804410441043804390420003d043504420420003d04380420003e0434043d043e0439042000370430043f04380441043804$$ENDHEX$$!"
		return uf_report_error(  ls_error, lb_autocommit )
	end if
	//$$HEX5$$150441043b0438042000$$ENDHEX$$ll_rowcount_all > 0, $$HEX40$$37043d04300447043804420420003204200041043f04380441043a04350420003504410442044c04200045043e0442044f04200031044b0420003e0434043d0430042000370430043f04380441044c04$$ENDHEX$$.
	
	//$$HEX29$$1a043e043b043804470435044104420432043e04200032044b04340435043b0435043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$.
	ll_Selected = long(dw_list.describe("evaluate('sum( if(isselected(), 1, 0) for all)',1)"))
	ll_Current_row = 0
	
	// $$HEX35$$1f0440043e043204350440044f0435043c0420003d0430043b043804470438043504200032044b043104400430043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$
	//$$HEX37$$270438044204300435043c0420003d043e043c043504400420003f043504400432043e043904200032044b04340435043b0435043d043d043e0439042000370430043f04380441043804$$ENDHEX$$
	ll_row = dw_list.GetSelectedRow(0)
	if ll_row <= 0 then ll_row = dw_list.getrow()
	if ll_row <= 0 then 
		//return 0
		ls_error =  "$$HEX21$$1d0435044204200032044b043104400430043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$!"
		return uf_report_error(  ls_error, lb_autocommit )
	end if
	ll_row_for_original_check = ll_row
	ll_count_original=0
	ll_rowcount = 0
	//SYBASE-5707 $$HEX19$$1f0440043e043204350440043a04300420001e0440043804330438043d0430043b043e043204$$ENDHEX$$
	//datetime ldt_report_ready_dt
	//datetime ldt_report_start_dt
	//datetime ldt_generation_start
	
	lb_update = False
	//$$HEX40$$1204400435043c044f04200034043b044f0420003b043e0433043004200031043504400451043c04200042043e043b044c043a043e042000410420004104350440043204350440043004200011041404$$ENDHEX$$. 
	//$$HEX29$$150441043b043804200031044004300442044c042000410420003b043e043a0430043b044c043d043e0433043e0420003a043e043c043f043004$$ENDHEX$$, $$HEX39$$31044b04320430044e04420420003f0440043e0431043b0435043c044b0420004104200032044b044704380441043b0435043d04380435043c04200038043d04420435044004320430043b043004$$ENDHEX$$.
	//ldt_generation_start = datetime (today (), now ())
	//ldt_report_start_dt = datetime (today (), now ())
	select GetDate() INTO :ldt_report_start_dt from (select 'One' as 'X') T using sqlca;
	ldt_generation_start = ldt_report_start_dt
	
	//DO WHILE (ll_row > 0)
	DO WHILE (ll_row_for_original_check > 0)		//$$HEX52$$180441043f043e043b044c043704430435043c042000340440044304330443044e0420003f043504400435043c0435043d043d0443044e04200034043b044f0420003f0440043e043204350440043a04380420003e0440043804330438043d0430043b043e043204$$ENDHEX$$.
		ll_Current_row = ll_Current_row + 1
		is_MicroHelp = "$$HEX19$$1f0440043e043204350440043a04300420003e0440043804330438043d0430043b043e043204$$ENDHEX$$: " + ". $$HEX21$$1e043104400430043104300442044b04320430044e0420004104420440043e043a044304200016212000$$ENDHEX$$" + string(ll_row_for_original_check) + " (" + string(ll_Current_row) + " $$HEX3$$380437042000$$ENDHEX$$" + string(ll_Selected) + ")"
		w_frame_ag.SetMicroHelp(is_MicroHelp)
	
		//SYBASE-7595 $$HEX10$$21044204300440044b04390420003a043e043404$$ENDHEX$$. $$HEX33$$2104470438044204300435043c042000370430043f04380441043804200041043e04200037043d043004470435043d04380435043c0420003f043e043b044f042000$$ENDHEX$$in_original = 2 ($$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$) $$HEX2$$32042000$$ENDHEX$$dw_list 	//$$HEX35$$150441043b04380420003504410442044c04200045043e0442044c0420003e0434043d0430042000420430043a0430044f0420003a043e043c0438044104410438044f042000$$ENDHEX$$- $$HEX21$$3e04420447045104420420003d043504200031044304340435044204200041043e043704340430043d04$$ENDHEX$$.
		
		//ll_in_original =  NVL(dw_list.object.in_original[ll_row],0) 
		//if ll_in_original=2 then
		//	ll_count_original++
		//end if
		
		// SYBASE-17256 $$HEX10$$2004300437044004300431043e0442043a043004$$ENDHEX$$. $$HEX63$$14043e04310430043204380442044c042000320430044004380430044204380432043d043e04410442044c0420003f044004380420004004430447043d043e0439042000330435043d0435044004300446043804380420003e0442044704350442043e04320420003f043e042000310440043e043a043504400430043c04$$ENDHEX$$
		
		//SYBASE-7595 2021-01-07 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX3$$100418042104$$ENDHEX$$. $$HEX23$$1f0440043e043204350440043a043004200037043d043004470435043d0438044f0420003f043e043b044f042000$$ENDHEX$$"$$HEX8$$1e0440043804330438043d0430043b04$$ENDHEX$$" $$HEX26$$320420001404210420003f04400438042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$
		//$$HEX30$$1f04400438042000330435043d04350440043004460438043804200030043a0442043e04320420003f043e0420003a043d043e043f043a0435042000$$ENDHEX$$"$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$" ($$HEX1$$3f04$$ENDHEX$$. 4)  
		// $$HEX34$$380420003f04400438042000330435043d0435044004300446043804380420003e0442044704350442043e04320420003f043e0420003a043d043e043f043a0435042000$$ENDHEX$$"$$HEX18$$170430043304400443043704380442044c0420003804370420004404300439043b043004$$ENDHEX$$" ($$HEX1$$3f04$$ENDHEX$$. 5)
		//$$HEX34$$1f04350440043504340420003f0440043e0446043504410441043e043c042000330435043d0435044004300446043804380420003e0442044704510442043e0432042000$$ENDHEX$$
		//$$HEX74$$3d0435043e04310445043e04340438043c043e0420003f0440043e043204350440044f0442044c0420001a04120420003d04300420003d0430043b04380447043804350420003e0440043804330438043d0430043b04300420003204200040043e0434043804420435043b044c0441043a043e043c04200034043e0433043e0432043e0440043504200038042000140421042000$$ENDHEX$$($$HEX25$$42043e043b044c043a043e042000320420003004320442043e04380437043e04320430043d043d044b044504200014042104$$ENDHEX$$, $$HEX31$$3e044104420430043b044c043d044b04350420004104420430044204430441044b0420001404210420003d0435042000420440043e043304300435043c04$$ENDHEX$$)
		//$$HEX19$$150441043b04380420003f043e043b04350420001e0440043804330438043d0430043b042000$$ENDHEX$$= $$HEX7$$1d04350420004104340430043d04$$ENDHEX$$, $$HEX16$$30042000420430043a04360435042000330430043b043e0447043a0430042000$$ENDHEX$$"$$HEX26$$12043a043b044e04470430044f0420001a0412042000310435043704200020003e0440043804330438043d0430043b043e043204$$ENDHEX$$" $$HEX10$$3d043504200030043a044204380432043d043004$$ENDHEX$$, 
		//$$HEX13$$42043e042000320420003a043e043b043e043d043a0435042000$$ENDHEX$$"$$HEX23$$1e0441043d043e04320430043d0438043504200034043b044f042000380437043c0435043d0435043d0438044f04$$ENDHEX$$" $$HEX18$$440438043a0441043804400443043504420441044f042000440440043004370430042000$$ENDHEX$$<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.> ($$HEX22$$150441043b0438042000420430043a043e0439042000420430043c04200035044904510420003d0435044204$$ENDHEX$$???). 
		//$$HEX68$$1f043e0441043b043504200032044b043f043e043b043d0435043d0438044f0420003f0440043e04460435043404430440044b0420003f043e043b044c0437043e0432043004420435043b044e0420003d0435043e04310445043e04340438043c043e04200032044b0432043504410442043804200041043e043e043104490435043d0438043504$$ENDHEX$$, $$HEX34$$470442043e04200031044b043b043804200032044b043104400430043d044b0420001a041204200031043504370420001e0440043804330438043d0430043b043e043204$$ENDHEX$$, $$HEX34$$34043b044f0420003d0438044504200041043e043704340430043d043804350420003e0442044704350442043e0432042000370430043f0440043504490435043d043e04$$ENDHEX$$. 
		//$$HEX44$$1d043e042000350441043b04380420002000330430043b043e0447043a0430042000320420003c043e043c0435043d0442042000370430043f04430441043a04300420003f0440043e04460435043404430440044b042000$$ENDHEX$$"$$HEX26$$12043a043b044e04470430044f0420001a0412042000310435043704200020003e0440043804330438043d0430043b043e043204$$ENDHEX$$" $$HEX7$$30043a044204380432043d043004$$ENDHEX$$, 
		//$$HEX49$$1204300436043d043e042000470442043e0431044b042000420430043a043804350420001a04120420003d04350420003c043504480430043b04380420003f0440043e04460435044104410443042000330435043d04350440043004460438043804$$ENDHEX$$,
		//$$HEX14$$37043d043004470435043d043804350420003f043e043b044f042000$$ENDHEX$$(in_original = 2) $$HEX9$$1e0440043804330438043d0430043b042000$$ENDHEX$$= $$HEX22$$1d04350420004104340430043d042000380433043d043e0440043804400443043504420441044f0420002000$$ENDHEX$$
		//$$HEX42$$38042000320441043504200032044b043104400430043d043d044b04350420001a041204200034043e043b0436043d044b0420003f043e043f043004410442044c042000320420003e0442044704350442044b04$$ENDHEX$$.
		
		ll_rowcount = ll_rowcount + 1
		ll_com_id = dw_list.GetItemNumber(ll_row_for_original_check, "com_id")			//$$HEX7$$270438044204300435043c042000$$ENDHEX$$ID $$HEX8$$3a043e043c0438044104410438043804$$ENDHEX$$
		ls_com_type = dw_list.GetItemString(ll_row_for_original_check, "com_type")		//$$HEX19$$270438044204300435043c042000420438043f0420003a043e043c0438044104410438043804$$ENDHEX$$
		ls_update_foundation = dw_list.GetItemString(ll_row_for_original_check, "update_foundation")
		ls_update_foundation_new = ""
		
		//$$HEX89$$42043e04200034043b044f0420003a043e043c043804410441043804390420001004330435043d0442043004200038042000110440043e043a04350440043004200032043a043b044e044704300435043c0420003f0440043e043204350440043a04430420003e0440043804330438043d0430043b043004200034043e0433043e0432043e044004300420003f043e0441044004350434043d0438043a043004200038042000350433043e04200014042104$$ENDHEX$$.
		
		// SYBASE-19995  ABogachenkov 01.10.2026  $$HEX21$$1f043e04380441043a04200010041404200034043b044f0420003a043e043c0438044104410438043904$$ENDHEX$$, $$HEX17$$350441043b04380420003e0442044104430442044104420432044304350442042000$$ENDHEX$$-->>
		// $$HEX57$$1f04350440043504340420003f0440043e043204350440043a043e04390420003e0440043804330438043d0430043b043e04320420003f0440043e0432043504400438043c0420003d0430043b043804470438043504200010041404200038042000350441043b04380420003d0435044204$$ENDHEX$$, $$HEX22$$42043e0420003f043e043f0440043e043104430435043c042000350433043e0420003d043004390442043804$$ENDHEX$$
		if dw_list.GetItemString (ll_row_for_original_check, "state")  <> 'R' then
			// $$HEX9$$3a043e043c04380441044104380438042000$$ENDHEX$$'$$HEX8$$120420003e0442044704350442043504$$ENDHEX$$' $$HEX10$$3d0435042000420440043e043304300435043c04$$ENDHEX$$
		
			// ue_find_ag_id_one (ll_row, /*integer ai_update*/, /*boolean ab_wo_ag_only*/, /*ref string as_msg */)	
			//   ai_update - $$HEX16$$3f043004400430043c04350442044004200034043b044f04200025041f042000$$ENDHEX$$usp_refind_ag_id_commission:
			//           1 - $$HEX38$$3e043f0440043504340435043b04380442044c04200010041404200034043b044f0420003a043e043c04380441044104380438042000380420003e0431043d043e043204380442044c042000$$ENDHEX$$ag_id $$HEX17$$34043b044f0420003a043e043c043804410441043804380420003204200011041404$$ENDHEX$$
			//           0 - $$HEX20$$42043e043b044c043a043e0420003e043f0440043504340435043b04380442044c04200010041404$$ENDHEX$$
			//   ab_wo_ag_only = true - $$HEX13$$3e043f0440043504340435043b044f0442044c04200010041404$$ENDHEX$$, $$HEX27$$42043e043b044c043a043e042000350441043b04380420003e043d0420003d04350420003e043f0440043504340435043b0435043d04$$ENDHEX$$. 
			//                 $$HEX5$$150441043b0438042000$$ENDHEX$$ai_update = 1, $$HEX10$$42043e0420003204410435043304340430042000$$ENDHEX$$ab_wo_ag_only = true
			//   $$HEX9$$12043e043704400430044904300435044204$$ENDHEX$$:              
			//      1 - $$HEX9$$1004140420003d0430043904340435043d04$$ENDHEX$$, mis_ag_id $$HEX13$$320420003f043504400435043c0435043d043d043e0439042000$$ENDHEX$$ls_info
			//      0 - $$HEX9$$1d043504200037043004340430043d042000$$ENDHEX$$com_id, $$HEX18$$1d04350420003a043e043c0438044104410438044f0420003004330435043d0442043004$$ENDHEX$$/$$HEX8$$310440043e043a043504400430042000$$ENDHEX$$($$HEX9$$3d04350420003e044804380431043a043004$$ENDHEX$$)
			//     -1 - $$HEX12$$1004140420003d04350420003d0430043904340435043d04$$ENDHEX$$, $$HEX21$$3f0440043804470438043d0430042000320420003f043504400435043c0435043d043d043e0439042000$$ENDHEX$$ls_info
			//     -2 - com_id $$HEX14$$3d04350420003d0430043904340435043d0420003204200011041404$$ENDHEX$$
			//     -3 - $$HEX10$$1e044804380431043a0438042000110414042000$$ENDHEX$$(exec $$HEX4$$38043b0438042000$$ENDHEX$$Update ais_commission)
			
			ll_rc = this.event ue_find_ag_id_one (ll_row_for_original_check, 1, true, ls_info)
			
			if ll_rc = -3 then
				ls_error = "$$HEX14$$1e044804380431043a043004200011041404200034043b044f042000$$ENDHEX$$com_id = " + string (ll_com_id) +": ~n" + ls_info
				return uf_report_error (ls_error, lb_autocommit)
			end if
		end if
		//   <<--
	
		// SYBASE-14327 $$HEX45$$14043e044004300431043e0442043a04300420003f0440043e043204350440043a04380420003e0420004104340430043d043d044b04450420003e0440043804330438043d0430043b0430044504200014042104200020002000$$ENDHEX$$03.07.2024   ABogachenkov   -->>
		// 
		// $$HEX4$$31044b043b043e04$$ENDHEX$$:
	//	select distinct update_foundation_new = 
	//		case 
	//			when ac.entity_id is Null then "<$$HEX22$$1d04350420003e043f0440043504340435043b0451043d0420001f043e0441044004350434043d0438043a04$$ENDHEX$$.>"
	//			when aed.flag_not_used = 'Y' then "<$$HEX20$$1f043e0441044004350434043d0438043a0420003d04350430043a044204380432043d044b043904$$ENDHEX$$.>" 
	//			else 
	//			  case  
	//					when ac.com_type not in ('A', 'B') then "<$$HEX21$$1f04400438043d044f044204300420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$.>"	//"<$$HEX20$$1f0440043e043204350440044f0442044c0420001004140420003d04350420003d04300434043e04$$ENDHEX$$.>"
	//					when eb.mis_ag_id is Null then "<$$HEX17$$120420003a043e043c043804410441043804380420003d0435044204200010041404$$ENDHEX$$.>"
	//					when eb.state = '0' then "<$$HEX17$$1004140420003d04350420003004320442043e044004380437043e04320430043d04$$ENDHEX$$.>"
	//					when eb.state = '3' then "<$$HEX32$$14043e0433043e0432043e0440042000410420003f043e0441044004350434043d0438043a043e043c04200040043004410442043e04400433043d0443044204$$ENDHEX$$.>"
	//					when eb.state = '4' then "<$$HEX34$$14043e0433043e0432043e0440042000410420003f043e0441044004350434043d0438043a043e043c0420003d0435042000340435043904410442043204430435044204$$ENDHEX$$.>"
	//					when eb.state = '1' and eb.in_original = 2 then "<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>"
	//					when eb.state = '1' and ebds.in_original = 2 then "<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>"
	//					when eb.state = '2' and eb.in_original = 2 then "<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>"
	//					when eb.state = '2' and ebds.in_original = 2 then "<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>"
	//					when eb.state = '1' then "<$$HEX21$$1f04400438043d044f044204300420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$.>"
	//					when eb.state = '2' then "<$$HEX21$$1f04400438043d044f044204300420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$.>"
	//					else "<$$HEX20$$21044204300442044304410420001004140420003d04350438043704320435044104420435043d04$$ENDHEX$$.>"
	//			  end  
	//		end
	//	INTO :ls_update_foundation_new
	//	FROM dbo.ais_commission ac
	//	LEFT JOIN dbo.ais_entity_data aed ON aed.entity_id = ac.entity_id and aed.date_to is Null
	//	LEFT JOIN dbo.ais_entity_basis eb ON eb.mis_ag_id = ac.ag_id
	//	LEFT JOIN dbo.ais_entity_basis ebds on ebds.master_ag_id = eb.ag_id and ebds.state = '1' and ebds.in_original = 2
	//	WHERE ac.com_id = :ll_com_id
	//	using sqlca;
		
		// $$HEX28$$420435043f04350440044c04200043044704380442044b043204300435043c0420003d04350420003b044e0431043e043504200014042104$$ENDHEX$$, $$HEX27$$3004200041043e043e04420432043504420441044204320443044e044904350435042000430441043b043e04320438044f043c042000$$ENDHEX$$(SYBASE-14327):
		//
		// 1. $$HEX53$$340430044204300420003f043b0430044204350436043004200034043b044f0420003a043e043c043804410441043804380420003f043e043f0430043404300435044204200032042000410440043e043a04200034043504390441044204320438044f04200014042104$$ENDHEX$$,
		// 2. $$HEX12$$42043e043b044c043a043e04200014042104200041042000$$ENDHEX$$basis_type_id = 73 - $$HEX49$$14043e043f043e043b043d043804420435043b044c043d043e043504200041043e0433043b043004480435043d043804350420003d0430042000380437043c0435043d0435043d04380435042000420430044004380444043e04320420001a041204$$ENDHEX$$
		// 3. $$HEX16$$3f0440043e04340443043a0442042000320420003f043e043b04380441043504$$ENDHEX$$, $$HEX49$$3f043e0420003a043e0442043e0440043e043c04430420003f043e044104420443043f0438043b0420003f043b043004420435043604200041043e0432043f04300434043004350442042000410420003f0440043e04340443043a0442043e043c04$$ENDHEX$$, $$HEX29$$43043a043004370430043d043d044b043c04200032042000220430044004380444043004450420001a041204200034043b044f04200014042104$$ENDHEX$$
		
		select dbo.fn_ais_check_original_ag4comm (:ll_com_id) into :ls_update_foundation_new from (select 'One' as 'X') T ;
		
		if sqlca.sqlcode < 0 then
			//$$HEX25$$1e044804380431043a043004200032044b043f043e043b043d0435043d0438044f042000370430043f0440043e0441043004$$ENDHEX$$, $$HEX16$$3d0430042000320441044f043a0438043904200041043b044304470430043904$$ENDHEX$$.
			ls_error = "$$HEX45$$1e044804380431043a04300420003f043e043b044304470435043d0438044f042000340430043d043d044b04450420001004140420003804200014042104200034043b044f0420003a043e043c04380441044104380438042000$$ENDHEX$$com_id = " + string (ll_com_id) + &
							": ~nfn_ais_check_original_ag4comm ~n" + sqlca.sqlerrtext
			return uf_report_error(  ls_error, lb_autocommit )
		end if
		// <<--
			
		if ls_update_foundation_new = "<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>" or ls_update_foundation_new = "<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>" then
			ll_count_original = ll_count_original + 1
			if pos(ls_update_foundation, "$$HEX18$$40043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>", 1) > 1 or pos(ls_update_foundation, "$$HEX18$$40043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>", 1) > 1 then
				//$$HEX12$$150441043b0438042000320420003f043e043b0435042000$$ENDHEX$$"update_foundation" $$HEX24$$43043604350420003504410442044c042000420430043a0430044f0420003f043e0434044104420440043e043a043004$$ENDHEX$$, $$HEX19$$42043e0420003d0438044704350433043e0420003d0435042000340435043b04300435043c04$$ENDHEX$$.
			else
				//$$HEX14$$150441043b0438042000420430043a043e04390420003d0435044204$$ENDHEX$$, $$HEX7$$34043e0431043004320438043c04$$ENDHEX$$.
				dw_list.SetItem (ll_row_for_original_check, "update_foundation", ls_update_foundation + " " + ls_update_foundation_new)
				dw_list.SetItem (ll_row_for_original_check, "update_user", sqlca.logid)
				lb_update = True	//$$HEX28$$3d043e0432044b04390420003a043e043c043c0435043d04420420003d04300434043e04200041043e044504400430043d04380442044c04$$ENDHEX$$.
			end if
		end if
		
		//ll_row = dw_list.GetSelectedRow(ll_row)
		ll_row_for_original_check = dw_list.GetSelectedRow (ll_row_for_original_check)
		
	LOOP
	// $$HEX16$$150441043b04380420003504410442044c042000370430043f04380441043804$$ENDHEX$$, $$HEX56$$430420003a043e0442043e0440044b04450420001e0440043804330438043d0430043b0420003d04350420004104340430043d042000380420003e04310420004d0442043e043c0420003d04350420003d0430043f043804410430043d043e042000320420003f043e043b0435042000$$ENDHEX$$"update_foundation", $$HEX22$$41043e044504400430043d0438043c0420003d043e0432044b04390420003a043e043c043c0435043d044204$$ENDHEX$$. 
	ll_rowcount_selected = ll_rowcount
	if lb_update then 
		if dw_list.Event pfc_update(true, false) = 1 then
			sqlca.of_commit()
			dw_list.ResetUpdate()
		else
			ls_error = sqlca.sqlerrtext
			sqlca.of_RollBack()
			ls_error =  "$$HEX56$$12044b043104400430043d043d044b0435042000370430043f04380441043804200041043e0434043504400436043004420420003d0435044104340430043d043d044b04350420003e0440043804330438043d0430043b044b04200034043e043a0443043c0435043d0442043e043204$$ENDHEX$$. ~r~n$$HEX42$$1e044804380431043a04300420003e0431043d043e0432043b0435043d0438044f0420003f043e043b044f0420001e0441043d043e04320430043d04380435042000380437043c0435043d0435043d0438043904$$ENDHEX$$.~r~n" + ls_error	
			//MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704510442043e043204$$ENDHEX$$.", "$$HEX43$$1e044804380431043a04300420003e0431043d043e0432043b0435043d0438044f0420003f043e043b044f0420001e0441043d043d043e04320430043d04380435042000380437043c0435043d0435043d0438043904$$ENDHEX$$:~r" + ls_error)	
			return uf_report_error(  ls_error, lb_autocommit )
		end if
	end if
	
	//SYBASE-5707
	ls_error =  "$$HEX17$$12044b043104400430043d043d044b0435042000370430043f043804410438042000$$ENDHEX$$($$HEX5$$32044104350433043e04$$ENDHEX$$: " + string(ll_rowcount_selected) + ") $$HEX40$$41043e0434043504400436043004420420003d0435044104340430043d043d044b04350420003e0440043804330438043d0430043b044b04200034043e043a0443043c0435043d0442043e0432042000$$ENDHEX$$(" + string(ll_count_original) + ")."
	IF ll_count_original > 0 then
		//$$HEX13$$150441043b0438042000330430043b043e0447043a0430042000$$ENDHEX$$"$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$" $$HEX7$$30043a044204380432043d043004$$ENDHEX$$, 
		//$$HEX25$$42043e04200037043d043004470435043d043804350420003f043e043b044f0420001e0440043804330438043d0430043b04$$ENDHEX$$=$$HEX63$$1d04350420004104340430043d042000380433043d043e0440043804400443043504420441044f04200038042000320441043504200032044b043104400430043d043d044b04350420001a041204200034043e043b0436043d044b0420003f043e043f043004410442044c042000320420003e0442044704350442044b04$$ENDHEX$$.
		if cbx_ignore_original.checked then 
			//$$HEX17$$1f044204380447043a04300420003f043e0441044204300432043b0435043d043004$$ENDHEX$$, $$HEX18$$380433043d043e04400438044004430435043c0420003e044804380431043a0438042000$$ENDHEX$$"<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>" $$HEX2$$38042000$$ENDHEX$$"<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>"
			IF MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$",  ls_error + "~r~r$$HEX8$$130430043b043e0447043a0430042000$$ENDHEX$$'$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$' $$HEX7$$30043a044204380432043d043004$$ENDHEX$$.~r~r$$HEX28$$1f0440043e0434043e043b043604380442044c042000330435043d04350440043004460438044e0420003e0442044704350442043e043204$$ENDHEX$$, $$HEX20$$32043a043b044e04470430044f0420004d044204380420003a043e043c0438044104410438043804$$ENDHEX$$?", Question!, YesNo!) = 1 THEN
				//$$HEX9$$1e0431043d0443043b044f0435043c042000$$ENDHEX$$ls_error, $$HEX44$$420430043a0420003a0430043a0420003f043e043b044c0437043e0432043004420435043b044c04200040043504480438043b0420003f0440043e0434043e043b043604300442044c0420004004300431043e0442044304$$ENDHEX$$.
				ls_error = ""
			ELSE
				ls_error = ls_error + ' $$HEX35$$130435043d04350440043004460438044f0420003e044104420430043d043e0432043b0435043d04300420003f043e043b044c0437043e0432043004420435043b0435043c04$$ENDHEX$$.'
				return uf_report_error(  ls_error, lb_autocommit )
			END IF
		else
			//$$HEX20$$1f044204380447043a04300420001d04150420003f043e0441044204300432043b0435043d043004$$ENDHEX$$, $$HEX61$$3a043e043c04380441044104380438042000410420003d0435044104340430043d043d044b043c04380420003e0440043804330438043d0430043b0430043c04380420003d043504200031044304340443044204200032043a043b044e04470435043d044b042000320420003e0442044704510442044b042000$$ENDHEX$$($$HEX7$$3e044804380431043a0438042000$$ENDHEX$$"<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>" $$HEX2$$38042000$$ENDHEX$$"<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>")
			IF MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$",  ls_error + "~r~r$$HEX8$$130430043b043e0447043a0430042000$$ENDHEX$$'$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$' $$HEX10$$3d043504200030043a044204380432043d043004$$ENDHEX$$.~r~r$$HEX28$$1f0440043e0434043e043b043604380442044c042000330435043d04350440043004460438044e0420003e0442044704350442043e043204$$ENDHEX$$, $$HEX17$$31043504370420004d0442043804450420003a043e043c0438044104410438043904$$ENDHEX$$?", Question!, YesNo!) = 1 THEN
				//$$HEX9$$1e0431043d0443043b044f0435043c042000$$ENDHEX$$ls_error, $$HEX44$$420430043a0420003a0430043a0420003f043e043b044c0437043e0432043004420435043b044c04200040043504480438043b0420003f0440043e0434043e043b043604300442044c0420004004300431043e0442044304$$ENDHEX$$.
				ls_error = ""
			ELSE
				ls_error = ls_error + ' $$HEX35$$130435043d04350440043004460438044f0420003e044104420430043d043e0432043b0435043d04300420003f043e043b044c0437043e0432043004420435043b0435043c04$$ENDHEX$$.'
				return uf_report_error(  ls_error, lb_autocommit )
			END IF
		end if
	end if
	//----------------------------
	select @@SPID, HOST_NAME(), suser_name(), GetDate() INTO :ll_spid, :ls_host_name, :ls_user_name, :ldt_report_ready_dt from (select 'One' as 'X') T using sqlca;
	//ldt_report_start_dt = datetime (today (), now ())
	
	//select @host_name = HOST_NAME()
	//    -- $$HEX41$$170430043f043804480435043c042000320420003b043e0433042000340430043d043d044b04350420003f043e042000330435043d0435044004300446043804380420003e0442044704510442043e043204$$ENDHEX$$.
	//datetime ldt_report_ready_dt
	//datetime ldt_report_start_dt
	//datetime ldt_generation_start
	
	/*
	--id, 
	id_group, grouping, our_subj_id, entity_id, system, recep_name, insure_kind, com_currency
	, com_type, ag_id, flag_official, com_sum, rep_id, rep_sum, com_count, storno_sum, info
	, rep_number, sign_elec, id_dover
	, generation_auto, report_ready_dt, rep_sum_new, storno_sum_new, spid, report_start_dt, register_operator, generation_start
	, Report_time
	*/
	
	ls_generation_step = "$$HEX19$$1f0440043e043204350440043a04300420003e0440043804330438043d0430043b043e043204$$ENDHEX$$. "
	insert dbo.ais_report_generate_log 
	(id_group, grouping, our_subj_id, entity_id, system, recep_name, insure_kind, com_currency
		  , com_type, ag_id, flag_official, com_sum, rep_id, rep_sum, com_count, storno_sum
		  , info
		  , rep_number, sign_elec, id_dover, generation_auto
		  , report_ready_dt, rep_sum_new, storno_sum_new, spid, report_start_dt, register_operator, generation_start
		  , Report_time)
	values (NULL, NULL, -1, -1, '%', NULL, NULL, NULL
		  , '%', NULL, NULL, NULL, NULL, NULL, :ll_rowcount_selected, NULL
		  , " <$$HEX1$$2004$$ENDHEX$$:" + case 0 when 1 then "$$HEX9$$22043504410442043e0432044b0439042000$$ENDHEX$$" else Null end + case 0 when 0 then "$$HEX6$$2004430447043d043e043904$$ENDHEX$$" when 1 then "$$HEX7$$1004320442043e043c0430044204$$ENDHEX$$" end 
				+ "; $$HEX1$$1f04$$ENDHEX$$:" + "golden" + "; $$HEX1$$2104$$ENDHEX$$:" + "DB" + "; H:" + :ls_host_name + "; SP:" + :ls_generation_step + :ls_error + ">"
		  , NULL, -1, NULL, 0
		  , :ldt_report_ready_dt, NULL, NULL, :ll_spid, :ldt_report_start_dt, :ls_user_name, :ldt_generation_start
		  , convert(datetime, cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60/24)*24 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60)*60 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60)*60 as varchar(2))
						+ "." + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt) - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000)*1000 as varchar(3)), 20)
	)
	using sqlca; 
	IF sqlca.sqlcode <> 0 THEN
		ls_error =  "$$HEX49$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e0432042000$$ENDHEX$$" + ls_generation_step + "~r" + sqlca.sqlerrtext
		//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
		return uf_report_error(  ls_error, lb_autocommit )
	END IF
	sqlca.of_commit()
	
	//----------------------------
	//$$HEX27$$1d04300434043e04200032043e0441044104420430043d043e043204380442044c04200037043d043004470435043d04380435042000$$ENDHEX$$ll_row, $$HEX45$$3e043d043e04200021043d043e043204300420003f0440043e043204350440044f0435043c0420003d0430043b043804470438043504200032044b043104400430043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$
	//$$HEX19$$220435043f04350440044c0420004d0442043e0420003d04350420003d04430436043d043e04$$ENDHEX$$, ll_row $$HEX13$$3c044b0420003d0435042000420440043e043304300435043c04$$ENDHEX$$!!
	//ll_row = dw_list.GetSelectedRow(0)
	//if ll_row <= 0 then ll_row = dw_list.getrow()
	//if ll_row <= 0 then 
	//	//return 0
	//	ls_error =  "$$HEX21$$1d0435044204200032044b043104400430043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$!"
	//	GOTO ERROR_EXIT
	//end if
	
	// $$HEX41$$1f044b044204300435043c0441044f0420003e043f0440043504340435043b04380442044c0420003a043e043c043f0430043d0438044e0420003f043e04200043043c043e043b04470430043d0438044e04$$ENDHEX$$
	if dw_list.inv_parmlinkage.of_getparmvalue("company_id", la_value) <> 1 then
		//MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX27$$1e044804380431043a04300420003e043f0440043504340435043b0435043d0438044f0420003a043e043c043f0430043d0438043804$$ENDHEX$$")
		//return 0
		ls_error =  "$$HEX28$$1e044804380431043a04300420003e043f0440043504340435043b0435043d0438044f0420003a043e043c043f0430043d04380438042000$$ENDHEX$$(1)."
		return uf_report_error(  ls_error, lb_autocommit )
	ELSE
		ld_company_id = Dec(la_value)
		
		IF nvl(ld_company_id, 0) = 0 then
			//if many then 1 or empty --Gurin
			//Select filial if no one message
			//MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX27$$1e044804380431043a04300420003e043f0440043504340435043b0435043d0438044f0420003a043e043c043f0430043d0438043804$$ENDHEX$$")
			//return 0
			ls_error =  "$$HEX28$$1e044804380431043a04300420003e043f0440043504340435043b0435043d0438044f0420003a043e043c043f0430043d04380438042000$$ENDHEX$$(2)."
			return uf_report_error(  ls_error, lb_autocommit )
		end if
	END IF
	// $$HEX54$$1f043004400430043c043504420440044b04200034043b044f0420003e043a043d04300420004104200032044b0431043e0440043e043c04200041043f043e0441043e0431043004200044043e0440043c04380440043e04320430043d0438044f04200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$
	//dw_list.inv_parmlinkage.of_setparmvalue("com_type", dw_list.GEtItemString(ll_row, "com_type"))	
	dw_list.inv_parmlinkage.of_setparmvalue("com_type", dw_filter.GEtItemString(1, "com_type"))	//SYBASE-5543 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2019-06-05 $$HEX26$$1f043e04470435043c04430420003104400430043b04380420003d0435042000380437042000440438043b044c04420440043004$$ENDHEX$$?
	dw_list.inv_parmlinkage.of_setparmvalue("rep_com_type", string(dw_filter.GEtItemDecimal(1, "flag_official")))
	dw_list.inv_parmlinkage.of_setparmvalue("rep_group", -1)
	dw_list.inv_parmlinkage.of_setparmvalue("rep_number", "")
	dw_list.inv_parmlinkage.of_setparmvalue("all_filials", 0)	//SYBASE-9491 Gurin
	
	//SYBASE-5543 $$HEX10$$1504340438043d044b043904200030043a044204$$ENDHEX$$-$$HEX12$$3e044204470435044204200034043b044f04200024041b04$$ENDHEX$$. $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2019-06-05. $$HEX17$$14043e0431043004320438043b0420003f043004400430043c043504420440042000$$ENDHEX$$"agent_typ"
	ls_agent_type = string(dw_filter.GEtItemString(1, "agent_type"))
	dw_list.inv_parmlinkage.of_setparmvalue("agent_type", ls_agent_type)
	if  of_get_describe_evaluate( dw_filter, 'from_broker_ref', 'Visible', 1 ) = '1' and dw_filter.object.from_broker_ref[ 1 ] = 1 then	// SYBASE-17256 $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.  $$HEX10$$150441043b04380420001f043e043b0435042000$$ENDHEX$$"$$HEX3$$21043f044004$$ENDHEX$$.$$HEX8$$110440043e043a04350440043e043204$$ENDHEX$$" $$HEX28$$3e0442043e04310440043004360430043504420441044f04200038042000410442043e04380442042000330430043b043e0447043a043004$$ENDHEX$$, $$HEX12$$42043e0420003f043504400435043404300435043c042000$$ENDHEX$$1,
																																										// $$HEX53$$470442043e0431044b0420003a04200032044b0431043e0440044304200041043f043e0441043e043104300420003304400443043f043f04380440043e0432043a04380420003e0442044704350442043e0432042000200034043e04310430043204380442044c042000$$ENDHEX$$"$$HEX23$$3f043e04200041043f044004300432043e0447043d0438043a0443042000310440043e043a04350440043e043204$$ENDHEX$$"
		dw_list.inv_parmlinkage.of_setparmvalue("from_broker_ref", 1)	
	Else
		dw_list.inv_parmlinkage.of_setparmvalue("from_broker_ref", 0)	 
	End if
	
	
	dw_list.inv_parmlinkage.of_setselectwindow("w_generate_report_accept", "w")
	
	// $$HEX10$$1e0442043a0440044b043204300435043c042000$$ENDHEX$$RESPONSE $$HEX40$$3e043a043d043e0420004104200032044b0431043e0440043e043c04200041043f043e0441043e0431043004200044043e0440043c04380440043e04320430043d0438044f04200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$
	dw_list.inv_parmlinkage.of_openselectwindow()
	sqlca.AutoCommit = TRUE		//$$HEX21$$12043e0441044104420430043d043e04320438043c04200037043d043004470435043d04380435042000$$ENDHEX$$sqlca.AutoCommit = TRUE $$HEX20$$3f043e0441043b0435042000370430043a0440044b04420438044f0420003e043a043d0430042000$$ENDHEX$$"w_generate_report_accept", $$HEX11$$3e043d043e04200041043b0435044204300435044204$$ENDHEX$$!
	if dw_list.inv_parmlinkage.of_getparmvalue("flag_external", la_flag_external) <> 1 then return 0
	li_flag_external = nvl(Long(la_flag_external), -1)
	
	
	// $$HEX21$$12043e0437043204400430044904300435043c044b04390420003f043004400430043c04350442044004$$ENDHEX$$: $$HEX19$$41043f043e0441043e043104200044043e0440043c04380440043e04320430043d0438044f04$$ENDHEX$$
	IF dw_list.inv_parmlinkage.of_getparmvalue("rep_group", la_group) <> 1 then 
		ls_error =  "$$HEX45$$1e044804380431043a04300420003f0440043804200032044b0431043e0440043504200041043f043e0441043e0431043004200044043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043004$$ENDHEX$$."
		return uf_report_error(  ls_error, lb_autocommit )
	END IF
	
	ll_group = nvl(Long(la_group), -1)
	
	if ll_group < 0 then 
		//return 0
		ls_error =  "$$HEX36$$1d043504200032044b043104400430043d04200041043f043e0441043e043104200044043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043004$$ENDHEX$$."
		return uf_report_error(  ls_error, lb_autocommit )
	end if
	ls_user_rep_number = ""
	
	if ll_group = 0 then	// $$HEX31$$34043e043104300432043b0435043d0438043504200032042000410443044904350441044204320443044e0449043804390420003e044204470435044204$$ENDHEX$$
		if dw_list.inv_parmlinkage.of_getparmvalue("rep_id", la_value) <> 1 then return 0
		ld_rep_id = nvl(Dec(la_value),  - 1)
		if ld_rep_id <= 0 then
			//MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX15$$1e04420447043504420420003d043504200032044b043104400430043d04$$ENDHEX$$!")
			//return 0
			ls_error =  "$$HEX16$$1d043504200032044b043104400430043d0420003e0442044704350442042000$$ENDHEX$$~r~n$$HEX35$$34043b044f04200034043e043104300432043b0435043d0438044f04200032042000410443044904350441044204320443044e0449043804390420003e044204470435044204$$ENDHEX$$'!"
			return uf_report_error(  ls_error, lb_autocommit )
		end if
		
		// $$HEX16$$1f0440043e043204350440043a04300420003e04420447043504420430042000$$ENDHEX$$SYBASE-2083 $$HEX14$$13043e043b043e043204300447043504320430042000150412042000$$ENDHEX$$23/01/2014
		li_res =  uf_check_report(dw_list, ld_rep_id)  
		IF li_res = -1   then 
			//return 0
			ls_error =  "$$HEX27$$1e044804380431043a04300420003f044004380420003f0440043e043204350440043a04350420003e04420447043504420430042000$$ENDHEX$$ID = " + string(ld_rep_id)
			return uf_report_error(  ls_error, lb_autocommit )
		end if
		
	elseif ll_group = 3 then  // $$HEX22$$340430043d043d044b043504200031043504370420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$, $$HEX18$$37043004340430043d0420003d043e043c043504400420003e0442044704350442043004$$ENDHEX$$
		if dw_list.inv_parmlinkage.of_getparmvalue("rep_number", la_value) <> 1 then 
			//return 0
			ls_error =  "$$HEX22$$140430043d043d044b043504200031043504370420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$, $$HEX32$$3d043e043c043504400420003e0442044704350442043004200037043004340430043d0420003f043e043b044c0437043e0432043004420435043b0435043c04$$ENDHEX$$. ~r~n$$HEX30$$1e044804380431043a04300420003f043e043b044304470435043d0438044f0420003d043e043c0435044004300420003e0442044704350442043004$$ENDHEX$$."
			return uf_report_error(  ls_error, lb_autocommit )
		end if
		ls_user_rep_number = nvl(string(la_value), "")
		if ls_user_rep_number = "" then
			ls_error =  "$$HEX22$$140430043d043d044b043504200031043504370420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$.~r~n$$HEX21$$1d043504200037043004340430043d0420003d043e043c043504400420003e0442044704350442043004$$ENDHEX$$."
			return uf_report_error(  ls_error, lb_autocommit )
		end if
	end if
	
	// SYBASE-17256 $$HEX5$$27043004330430042000$$ENDHEX$$08.07.2025   $$HEX36$$32044b04320435043b0420003e0431044004300431043e0442043a0443042000320420003e044204340435043b044c043d0443044e042000440443043d043a04460438044e042000$$ENDHEX$$uf_report_get_cover_name_list
	// SYBASE-14271 $$HEX12$$11043e04330430043a043e04320441043a04380439042000$$ENDHEX$$20.06.2024.
	// $$HEX21$$12043e0437043204400430044904300435043c044b04390420003f043004400430043c04350442044004$$ENDHEX$$: $$HEX15$$41043f04380441043e043a0420003f043e043a0440044b04420438043904$$ENDHEX$$
	// IF ll_group = 6 then ...
	
	// SYBASE-17256 $$HEX5$$27043004330430042000$$ENDHEX$$17.06.2025.  $$HEX63$$14043e04310430043204380442044c042000320430044004380430044204380432043d043e04410442044c0420003f044004380420004004430447043d043e0439042000330435043d0435044004300446043804380420003e0442044704350442043e04320420003f043e042000310440043e043a043504400430043c04$$ENDHEX$$
	IF ll_group = 7 then   // $$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$, $$HEX38$$3f0440043804200032044b0431043e04400435042000200041043f043e0441043e04310430042000330435043d0435044004300446043804380420003e0442044704350442043e0432042000$$ENDHEX$$- "$$HEX23$$3f043e04200041043f044004300432043e0447043d0438043a0443042000310440043e043a04350440043e043204$$ENDHEX$$"
		// $$HEX8$$150441043b04380420003d043e043c04$$ENDHEX$$.$$HEX7$$3304400443043f043f0438044004$$ENDHEX$$.= 2$$HEX1$$a000$$ENDHEX$$, $$HEX6$$42043e0420003e0431044004$$ENDHEX$$. - $$HEX44$$3f043e0420003f043e0441044004350434043d0438043a0430043c0420003804200034043e0433043e0432043e04400430043c04090020002000200009000900090009000900090009000900090009000900090009000900$$ENDHEX$$(  $$HEX37$$1204200041043f044004300432043e0447043d0438043a0435042000310440043e043a04350440043e04320420001304400443043f043f04380440043e0432043a043004200016212000$$ENDHEX$$4 )
		// $$HEX8$$150441043b04380420003d043e043c04$$ENDHEX$$.$$HEX7$$3304400443043f043f0438044004$$ENDHEX$$.= 5$$HEX1$$a000$$ENDHEX$$, $$HEX6$$42043e0420003e0431044004$$ENDHEX$$. - $$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$, $$HEX8$$410438044104420435043c0430043c04$$ENDHEX$$, $$HEX37$$34043e0433043e0432043e04400430043c0420003804200041043f043e0441043e04310443042000400430044104470435044204300420001a0412040900200020000900090009000900$$ENDHEX$$(  $$HEX37$$1204200041043f044004300432043e0447043d0438043a0435042000310440043e043a04350440043e04320420001304400443043f043f04380440043e0432043a043004200016212000$$ENDHEX$$3 )
		// $$HEX8$$150441043b04380420003d043e043c04$$ENDHEX$$.$$HEX7$$3304400443043f043f0438044004$$ENDHEX$$.= 6$$HEX1$$a000$$ENDHEX$$, $$HEX6$$42043e0420003e0431044004$$ENDHEX$$. - $$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$, $$HEX8$$410438044104420435043c0430043c04$$ENDHEX$$, $$HEX9$$34043e0433043e0432043e04400430043c04$$ENDHEX$$, $$HEX31$$41043f043e0441043e04310443042000400430044104470435044204300420001a0412042000380420003f043e043a0440044b04420438044f043c040900$$ENDHEX$$(  $$HEX37$$1204200041043f044004300432043e0447043d0438043a0435042000310440043e043a04350440043e04320420001304400443043f043f04380440043e0432043a043004200016212000$$ENDHEX$$5 )
		ds_DataObr = Create n_ds
		ds_DataObr.dataobject = dw_list.dataobject
		ds_DataObr.object.data = dw_list.object.data.Selected  // $$HEX32$$12044b04310438044004300435043c042000320441043504200032044b04340435043b0435043d044b04350420004104420440043e043a043804200032042000$$ENDHEX$$DS $$HEX26$$34043b044f042000340430043b044c043d043504390448043504390420003e0431044004300431043e0442043a04380420002000$$ENDHEX$$
		ll_Cnt_all = ds_DataObr.rowcount( )
		ds_DataObr.SetFilter( ' broker_ready <> 1 or isNull(group_num) ' )				    // $$HEX30$$2304340430043b044f0435043c04200034043e043a0443043c0435043d0442044b0420004204350445042000310440043e043a04350440043e043204$$ENDHEX$$, $$HEX95$$3a043e0442043e0440044b04350420001d04150420003c043e04330443044204200031044b0442044c0420003e0431044004300431043e04420430043d044b04200032042000420435043a0443044904380439042000340435043d044c04200038043b0438042000430420003a043e0442043e0440044b04450420003d043504200043043a043004370430043d04200041043f043e0441043e0431042000330435043d0435044004300446043804380420003e0442044704350442043004$$ENDHEX$$
		ds_DataObr.Filter( )
		ll_Cnt_Error = ds_DataObr.rowcount()
		if ll_Cnt_Error > 0 then
			if ll_Cnt_all = ll_Cnt_Error then
				ls_error = '$$HEX9$$1d0438042000430420003a043e0433043e04$$ENDHEX$$, $$HEX22$$38043704200032044b043104400430043d043d044b0445042000310440043e043a04350440043e0432042000$$ENDHEX$$( ' + String(ll_Cnt_all) + ' ), $$HEX29$$41043e0433043b04300441043d043e04200041043f044004300432043e0447043d0438043a0443042000310440043e043a04350440043e043204$$ENDHEX$$, $$HEX79$$3a043e043c043804410441043804380420004104350433043e0434043d044f04200044043e0440043c04380440043e043204300442044c0441044f0420003d043504200034043e043b0436043d043004200038043b04380420003d043504200043043a043004370430043d04200041043f043e0441043e0431042000330435043d0435044004300446043804380420003e04420447043504420430042000$$ENDHEX$$.'
				return uf_report_error(  ls_error, lb_autocommit )
			End if
			ls_error = '$$HEX25$$12044b043104400430043d043e04200032044104350433043e04200034043e043a0443043c0435043d0442043e0432042000$$ENDHEX$$- ' + String(ll_Cnt_all) + '.~n$$HEX15$$14043b044f04200034043e043a0443043c0435043d0442043e0432042000$$ENDHEX$$- ' + String(ll_Cnt_Error) + ' $$HEX28$$330435043d04350440043004460438044f0420003e044204470435044204300420001d041504200012041e0417041c041e0416041d041004$$ENDHEX$$, ~n$$HEX1$$4204$$ENDHEX$$.$$HEX1$$3a04$$ENDHEX$$. $$HEX47$$34043b044f042000340430043d043d043e0433043e042000310440043e043a0435044004300420003d04350420003f043e04340445043e0434043804420420002000420435043a0443044904380439042000340435043d044c0420002000$$ENDHEX$$~n$$HEX37$$38043b04380420003d043504200043043a043004370430043d04200041043f043e0441043e0431042000330435043d0435044004300446043804380420003e0442044704350442043004$$ENDHEX$$.~n$$HEX22$$130435043d04350440043004460438044f0420003f0440043e0434043e043b04360430043504420441044f04$$ENDHEX$$.'
			MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$",   ls_error)
			For li = ll_Cnt_Error to 1 Step -1
				ds_DataObr.deleterow(  li )
			Next
		End if
		ds_DataObr.SetFilter( '' )				    // $$HEX29$$1e0441044204300432043b044f0435043c04200042043e043b044c043a043e0420004204350445042000310440043e043a04350440043e043204$$ENDHEX$$, $$HEX46$$3a043e0442043e0440044b04350420003c043e04330443044204200031044b0442044c0420003e0431044004300431043e04420430043d044b04200032042000420435043a0443044904380439042000340435043d044c0420002000$$ENDHEX$$
		ds_DataObr.Filter( )
		ll_Cnt_Obr = ds_DataObr.rowcount()
		li_Cnt = UpperBound( ll_arrGroupBroker )
		For li = 1 to li_Cnt		// $$HEX28$$1e044004330430043d0438043704430435043c042000460438043a043b0420003f043e04200032043e0437043c043e0436043d044b043c04$$ENDHEX$$, $$HEX12$$34043b044f042000310440043e043a04350440043e043204$$ENDHEX$$, $$HEX29$$41043f043e0441043e04310430043c0420003304400443043f043f04380440043e0432043a04380420003e0442044704350442043e0432042000$$ENDHEX$$
			ds_DataObr.SetFilter( 'group_num = ' + String(ll_arrGroupBroker[ li ]) + ' and broker_ready = 1 ' )
			ds_DataObr.Filter( )
			ll_rowcount_selected = ds_DataObr.rowcount()   	// $$HEX37$$200430043d044c044804350420004d0442043e04200031044b043b043804200032044b04340435043b0435043d043d044b043504200034043e043a0443043c0435043d0442044b042000$$ENDHEX$$dw_list. 
			if  ll_rowcount_selected > 0 then						//  $$HEX6$$220435043f04350440044c04$$ENDHEX$$, $$HEX44$$34043b044f0420003e044004330430043d043804370430044604380438042000460438043a043b04300420003f043e0420004004300437043d044b04380420003304400443043f043f04380440043e0432043a0430043c04$$ENDHEX$$, $$HEX21$$34043e043a0443043c0435043d0442044b0420003104350440044304420441044f042000380437042000$$ENDHEX$$DataStore $$HEX50$$3f043e0441043b04350420003d0430043b043e04360435043d043d043e0433043e042000440438043b044c0442044004300420003f043e04200043043a043004370430043d043d043e04390420003304400443043f043f04380440043e0432043a043504$$ENDHEX$$.
					ls_cover_name_list = ''
					if uf_report_get_cover_name_list( ll_arrGroupBroker[ li ], ls_cover_name_list, lb_autocommit  ) = -1 then Continue
					// $$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$, $$HEX11$$3f043e042000310440043e043a043504400430043c04$$ENDHEX$$, $$HEX85$$3a043e0442043e0440044b04350420003c043e04330443044204200031044b0442044c0420003e0431044004300431043e04420430043d044b04200032042000420435043a0443044904380439042000340435043d044c04200043043a043004370430043d043d044b043c04200041043f043e0441043e0431043e043c0420003304400443043f043f04380440043e0432043a04380420003e0442044704350442043e04320420002000$$ENDHEX$$
					if uf_report_generate(	 ll_arrGroupBroker[ li ], ll_spid, ls_host_name, ls_user_name, &
													ldt_generation_start, ld_rep_id, ll_count_original, ll_rowcount_selected, &
													lb_autocommit, li_flag_external, ls_cover_name_list, ld_company_id, &
													ll_rowcount, ll_Selected, ls_user_rep_number, ds_DataObr ) = -1 then
						sqlca.AutoCommit = TRUE
					Else
						ls_TitleMsg = '$$HEX28$$17043004320435044004480435043d0430042000330435043d04350440043004460438044f0420003e0442044704350442043e0432042000$$ENDHEX$$' 
						choose case  ll_arrGroupBroker[ li ]
							case 2
								ls_TitleMsg = ls_TitleMsg + '$$HEX26$$3f043e0420003f043e0441044004350434043d0438043a0430043c0420003804200034043e0433043e0432043e04400430043c04$$ENDHEX$$'
							case 5
								ls_TitleMsg = ls_TitleMsg + '$$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$, $$HEX8$$410438044104420435043c0430043c04$$ENDHEX$$, $$HEX30$$34043e0433043e0432043e04400430043c0420003804200041043f043e0441043e04310443042000400430044104470435044204300420001a041204$$ENDHEX$$'
							case 6
								ls_TitleMsg = ls_TitleMsg + '$$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$, $$HEX8$$410438044104420435043c0430043c04$$ENDHEX$$, $$HEX9$$34043e0433043e0432043e04400430043c04$$ENDHEX$$, $$HEX30$$41043f043e0441043e04310443042000400430044104470435044204300420001a0412042000380420003f043e043a0440044b04420438044f043c04$$ENDHEX$$'
							case else
								 
						end choose
					// $$HEX70$$1e0442043e04310440043004360435043d0438043504200040043504370443043b044c044204300442043e04320420003e044204470435044204300420003f043e0420003e043104400430043104300442044b043204300435043c043e043c044304200041043f043e0441043e043104430420003304400443043f043f04380440043e0432043a0438042000$$ENDHEX$$
						uf_report_show( ll_count_original, ll_rowcount_selected, ls_TitleMsg  )
					End if
			End if
		Next
		Destroy ds_DataObr
	Else
		// $$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$, $$HEX43$$3f044004380420003b044e0431043e043c04200032044b0431043e04400435042000200041043f043e0441043e04310430042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$, $$HEX7$$1a0420041e041c04150420002000$$ENDHEX$$"$$HEX23$$3f043e04200041043f044004300432043e0447043d0438043a0443042000310440043e043a04350440043e043204$$ENDHEX$$"
		if uf_report_get_cover_name_list( ll_group, ls_cover_name_list, lb_autocommit  ) = -1 then Return -1
		
		if uf_report_generate(	 ll_group, ll_spid, ls_host_name, ls_user_name, &
										ldt_generation_start, ld_rep_id, ll_count_original, ll_rowcount_selected, &
										lb_autocommit, li_flag_external, ls_cover_name_list, ld_company_id, &
										ll_rowcount, ll_Selected, ls_user_rep_number, ds_DataObr ) = -1 then return -1
		// $$HEX41$$1e0442043e04310440043004360435043d0438043504200040043504370443043b044c044204300442043e0432042000330435043d0435044004300446043804380420003e04420447043504420430042000$$ENDHEX$$
		uf_report_show( ll_count_original, ll_rowcount_selected, ''  )
	END IF
	sqlca.AutoCommit = lb_autocommit
	
	 return 0												
end function

public function string of_get_describe_evaluate (datawindow dw, string snameobject, string snameproperty, long lrow);String sResult = '', sProperty, sCalculate, sw 
Long lPos=0
	
	if Not isValid( dw ) 			then return sResult    						// DW $$HEX7$$3f0443044104420430044f042000$$ENDHEX$$
	if lRow > dw.rowcount()  	then return sResult 						// $$HEX30$$43043a043004370430043d04300420003d043504410443044904350441044204320443044e04490430044f0420004104420440043e043a0430042000$$ENDHEX$$
	sProperty = dw.Describe( sNameObject + '.' + sNameProperty )
	if Len(sProperty) < 6 then Return sProperty							// $$HEX26$$3d0435044204200032044b044704380441043b044f0435043c043e0433043e04200032044b0440043004360435043d0438044f04$$ENDHEX$$
	lPos = Pos( sProperty, char(9) ) 
	if lPos = 0 then  Return sProperty											// $$HEX27$$3d0435044204200032044b044704380441043b044f0435043c043e0433043e04200032044b0440043004360435043d0438044f042000$$ENDHEX$$
	
	sw = Mid( sProperty,  lPos + 1 )											// $$HEX31$$32044b04400435043704300435043c04200032044b044704380441043b044f0435043c043e0433043e04200032044b0440043004360435043d0438044f04$$ENDHEX$$
	sCalculate = Left( sw, Len(sw) - 1 )
	sCalculate = uf_replace_str( sCalculate,"~'", "~~~'"   ) 
	sResult = dw.Describe( "Evaluate('" + sCalculate + "', " + String(lRow) +  ")" )
	Return sResult

end function

public function integer uf_gen_old ();	long		ll_row,  ll_r, ll_rowcount
	any		la_value, la_group, la_cover_name_list
	decimal	ld_company_id, ld_rep_id, ld_entity_id, ld_entity_id_prev
	string		ls_user_rep_number, ls_error, ls_cover_name_list
	integer		li_res
	datastore 	lds_com, lds_result
	window   	lwnd_result
	boolean   lb_autocommit
	// SYBASE-3330
	integer 	li_ignore_closed_period 
	string		ls_closed_period_info, ls_num_agreement 	 
	long		ll_closed_count		
	decimal 	ld_com_sum,ld_com_id,ld_prior_rep_id,ld_bill_id
	datetime ld_paym_date
	boolean	lb_check_work_date
	int			li_flag_external
	any 		la_flag_external
	string		ls_agent_type
	int			ll_spid, ll_spid_db
	int			li_debug
	//SYBASE-5707
	long		ll_in_original
	long 		ll_count_original
	//SYBASE-7595
	long		ll_com_id
	string		ls_com_type
	string		ls_update_foundation, ls_update_foundation_new
	long 		ll_row_for_original_check
	boolean	lb_update
	long		ll_rowcount_selected
	LONG		ll_group
	long		ll_rowcount_all
	long		ll_Selected
	long		ll_Current_row
	string		is_MicroHelp
	string		ls_host_name
	string		ls_user_name
	datetime ldt_report_ready_dt
	datetime ldt_report_start_dt
	datetime ldt_generation_start
	string		ls_generation_step
	DECIMAL		ldc_all_filials
	integer		li_check_group_6		//$$HEX57$$1f0440043e043204350440043a043004200040043004370440043504480435043d0438044f0420003d04300420004004300431043e04420443042000410420003304400443043f043f04420440043e0432043a043e04390420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$
	integer		li_check_group_6_sum
	date       ld_today  // $$HEX12$$420435043a044304490430044f0420003404300442043004$$ENDHEX$$
	string     ls_cover_name_list_by_entity   // $$HEX12$$3f043e043a0440044b044204380435042000380437042000$$ENDHEX$$ais_cover_type_subj_id.cover_name $$HEX3$$3f043e042000$$ENDHEX$$entity_id 
	
	 
	//SYBASE-5543 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2019-07-11. $$HEX25$$23043f0440043e044104420438043c0420003a043e04340420004d0442043e0439042000440443043d043a04460438043804$$ENDHEX$$.
	//$$HEX26$$21043e044504400430043d044f0435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit $$HEX19$$3804200032044b0441044204300432043b044f0435043c042000350433043e04200032042000$$ENDHEX$$TRUE, $$HEX20$$470442043e0431044b0420003d04350420003f0430044004380442044c0441044f04200041042000$$ENDHEX$$sqlca.of_rollback() $$HEX2$$38042000$$ENDHEX$$sqlca.of_commit()
	lb_autocommit = sqlca.AutoCommit
	sqlca.AutoCommit = TRUE
	
	// $$HEX10$$1f0440043e043204350440044f0435043c042000$$ENDHEX$$trancount
	//decimal 	 ld_trancount
	//ld_trancount = 0
	//sqlca.usp_get_trancount( ld_trancount)
	//this.usp_get_trancount(ld_trancount)
	
	ls_error = ""
	// $$HEX38$$1f0440043e043204350440044f0435043c04200034043e044104420443043f0420003d043004200044043e0440043c04380440043e04320430043d0438043504200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$
	choose case dw_list.dataobject 
		case 'd_agent_commission_list'	, 'd_all_commission_list'
			if NOT ( gnv_app.ib_admin_role or gnv_app.ib_form_report ) then
				//MessageBox('$$HEX3$$100418042104$$ENDHEX$$2','$$HEX42$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d0430042000330435043d04350440043004460438044e04200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$')
				//return -1
				ls_error =  "$$HEX42$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d0430042000330435043d04350440043004460438044e04200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$!"
				GOTO ERROR_EXIT
			end if	
		case else
	end choose
	
	// $$HEX24$$1f0440043e043204350440043a043004200047043804410442043e0442044b042000340430043d043d044b0445042000$$ENDHEX$$
	if dw_list.ModifiedCount() > 0  or dw_list.DeletedCount() > 0 then
		//MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX20$$140430043d043d044b043504200031044b043b0438042000380437043c0435043d0435043d044b04$$ENDHEX$$.~r$$HEX27$$1d0435043e04310445043e04340438043c043e04200041043e044504400430043d04380442044c042000340430043d043d044b043504$$ENDHEX$$!")
		//return 0
		ls_error =  "$$HEX62$$140430043d043d044b04350420003204200041043f04380441043a04350420003a043e043c0438044104410438043904200031044b043b0438042000380437043c0435043d0435043d044b0420003f043e0441043b0435042000330435043d0435044004300446043804380420003e0442044704510442043e043204$$ENDHEX$$.~r" + &
		"$$HEX39$$1d0435043e04310445043e04340438043c043e0420003e0431043d043e043204380442044c042000340430043d043d044b04350420003f043e0420003a043e043c0438044104410438044f043c04$$ENDHEX$$!"
		GOTO ERROR_EXIT
	end if
	
	//$$HEX28$$270438044204300435043c0420003a043e043b043804470435044104420432043e042000370430043f043804410435043904200032042000$$ENDHEX$$DW
	ll_rowcount_all = dw_list.RowCount ()
	//$$HEX5$$150441043b0438042000$$ENDHEX$$ll_rowcount_all = 0, $$HEX35$$37043d04300447043804420420003204200041043f04380441043a04350420003d043504420420003d04380420003e0434043d043e0439042000370430043f04380441043804$$ENDHEX$$
	if ll_rowcount_all <= 0 then 
		 //MessageBox("$$HEX15$$21043f04380441043e043a0420003a043e043c0438044104410438043904$$ENDHEX$$", "$$HEX37$$1204200041043f04380441043a04350420003a043e043c043804410441043804390420003d043504420420003d04380420003e0434043d043e0439042000370430043f04380441043804$$ENDHEX$$", StopSign!, OK!)
		//return 0
		ls_error =  "$$HEX37$$1204200041043f04380441043a04350420003a043e043c043804410441043804390420003d043504420420003d04380420003e0434043d043e0439042000370430043f04380441043804$$ENDHEX$$!"
		GOTO ERROR_EXIT
	end if
	//$$HEX5$$150441043b0438042000$$ENDHEX$$ll_rowcount_all > 0, $$HEX40$$37043d04300447043804420420003204200041043f04380441043a04350420003504410442044c04200045043e0442044f04200031044b0420003e0434043d0430042000370430043f04380441044c04$$ENDHEX$$.
	
	//$$HEX29$$1a043e043b043804470435044104420432043e04200032044b04340435043b0435043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$.
	ll_Selected = long(dw_list.describe("evaluate('sum( if(isselected(), 1, 0) for all)',1)"))
	ll_Current_row = 0
	
	// $$HEX35$$1f0440043e043204350440044f0435043c0420003d0430043b043804470438043504200032044b043104400430043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$
	//$$HEX37$$270438044204300435043c0420003d043e043c043504400420003f043504400432043e043904200032044b04340435043b0435043d043d043e0439042000370430043f04380441043804$$ENDHEX$$
	ll_row = dw_list.GetSelectedRow(0)
	if ll_row <= 0 then ll_row = dw_list.getrow()
	if ll_row <= 0 then 
		//return 0
		ls_error =  "$$HEX21$$1d0435044204200032044b043104400430043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$!"
		GOTO ERROR_EXIT
	end if
	ll_row_for_original_check = ll_row
	ll_count_original=0
	ll_rowcount = 0
	//SYBASE-5707 $$HEX19$$1f0440043e043204350440043a04300420001e0440043804330438043d0430043b043e043204$$ENDHEX$$
	//datetime ldt_report_ready_dt
	//datetime ldt_report_start_dt
	//datetime ldt_generation_start
	
	lb_update = False
	//$$HEX40$$1204400435043c044f04200034043b044f0420003b043e0433043004200031043504400451043c04200042043e043b044c043a043e042000410420004104350440043204350440043004200011041404$$ENDHEX$$. 
	//$$HEX29$$150441043b043804200031044004300442044c042000410420003b043e043a0430043b044c043d043e0433043e0420003a043e043c043f043004$$ENDHEX$$, $$HEX39$$31044b04320430044e04420420003f0440043e0431043b0435043c044b0420004104200032044b044704380441043b0435043d04380435043c04200038043d04420435044004320430043b043004$$ENDHEX$$.
	//ldt_generation_start = datetime (today (), now ())
	//ldt_report_start_dt = datetime (today (), now ())
	select GetDate() INTO :ldt_report_start_dt from (select 'One' as 'X') T using sqlca;
	ldt_generation_start = ldt_report_start_dt
	
	//DO WHILE (ll_row > 0)
	DO WHILE (ll_row_for_original_check > 0)		//$$HEX52$$180441043f043e043b044c043704430435043c042000340440044304330443044e0420003f043504400435043c0435043d043d0443044e04200034043b044f0420003f0440043e043204350440043a04380420003e0440043804330438043d0430043b043e043204$$ENDHEX$$.
		ll_Current_row = ll_Current_row + 1
		is_MicroHelp = "$$HEX19$$1f0440043e043204350440043a04300420003e0440043804330438043d0430043b043e043204$$ENDHEX$$: " + ". $$HEX21$$1e043104400430043104300442044b04320430044e0420004104420440043e043a044304200016212000$$ENDHEX$$" + string(ll_row_for_original_check) + " (" + string(ll_Current_row) + " $$HEX3$$380437042000$$ENDHEX$$" + string(ll_Selected) + ")"
		w_frame_ag.SetMicroHelp(is_MicroHelp)
	
		//SYBASE-7595 $$HEX10$$21044204300440044b04390420003a043e043404$$ENDHEX$$. $$HEX33$$2104470438044204300435043c042000370430043f04380441043804200041043e04200037043d043004470435043d04380435043c0420003f043e043b044f042000$$ENDHEX$$in_original = 2 ($$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$) $$HEX2$$32042000$$ENDHEX$$dw_list 	//$$HEX35$$150441043b04380420003504410442044c04200045043e0442044c0420003e0434043d0430042000420430043a0430044f0420003a043e043c0438044104410438044f042000$$ENDHEX$$- $$HEX21$$3e04420447045104420420003d043504200031044304340435044204200041043e043704340430043d04$$ENDHEX$$.
		
		//ll_in_original =  NVL(dw_list.object.in_original[ll_row],0) 
		//if ll_in_original=2 then
		//	ll_count_original++
		//end if
		
		//SYBASE-7595 2021-01-07 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX3$$100418042104$$ENDHEX$$. $$HEX23$$1f0440043e043204350440043a043004200037043d043004470435043d0438044f0420003f043e043b044f042000$$ENDHEX$$"$$HEX8$$1e0440043804330438043d0430043b04$$ENDHEX$$" $$HEX26$$320420001404210420003f04400438042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$
		//$$HEX30$$1f04400438042000330435043d04350440043004460438043804200030043a0442043e04320420003f043e0420003a043d043e043f043a0435042000$$ENDHEX$$"$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$" ($$HEX1$$3f04$$ENDHEX$$. 4)  
		// $$HEX34$$380420003f04400438042000330435043d0435044004300446043804380420003e0442044704350442043e04320420003f043e0420003a043d043e043f043a0435042000$$ENDHEX$$"$$HEX18$$170430043304400443043704380442044c0420003804370420004404300439043b043004$$ENDHEX$$" ($$HEX1$$3f04$$ENDHEX$$. 5)
		//$$HEX34$$1f04350440043504340420003f0440043e0446043504410441043e043c042000330435043d0435044004300446043804380420003e0442044704510442043e0432042000$$ENDHEX$$
		//$$HEX74$$3d0435043e04310445043e04340438043c043e0420003f0440043e043204350440044f0442044c0420001a04120420003d04300420003d0430043b04380447043804350420003e0440043804330438043d0430043b04300420003204200040043e0434043804420435043b044c0441043a043e043c04200034043e0433043e0432043e0440043504200038042000140421042000$$ENDHEX$$($$HEX25$$42043e043b044c043a043e042000320420003004320442043e04380437043e04320430043d043d044b044504200014042104$$ENDHEX$$, $$HEX31$$3e044104420430043b044c043d044b04350420004104420430044204430441044b0420001404210420003d0435042000420440043e043304300435043c04$$ENDHEX$$)
		//$$HEX19$$150441043b04380420003f043e043b04350420001e0440043804330438043d0430043b042000$$ENDHEX$$= $$HEX7$$1d04350420004104340430043d04$$ENDHEX$$, $$HEX16$$30042000420430043a04360435042000330430043b043e0447043a0430042000$$ENDHEX$$"$$HEX26$$12043a043b044e04470430044f0420001a0412042000310435043704200020003e0440043804330438043d0430043b043e043204$$ENDHEX$$" $$HEX10$$3d043504200030043a044204380432043d043004$$ENDHEX$$, 
		//$$HEX13$$42043e042000320420003a043e043b043e043d043a0435042000$$ENDHEX$$"$$HEX23$$1e0441043d043e04320430043d0438043504200034043b044f042000380437043c0435043d0435043d0438044f04$$ENDHEX$$" $$HEX18$$440438043a0441043804400443043504420441044f042000440440043004370430042000$$ENDHEX$$<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.> ($$HEX22$$150441043b0438042000420430043a043e0439042000420430043c04200035044904510420003d0435044204$$ENDHEX$$???). 
		//$$HEX68$$1f043e0441043b043504200032044b043f043e043b043d0435043d0438044f0420003f0440043e04460435043404430440044b0420003f043e043b044c0437043e0432043004420435043b044e0420003d0435043e04310445043e04340438043c043e04200032044b0432043504410442043804200041043e043e043104490435043d0438043504$$ENDHEX$$, $$HEX34$$470442043e04200031044b043b043804200032044b043104400430043d044b0420001a041204200031043504370420001e0440043804330438043d0430043b043e043204$$ENDHEX$$, $$HEX34$$34043b044f0420003d0438044504200041043e043704340430043d043804350420003e0442044704350442043e0432042000370430043f0440043504490435043d043e04$$ENDHEX$$. 
		//$$HEX44$$1d043e042000350441043b04380420002000330430043b043e0447043a0430042000320420003c043e043c0435043d0442042000370430043f04430441043a04300420003f0440043e04460435043404430440044b042000$$ENDHEX$$"$$HEX26$$12043a043b044e04470430044f0420001a0412042000310435043704200020003e0440043804330438043d0430043b043e043204$$ENDHEX$$" $$HEX7$$30043a044204380432043d043004$$ENDHEX$$, 
		//$$HEX49$$1204300436043d043e042000470442043e0431044b042000420430043a043804350420001a04120420003d04350420003c043504480430043b04380420003f0440043e04460435044104410443042000330435043d04350440043004460438043804$$ENDHEX$$,
		//$$HEX14$$37043d043004470435043d043804350420003f043e043b044f042000$$ENDHEX$$(in_original = 2) $$HEX9$$1e0440043804330438043d0430043b042000$$ENDHEX$$= $$HEX22$$1d04350420004104340430043d042000380433043d043e0440043804400443043504420441044f0420002000$$ENDHEX$$
		//$$HEX42$$38042000320441043504200032044b043104400430043d043d044b04350420001a041204200034043e043b0436043d044b0420003f043e043f043004410442044c042000320420003e0442044704350442044b04$$ENDHEX$$.
		ll_rowcount = ll_rowcount + 1
		ll_com_id = dw_list.GetItemNumber(ll_row_for_original_check, "com_id")			//$$HEX7$$270438044204300435043c042000$$ENDHEX$$ID $$HEX8$$3a043e043c0438044104410438043804$$ENDHEX$$
		ls_com_type = dw_list.GetItemString(ll_row_for_original_check, "com_type")		//$$HEX19$$270438044204300435043c042000420438043f0420003a043e043c0438044104410438043804$$ENDHEX$$
		ls_update_foundation = dw_list.GetItemString(ll_row_for_original_check, "update_foundation")
		ls_update_foundation_new = ""
		
		//$$HEX89$$42043e04200034043b044f0420003a043e043c043804410441043804390420001004330435043d0442043004200038042000110440043e043a04350440043004200032043a043b044e044704300435043c0420003f0440043e043204350440043a04430420003e0440043804330438043d0430043b043004200034043e0433043e0432043e044004300420003f043e0441044004350434043d0438043a043004200038042000350433043e04200014042104$$ENDHEX$$.
	
		// SYBASE-14327 $$HEX45$$14043e044004300431043e0442043a04300420003f0440043e043204350440043a04380420003e0420004104340430043d043d044b04450420003e0440043804330438043d0430043b0430044504200014042104200020002000$$ENDHEX$$03.07.2024   ABogachenkov   -->>
		// 
		// $$HEX4$$31044b043b043e04$$ENDHEX$$:
	//	select distinct update_foundation_new = 
	//		case 
	//			when ac.entity_id is Null then "<$$HEX22$$1d04350420003e043f0440043504340435043b0451043d0420001f043e0441044004350434043d0438043a04$$ENDHEX$$.>"
	//			when aed.flag_not_used = 'Y' then "<$$HEX20$$1f043e0441044004350434043d0438043a0420003d04350430043a044204380432043d044b043904$$ENDHEX$$.>" 
	//			else 
	//			  case  
	//					when ac.com_type not in ('A', 'B') then "<$$HEX21$$1f04400438043d044f044204300420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$.>"	//"<$$HEX20$$1f0440043e043204350440044f0442044c0420001004140420003d04350420003d04300434043e04$$ENDHEX$$.>"
	//					when eb.mis_ag_id is Null then "<$$HEX17$$120420003a043e043c043804410441043804380420003d0435044204200010041404$$ENDHEX$$.>"
	//					when eb.state = '0' then "<$$HEX17$$1004140420003d04350420003004320442043e044004380437043e04320430043d04$$ENDHEX$$.>"
	//					when eb.state = '3' then "<$$HEX32$$14043e0433043e0432043e0440042000410420003f043e0441044004350434043d0438043a043e043c04200040043004410442043e04400433043d0443044204$$ENDHEX$$.>"
	//					when eb.state = '4' then "<$$HEX34$$14043e0433043e0432043e0440042000410420003f043e0441044004350434043d0438043a043e043c0420003d0435042000340435043904410442043204430435044204$$ENDHEX$$.>"
	//					when eb.state = '1' and eb.in_original = 2 then "<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>"
	//					when eb.state = '1' and ebds.in_original = 2 then "<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>"
	//					when eb.state = '2' and eb.in_original = 2 then "<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>"
	//					when eb.state = '2' and ebds.in_original = 2 then "<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>"
	//					when eb.state = '1' then "<$$HEX21$$1f04400438043d044f044204300420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$.>"
	//					when eb.state = '2' then "<$$HEX21$$1f04400438043d044f044204300420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$.>"
	//					else "<$$HEX20$$21044204300442044304410420001004140420003d04350438043704320435044104420435043d04$$ENDHEX$$.>"
	//			  end  
	//		end
	//	INTO :ls_update_foundation_new
	//	FROM dbo.ais_commission ac
	//	LEFT JOIN dbo.ais_entity_data aed ON aed.entity_id = ac.entity_id and aed.date_to is Null
	//	LEFT JOIN dbo.ais_entity_basis eb ON eb.mis_ag_id = ac.ag_id
	//	LEFT JOIN dbo.ais_entity_basis ebds on ebds.master_ag_id = eb.ag_id and ebds.state = '1' and ebds.in_original = 2
	//	WHERE ac.com_id = :ll_com_id
	//	using sqlca;
		
		// $$HEX28$$420435043f04350440044c04200043044704380442044b043204300435043c0420003d04350420003b044e0431043e043504200014042104$$ENDHEX$$, $$HEX27$$3004200041043e043e04420432043504420441044204320443044e044904350435042000430441043b043e04320438044f043c042000$$ENDHEX$$(SYBASE-14327):
		//
		// 1. $$HEX53$$340430044204300420003f043b0430044204350436043004200034043b044f0420003a043e043c043804410441043804380420003f043e043f0430043404300435044204200032042000410440043e043a04200034043504390441044204320438044f04200014042104$$ENDHEX$$,
		// 2. $$HEX12$$42043e043b044c043a043e04200014042104200041042000$$ENDHEX$$basis_type_id = 73 - $$HEX49$$14043e043f043e043b043d043804420435043b044c043d043e043504200041043e0433043b043004480435043d043804350420003d0430042000380437043c0435043d0435043d04380435042000420430044004380444043e04320420001a041204$$ENDHEX$$
		// 3. $$HEX16$$3f0440043e04340443043a0442042000320420003f043e043b04380441043504$$ENDHEX$$, $$HEX49$$3f043e0420003a043e0442043e0440043e043c04430420003f043e044104420443043f0438043b0420003f043b043004420435043604200041043e0432043f04300434043004350442042000410420003f0440043e04340443043a0442043e043c04$$ENDHEX$$, $$HEX29$$43043a043004370430043d043d044b043c04200032042000220430044004380444043004450420001a041204200034043b044f04200014042104$$ENDHEX$$
		
		select dbo.fn_ais_check_original_ag4comm (:ll_com_id) into :ls_update_foundation_new from (select 'One' as 'X') T ;
		
		if sqlca.sqlcode < 0 then
			//$$HEX25$$1e044804380431043a043004200032044b043f043e043b043d0435043d0438044f042000370430043f0440043e0441043004$$ENDHEX$$, $$HEX16$$3d0430042000320441044f043a0438043904200041043b044304470430043904$$ENDHEX$$.
			ls_error = "$$HEX45$$1e044804380431043a04300420003f043e043b044304470435043d0438044f042000340430043d043d044b04450420001004140420003804200014042104200034043b044f0420003a043e043c04380441044104380438042000$$ENDHEX$$com_id = " + string (ll_com_id) + &
							": ~nfn_ais_check_original_ag4comm ~n" + sqlca.sqlerrtext
			GOTO ERROR_EXIT
		end if
		// <<--
			
		if ls_update_foundation_new = "<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>" or ls_update_foundation_new = "<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>" then
			ll_count_original = ll_count_original + 1
			if pos(ls_update_foundation, "$$HEX18$$40043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>", 1) > 1 or pos(ls_update_foundation, "$$HEX18$$40043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>", 1) > 1 then
				//$$HEX12$$150441043b0438042000320420003f043e043b0435042000$$ENDHEX$$"update_foundation" $$HEX24$$43043604350420003504410442044c042000420430043a0430044f0420003f043e0434044104420440043e043a043004$$ENDHEX$$, $$HEX19$$42043e0420003d0438044704350433043e0420003d0435042000340435043b04300435043c04$$ENDHEX$$.
			else
				//$$HEX14$$150441043b0438042000420430043a043e04390420003d0435044204$$ENDHEX$$, $$HEX7$$34043e0431043004320438043c04$$ENDHEX$$.
				dw_list.SetItem (ll_row_for_original_check, "update_foundation", ls_update_foundation + " " + ls_update_foundation_new)
				dw_list.SetItem (ll_row_for_original_check, "update_user", sqlca.logid)
				lb_update = True	//$$HEX28$$3d043e0432044b04390420003a043e043c043c0435043d04420420003d04300434043e04200041043e044504400430043d04380442044c04$$ENDHEX$$.
			end if
		end if
		
		//ll_row = dw_list.GetSelectedRow(ll_row)
		ll_row_for_original_check = dw_list.GetSelectedRow (ll_row_for_original_check)
		
	LOOP
	// $$HEX16$$150441043b04380420003504410442044c042000370430043f04380441043804$$ENDHEX$$, $$HEX56$$430420003a043e0442043e0440044b04450420001e0440043804330438043d0430043b0420003d04350420004104340430043d042000380420003e04310420004d0442043e043c0420003d04350420003d0430043f043804410430043d043e042000320420003f043e043b0435042000$$ENDHEX$$"update_foundation", $$HEX22$$41043e044504400430043d0438043c0420003d043e0432044b04390420003a043e043c043c0435043d044204$$ENDHEX$$. 
	ll_rowcount_selected = ll_rowcount
	if lb_update then 
		if dw_list.Event pfc_update(true, false) = 1 then
			sqlca.of_commit()
			dw_list.ResetUpdate()
		else
			ls_error = sqlca.sqlerrtext
			sqlca.of_RollBack()
			ls_error =  "$$HEX56$$12044b043104400430043d043d044b0435042000370430043f04380441043804200041043e0434043504400436043004420420003d0435044104340430043d043d044b04350420003e0440043804330438043d0430043b044b04200034043e043a0443043c0435043d0442043e043204$$ENDHEX$$. ~r~n$$HEX42$$1e044804380431043a04300420003e0431043d043e0432043b0435043d0438044f0420003f043e043b044f0420001e0441043d043e04320430043d04380435042000380437043c0435043d0435043d0438043904$$ENDHEX$$.~r~n" + ls_error	
			//MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704510442043e043204$$ENDHEX$$.", "$$HEX43$$1e044804380431043a04300420003e0431043d043e0432043b0435043d0438044f0420003f043e043b044f0420001e0441043d043d043e04320430043d04380435042000380437043c0435043d0435043d0438043904$$ENDHEX$$:~r" + ls_error)	
			GOTO ERROR_EXIT
		end if
	end if
	
	//SYBASE-5707
	ls_error =  "$$HEX17$$12044b043104400430043d043d044b0435042000370430043f043804410438042000$$ENDHEX$$($$HEX5$$32044104350433043e04$$ENDHEX$$: " + string(ll_rowcount_selected) + ") $$HEX40$$41043e0434043504400436043004420420003d0435044104340430043d043d044b04350420003e0440043804330438043d0430043b044b04200034043e043a0443043c0435043d0442043e0432042000$$ENDHEX$$(" + string(ll_count_original) + ")."
	IF ll_count_original > 0 then
		//$$HEX13$$150441043b0438042000330430043b043e0447043a0430042000$$ENDHEX$$"$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$" $$HEX7$$30043a044204380432043d043004$$ENDHEX$$, 
		//$$HEX25$$42043e04200037043d043004470435043d043804350420003f043e043b044f0420001e0440043804330438043d0430043b04$$ENDHEX$$=$$HEX63$$1d04350420004104340430043d042000380433043d043e0440043804400443043504420441044f04200038042000320441043504200032044b043104400430043d043d044b04350420001a041204200034043e043b0436043d044b0420003f043e043f043004410442044c042000320420003e0442044704350442044b04$$ENDHEX$$.
		if cbx_ignore_original.checked then 
			//$$HEX17$$1f044204380447043a04300420003f043e0441044204300432043b0435043d043004$$ENDHEX$$, $$HEX18$$380433043d043e04400438044004430435043c0420003e044804380431043a0438042000$$ENDHEX$$"<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>" $$HEX2$$38042000$$ENDHEX$$"<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>"
			IF MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$",  ls_error + "~r~r$$HEX8$$130430043b043e0447043a0430042000$$ENDHEX$$'$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$' $$HEX7$$30043a044204380432043d043004$$ENDHEX$$.~r~r$$HEX28$$1f0440043e0434043e043b043604380442044c042000330435043d04350440043004460438044e0420003e0442044704350442043e043204$$ENDHEX$$, $$HEX20$$32043a043b044e04470430044f0420004d044204380420003a043e043c0438044104410438043804$$ENDHEX$$?", Question!, YesNo!) = 1 THEN
				//$$HEX9$$1e0431043d0443043b044f0435043c042000$$ENDHEX$$ls_error, $$HEX44$$420430043a0420003a0430043a0420003f043e043b044c0437043e0432043004420435043b044c04200040043504480438043b0420003f0440043e0434043e043b043604300442044c0420004004300431043e0442044304$$ENDHEX$$.
				ls_error = ""
			ELSE
				ls_error = ls_error + ' $$HEX35$$130435043d04350440043004460438044f0420003e044104420430043d043e0432043b0435043d04300420003f043e043b044c0437043e0432043004420435043b0435043c04$$ENDHEX$$.'
				GOTO ERROR_EXIT
			END IF
		else
			//$$HEX20$$1f044204380447043a04300420001d04150420003f043e0441044204300432043b0435043d043004$$ENDHEX$$, $$HEX61$$3a043e043c04380441044104380438042000410420003d0435044104340430043d043d044b043c04380420003e0440043804330438043d0430043b0430043c04380420003d043504200031044304340443044204200032043a043b044e04470435043d044b042000320420003e0442044704510442044b042000$$ENDHEX$$($$HEX7$$3e044804380431043a0438042000$$ENDHEX$$"<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>" $$HEX2$$38042000$$ENDHEX$$"<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>")
			IF MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$",  ls_error + "~r~r$$HEX8$$130430043b043e0447043a0430042000$$ENDHEX$$'$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$' $$HEX10$$3d043504200030043a044204380432043d043004$$ENDHEX$$.~r~r$$HEX28$$1f0440043e0434043e043b043604380442044c042000330435043d04350440043004460438044e0420003e0442044704350442043e043204$$ENDHEX$$, $$HEX17$$31043504370420004d0442043804450420003a043e043c0438044104410438043904$$ENDHEX$$?", Question!, YesNo!) = 1 THEN
				//$$HEX9$$1e0431043d0443043b044f0435043c042000$$ENDHEX$$ls_error, $$HEX44$$420430043a0420003a0430043a0420003f043e043b044c0437043e0432043004420435043b044c04200040043504480438043b0420003f0440043e0434043e043b043604300442044c0420004004300431043e0442044304$$ENDHEX$$.
				ls_error = ""
			ELSE
				ls_error = ls_error + ' $$HEX35$$130435043d04350440043004460438044f0420003e044104420430043d043e0432043b0435043d04300420003f043e043b044c0437043e0432043004420435043b0435043c04$$ENDHEX$$.'
				GOTO ERROR_EXIT
			END IF
		end if
	end if
	//----------------------------
	select @@SPID, HOST_NAME(), suser_name(), GetDate() INTO :ll_spid, :ls_host_name, :ls_user_name, :ldt_report_ready_dt from (select 'One' as 'X') T using sqlca;
	//ldt_report_start_dt = datetime (today (), now ())
	
	//select @host_name = HOST_NAME()
	//    -- $$HEX41$$170430043f043804480435043c042000320420003b043e0433042000340430043d043d044b04350420003f043e042000330435043d0435044004300446043804380420003e0442044704510442043e043204$$ENDHEX$$.
	//datetime ldt_report_ready_dt
	//datetime ldt_report_start_dt
	//datetime ldt_generation_start
	
	/*
	--id, 
	id_group, grouping, our_subj_id, entity_id, system, recep_name, insure_kind, com_currency
	, com_type, ag_id, flag_official, com_sum, rep_id, rep_sum, com_count, storno_sum, info
	, rep_number, sign_elec, id_dover
	, generation_auto, report_ready_dt, rep_sum_new, storno_sum_new, spid, report_start_dt, register_operator, generation_start
	, Report_time
	*/
	
	ls_generation_step = "$$HEX19$$1f0440043e043204350440043a04300420003e0440043804330438043d0430043b043e043204$$ENDHEX$$. "
	insert dbo.ais_report_generate_log 
	(id_group, grouping, our_subj_id, entity_id, system, recep_name, insure_kind, com_currency
		  , com_type, ag_id, flag_official, com_sum, rep_id, rep_sum, com_count, storno_sum
		  , info
		  , rep_number, sign_elec, id_dover, generation_auto
		  , report_ready_dt, rep_sum_new, storno_sum_new, spid, report_start_dt, register_operator, generation_start
		  , Report_time)
	values (NULL, NULL, -1, -1, '%', NULL, NULL, NULL
		  , '%', NULL, NULL, NULL, NULL, NULL, :ll_rowcount_selected, NULL
		  , " <$$HEX1$$2004$$ENDHEX$$:" + case 0 when 1 then "$$HEX9$$22043504410442043e0432044b0439042000$$ENDHEX$$" else Null end + case 0 when 0 then "$$HEX6$$2004430447043d043e043904$$ENDHEX$$" when 1 then "$$HEX7$$1004320442043e043c0430044204$$ENDHEX$$" end 
				+ "; $$HEX1$$1f04$$ENDHEX$$:" + "golden" + "; $$HEX1$$2104$$ENDHEX$$:" + "DB" + "; H:" + :ls_host_name + "; SP:" + :ls_generation_step + :ls_error + ">"
		  , NULL, -1, NULL, 0
		  , :ldt_report_ready_dt, NULL, NULL, :ll_spid, :ldt_report_start_dt, :ls_user_name, :ldt_generation_start
		  , convert(datetime, cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60/24)*24 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60)*60 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60)*60 as varchar(2))
						+ "." + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt) - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000)*1000 as varchar(3)), 20)
	)
	using sqlca; 
	IF sqlca.sqlcode <> 0 THEN
		ls_error =  "$$HEX49$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e0432042000$$ENDHEX$$" + ls_generation_step + "~r" + sqlca.sqlerrtext
		//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
		GOTO ERROR_EXIT
	END IF
	sqlca.of_commit()
	
	//----------------------------
	//$$HEX27$$1d04300434043e04200032043e0441044104420430043d043e043204380442044c04200037043d043004470435043d04380435042000$$ENDHEX$$ll_row, $$HEX45$$3e043d043e04200021043d043e043204300420003f0440043e043204350440044f0435043c0420003d0430043b043804470438043504200032044b043104400430043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$
	//$$HEX19$$220435043f04350440044c0420004d0442043e0420003d04350420003d04430436043d043e04$$ENDHEX$$, ll_row $$HEX13$$3c044b0420003d0435042000420440043e043304300435043c04$$ENDHEX$$!!
	//ll_row = dw_list.GetSelectedRow(0)
	//if ll_row <= 0 then ll_row = dw_list.getrow()
	//if ll_row <= 0 then 
	//	//return 0
	//	ls_error =  "$$HEX21$$1d0435044204200032044b043104400430043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$!"
	//	GOTO ERROR_EXIT
	//end if
	
	// $$HEX41$$1f044b044204300435043c0441044f0420003e043f0440043504340435043b04380442044c0420003a043e043c043f0430043d0438044e0420003f043e04200043043c043e043b04470430043d0438044e04$$ENDHEX$$
	if dw_list.inv_parmlinkage.of_getparmvalue("company_id", la_value) <> 1 then
		//MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX27$$1e044804380431043a04300420003e043f0440043504340435043b0435043d0438044f0420003a043e043c043f0430043d0438043804$$ENDHEX$$")
		//return 0
		ls_error =  "$$HEX28$$1e044804380431043a04300420003e043f0440043504340435043b0435043d0438044f0420003a043e043c043f0430043d04380438042000$$ENDHEX$$(1)."
		GOTO ERROR_EXIT
	ELSE
		ld_company_id = Dec(la_value)
		
		IF nvl(ld_company_id, 0) = 0 then
			//if many then 1 or empty --Gurin
			//Select filial if no one message
			//MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX27$$1e044804380431043a04300420003e043f0440043504340435043b0435043d0438044f0420003a043e043c043f0430043d0438043804$$ENDHEX$$")
			//return 0
			ls_error =  "$$HEX28$$1e044804380431043a04300420003e043f0440043504340435043b0435043d0438044f0420003a043e043c043f0430043d04380438042000$$ENDHEX$$(2)."
			GOTO ERROR_EXIT
		end if
	END IF
	// $$HEX54$$1f043004400430043c043504420440044b04200034043b044f0420003e043a043d04300420004104200032044b0431043e0440043e043c04200041043f043e0441043e0431043004200044043e0440043c04380440043e04320430043d0438044f04200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$
	//dw_list.inv_parmlinkage.of_setparmvalue("com_type", dw_list.GEtItemString(ll_row, "com_type"))	
	dw_list.inv_parmlinkage.of_setparmvalue("com_type", dw_filter.GEtItemString(1, "com_type"))	//SYBASE-5543 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2019-06-05 $$HEX26$$1f043e04470435043c04430420003104400430043b04380420003d0435042000380437042000440438043b044c04420440043004$$ENDHEX$$?
	dw_list.inv_parmlinkage.of_setparmvalue("rep_com_type", string(dw_filter.GEtItemDecimal(1, "flag_official")))
	dw_list.inv_parmlinkage.of_setparmvalue("rep_group", -1)
	dw_list.inv_parmlinkage.of_setparmvalue("rep_number", "")
	dw_list.inv_parmlinkage.of_setparmvalue("all_filials", 0)	//SYBASE-9491 Gurin
	
	//SYBASE-5543 $$HEX10$$1504340438043d044b043904200030043a044204$$ENDHEX$$-$$HEX12$$3e044204470435044204200034043b044f04200024041b04$$ENDHEX$$. $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2019-06-05. $$HEX17$$14043e0431043004320438043b0420003f043004400430043c043504420440042000$$ENDHEX$$"agent_typ"
	ls_agent_type = string(dw_filter.GEtItemString(1, "agent_type"))
	dw_list.inv_parmlinkage.of_setparmvalue("agent_type", ls_agent_type)
	
	dw_list.inv_parmlinkage.of_setselectwindow("w_generate_report_accept", "w")
	
	// $$HEX10$$1e0442043a0440044b043204300435043c042000$$ENDHEX$$RESPONSE $$HEX40$$3e043a043d043e0420004104200032044b0431043e0440043e043c04200041043f043e0441043e0431043004200044043e0440043c04380440043e04320430043d0438044f04200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$
	dw_list.inv_parmlinkage.of_openselectwindow()
	sqlca.AutoCommit = TRUE		//$$HEX21$$12043e0441044104420430043d043e04320438043c04200037043d043004470435043d04380435042000$$ENDHEX$$sqlca.AutoCommit = TRUE $$HEX20$$3f043e0441043b0435042000370430043a0440044b04420438044f0420003e043a043d0430042000$$ENDHEX$$"w_generate_report_accept", $$HEX11$$3e043d043e04200041043b0435044204300435044204$$ENDHEX$$!
	if dw_list.inv_parmlinkage.of_getparmvalue("flag_external", la_flag_external) <> 1 then return 0
	li_flag_external = nvl(Long(la_flag_external), -1)
	
	// $$HEX21$$12043e0437043204400430044904300435043c044b04390420003f043004400430043c04350442044004$$ENDHEX$$: $$HEX19$$41043f043e0441043e043104200044043e0440043c04380440043e04320430043d0438044f04$$ENDHEX$$
	IF dw_list.inv_parmlinkage.of_getparmvalue("rep_group", la_group) <> 1 then 
		ls_error =  "$$HEX45$$1e044804380431043a04300420003f0440043804200032044b0431043e0440043504200041043f043e0441043e0431043004200044043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043004$$ENDHEX$$."
		GOTO ERROR_EXIT
	END IF
	
	ll_group = nvl(Long(la_group), -1)
	
	if ll_group < 0 then 
		//return 0
		ls_error =  "$$HEX36$$1d043504200032044b043104400430043d04200041043f043e0441043e043104200044043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043004$$ENDHEX$$."
		GOTO ERROR_EXIT
	end if
	ls_user_rep_number = ""
	
	if ll_group = 0 then	// $$HEX31$$34043e043104300432043b0435043d0438043504200032042000410443044904350441044204320443044e0449043804390420003e044204470435044204$$ENDHEX$$
		if dw_list.inv_parmlinkage.of_getparmvalue("rep_id", la_value) <> 1 then return 0
		ld_rep_id = nvl(Dec(la_value),  - 1)
		if ld_rep_id <= 0 then
			//MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX15$$1e04420447043504420420003d043504200032044b043104400430043d04$$ENDHEX$$!")
			//return 0
			ls_error =  "$$HEX16$$1d043504200032044b043104400430043d0420003e0442044704350442042000$$ENDHEX$$~r~n$$HEX35$$34043b044f04200034043e043104300432043b0435043d0438044f04200032042000410443044904350441044204320443044e0449043804390420003e044204470435044204$$ENDHEX$$'!"
			GOTO ERROR_EXIT
		end if
		
		// $$HEX16$$1f0440043e043204350440043a04300420003e04420447043504420430042000$$ENDHEX$$SYBASE-2083 $$HEX14$$13043e043b043e043204300447043504320430042000150412042000$$ENDHEX$$23/01/2014
		li_res =  uf_check_report(dw_list, ld_rep_id)  
		IF li_res = -1   then 
			//return 0
			ls_error =  "$$HEX27$$1e044804380431043a04300420003f044004380420003f0440043e043204350440043a04350420003e04420447043504420430042000$$ENDHEX$$ID = " + string(ld_rep_id)
			GOTO ERROR_EXIT
		end if
		
	elseif ll_group = 3 then  // $$HEX22$$340430043d043d044b043504200031043504370420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$, $$HEX18$$37043004340430043d0420003d043e043c043504400420003e0442044704350442043004$$ENDHEX$$
		if dw_list.inv_parmlinkage.of_getparmvalue("rep_number", la_value) <> 1 then 
			//return 0
			ls_error =  "$$HEX22$$140430043d043d044b043504200031043504370420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$, $$HEX32$$3d043e043c043504400420003e0442044704350442043004200037043004340430043d0420003f043e043b044c0437043e0432043004420435043b0435043c04$$ENDHEX$$. ~r~n$$HEX30$$1e044804380431043a04300420003f043e043b044304470435043d0438044f0420003d043e043c0435044004300420003e0442044704350442043004$$ENDHEX$$."
			GOTO ERROR_EXIT
		end if
		ls_user_rep_number = nvl(string(la_value), "")
		if ls_user_rep_number = "" then
			ls_error =  "$$HEX22$$140430043d043d044b043504200031043504370420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$.~r~n$$HEX21$$1d043504200037043004340430043d0420003d043e043c043504400420003e0442044704350442043004$$ENDHEX$$."
			GOTO ERROR_EXIT
		end if
	end if
	
	// SYBASE-14271 $$HEX12$$11043e04330430043a043e04320441043a04380439042000$$ENDHEX$$20.06.2024.
	// $$HEX21$$12043e0437043204400430044904300435043c044b04390420003f043004400430043c04350442044004$$ENDHEX$$: $$HEX15$$41043f04380441043e043a0420003f043e043a0440044b04420438043904$$ENDHEX$$
	IF ll_group = 6 then
		IF dw_list.inv_parmlinkage.of_getparmvalue("cover_name_list", la_cover_name_list) <> 1 then 
			ls_error =  "$$HEX33$$1e044804380431043a04300420003f0440043804200032044b0431043e0440043504200041043f04380441043a04300420003f043e043a0440044b04420438043904$$ENDHEX$$."
			GOTO ERROR_EXIT
		END IF
		
		ls_cover_name_list = nvl(String(la_cover_name_list), '$$HEX3$$120441043504$$ENDHEX$$')
		
		if Mid(ls_cover_name_list, 1, 4) = '$$HEX3$$120441043504$$ENDHEX$$;' then
			ls_cover_name_list = '$$HEX3$$120441043504$$ENDHEX$$'
		elseif Pos(lower(ls_cover_name_list),lower('$$HEX13$$1004320442043e043c043004420438044704350441043a043804$$ENDHEX$$')) > 0 then
			ls_cover_name_list = '$$HEX13$$1004320442043e043c043004420438044704350441043a043804$$ENDHEX$$'
		end if
	END IF
	
	//----------------------------------------------------------------------------------------------------------------------------
	//		$$HEX29$$1804210425041e0414041d042b0415042000140410041d041d042b041504200014041b042f042000130415041d04150420041004260418041804$$ENDHEX$$
	//----------------------------------------------------------------------------------------------------------------------------
	// $$HEX8$$21043e0437043404300435043c042000$$ENDHEX$$datastore $$HEX29$$34043b044f042000370430043f0438044104380420003e0442043e043104400430043d043d044b04450420001a04120420003204200011041404$$ENDHEX$$
	lds_com = create datastore
	lds_com.DataObject =  'd_ds_user_commission_for_report'
	lds_com.SetTransObject(sqlca)
													
	SetPointer(HourGlass!)
	
	// SYBASE-3330 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$.19.04.2016 $$HEX10$$40043004370440043504480435043d0438043504$$ENDHEX$$
	IF gnv_app.ib_admin_role THEN
		li_ignore_closed_period = 0
	ELSE
		li_ignore_closed_period = -1
	END IF
	ls_closed_period_info = ''  
	ll_closed_count = 0
	lb_check_work_date =  false
	ll_Current_row = 0
	
	// $$HEX29$$1a043e043f0438044004430435043c0420003e0442043e043104400430043d043d044b0435042000370430043f04380441043804200032042000$$ENDHEX$$datastore
	//$$HEX66$$2104200041043504400432043504400430042000110414042000470438044204300435043c042000420435043a044304490443044e04200034043004420443042000380420003204400435043c044f04200034043b044f0420003b043e04330430042000330435043d0435044004300446043804380420003e0442044704510442043004$$ENDHEX$$.
	//ldt_report_start_dt = datetime (today (), now ())
	select GetDate() INTO :ldt_report_start_dt from (select 'One' as 'X') T using sqlca;
	
	ld_today = Date(ldt_report_start_dt)
	ld_entity_id_prev = 0
	li_check_group_6_sum = 0
	SetNull(ls_cover_name_list_by_entity)
	//$$HEX37$$270438044204300435043c0420003d043e043c043504400420003f043504400432043e043904200032044b04340435043b0435043d043d043e0439042000370430043f04380441043804$$ENDHEX$$, $$HEX24$$3d0430042000320441044f043a0438043904200041043b04430447043004390420003504490451042000400430043704$$ENDHEX$$. $$HEX29$$200430043d043504350420003c044b0420004d0442043e04200047043804420430043b0438042000320420004104420440043e043a0435042000$$ENDHEX$$93
	ll_row = dw_list.GetSelectedRow(0)
	
	DO WHILE (ll_row > 0)
		ll_Current_row = ll_Current_row + 1
		is_MicroHelp = "$$HEX29$$1a043e043f0438044004430435043c0420003e0442043e043104400430043d043d044b0435042000370430043f04380441043804200032042000$$ENDHEX$$datastore: " + ". $$HEX21$$1e043104400430043104300442044b04320430044e0420004104420440043e043a044304200016212000$$ENDHEX$$" + string(ll_row) + " (" + string(ll_Current_row) + " $$HEX3$$380437042000$$ENDHEX$$" + string(ll_Selected) + ")"
		w_frame_ag.SetMicroHelp(is_MicroHelp)
		
		//SYBASE-14599 $$HEX63$$1e043304400430043d043804470435043d043804350420003d043004200044043e0440043c04380440043e04320430043d043804350420003e0442044704350442043e0432042000410420003304400443043f043f04380440043e0432043a043e04390420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$. 2024-07-23 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.
		//$$HEX54$$400430043704400435044804380442044c04200044043e0440043c04380440043e04320430043d043804350420003e0442044704350442043e043204200042043e043b044c043a043e04200034043b044f0420003f043e0441044004350434043d0438043a043e0432042000$$ENDHEX$$
		//$$HEX3$$10041e042000$$ENDHEX$$"$$HEX16$$1004120422041e042000240418041d0410041d0421042000110410041d041a04$$ENDHEX$$" (CB_id 2448119)  entity_id = 58173
		//$$HEX21$$10043a04460438043e043d04350440043d043e04350420003e043104490435044104420432043e042000$$ENDHEX$$"$$HEX5$$20041e041b042c042404$$ENDHEX$$" (CB_id 135335567)	entity_id = 6284
		if ll_group = 6 then
			ld_entity_id =  dw_list.object.entity_id[ll_row]
			
			  if ld_entity_id <> ld_entity_id_prev then 
				li_check_group_6 = 0
			//$$HEX16$$34043b044f0420003304400443043f043f04420440043e0432043a0438042000$$ENDHEX$$6 ($$HEX12$$3f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$) $$HEX39$$3f0440043e043204350440044f0435043c0420003d0430043b04380447043804350420003f043e0441044004350434043d0438043a0430042000320420004204300431043b043804460435042000$$ENDHEX$$ais_cover_type_subj_id
			//select count(1) INTO :li_check_group_6 from dbo.ais_cover_type_subj_id T where T.entity_id = :ld_entity_id using sqlca;
			
			//$$HEX5$$150441043b0438042000$$ENDHEX$$entity_name = '$$HEX3$$120441043504$$ENDHEX$$', $$HEX13$$42043e0420003c043e0436043d043e0420003204410435043c04$$ENDHEX$$, $$HEX17$$38043d04300447043504200042043e043b044c043a043e042000420435043c042000$$ENDHEX$$entity_id, $$HEX17$$3a0442043e0420003504410442044c0420003204200041043f04380441043a043504$$ENDHEX$$.
			//$$HEX11$$2104350439044704300441042000420430043c042000$$ENDHEX$$"$$HEX13$$22043e043b044c043a043e04200041043f04380441043e043a04$$ENDHEX$$;$$HEX3$$120441043504$$ENDHEX$$"
			//$$HEX18$$23043104400430043b042000120441043504200014043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 20.08.2024 SYBASE-14769
			//select count(1) INTO :li_check_group_6 from dbo.ais_cover_type_subj_id T where T.entity_id = :ld_entity_id or T.entity_id = -1 and T.entity_name = '$$HEX3$$120441043504$$ENDHEX$$' using sqlca;
			//$$HEX23$$150441043b04380420003f043e0441044004350434043d0438043a0430042000420430043c0420003d0435044204$$ENDHEX$$, $$HEX20$$3a043e043c0438044104410438044e0420003d043504200032043a043b044e044704300435043c04$$ENDHEX$$.
				select cover_name INTO :ls_cover_name_list_by_entity from dbo.ais_cover_type_subj_id T 
				where entity_id = :ld_entity_id and date_from <= :ld_today and date_to >= :ld_today 
				using sqlca;
	
					if sqlca.SQLCode = 100 then 
					SetNull(ls_cover_name_list_by_entity)		// $$HEX24$$3d0435044204200030043a044204430430043b044c043d043e0433043e0420003f043e043a0440044b04420438044f04$$ENDHEX$$
						
					select 1 INTO :li_check_group_6 from dbo.ais_cover_type_subj_id T where T.entity_id = :ld_entity_id using sqlca;
						if sqlca.SQLCode = 100 then &
						 li_check_group_6 = 0
				else
					li_check_group_6 = 1
				end if
				
				li_check_group_6_sum = li_check_group_6_sum + nvl(li_check_group_6,0)	// $$HEX43$$34043b044f04200044043e0440043c043804400432043e0430043d0438044f04200034043804300433043d043e044104420438044704350441043a043e0433043e04200041043e043e043104490435043d0438044f04$$ENDHEX$$
				ld_entity_id_prev = ld_entity_id
			 end if // if ld_entity_id <> ld_entity_id_prev
	
			if li_check_group_6 = 0 then
				//$$HEX65$$14043e0431043004320438043c0420003a043e043c043c0435043d044204300440043804390420003e0420003d04350432043e0437043c043e0436043d043e04410442043804200041043e043704340430043d0438044f0420003e0442044704510442043e04320420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$
				dw_list.SetItem (ll_row, "comment", '$$HEX19$$120420003e04420447045104420420003d043504200032043a043b044e044704300435043c04$$ENDHEX$$. $$HEX29$$1f043e0441044004350434043d0438043a04300420003d043504420420003204200041043f044004300432043e0447043d0438043a0435042000$$ENDHEX$$"$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$"!')
				GOTO NEXT_ROW
				
			elseif IsNull(ls_cover_name_list_by_entity) then
				dw_list.SetItem (ll_row, "comment", '$$HEX19$$120420003e04420447045104420420003d043504200032043a043b044e044704300435043c04$$ENDHEX$$. $$HEX29$$1f043e0441044004350434043d0438043a0420003504410442044c0420003204200041043f044004300432043e0447043d0438043a0435042000$$ENDHEX$$"$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$", $$HEX50$$3d043e0420003d0435044204200034043504390441044204320443044e044904380445042000430441043b043e0432043804390420003d04300420003404300442044304200041043e043704340430043d0438044f0420003e0442044704350442043004$$ENDHEX$$!')
				GOTO NEXT_ROW
			else 
				dw_list.SetItem (ll_row, "comment", '$$HEX29$$12043a043b044e044704300435043c042000320420003e04420447045104420420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$. $$HEX29$$1f043e0441044004350434043d0438043a0420003504410442044c0420003204200041043f044004300432043e0447043d0438043a0435042000$$ENDHEX$$"$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$".')
			end if
		end if
		
		/*
		// SYBASE-11823 $$HEX57$$12043e0437043d0430043304400430043604340435043d043804350420003f043e0441044004350434043d0438043a043e04320420003f043e04370438044604380438042000210422041e0420041d041e04200034043b044f0420001a0412042000310440043e043a04350440043e043204$$ENDHEX$$.
		// $$HEX12$$11043e04330430043a043e04320441043a04380439042000$$ENDHEX$$11.03.2024 $$HEX5$$350441043b0438042000$$ENDHEX$$state_reversat = 2 - $$HEX21$$370430043f0438044104300442044c0420003a043e043c043c0435043d04420430044004380439042000$$ENDHEX$$"$$HEX23$$1a04120420003204200016041804200041044204300442044304410420001e0442043b043e04360435043d043e04$$ENDHEX$$".
		if NVL(dw_list.object.state_reversat[ll_row], 0) = 2 then
			
			ll_com_id = dw_list.object.com_id[ll_row]
	
			update dbo.correct_data set
				purpose = '$$HEX15$$1a0412042000320420001604180420004104420430044204430441042000$$ENDHEX$$"$$HEX8$$1e0442043b043e04360435043d043e04$$ENDHEX$$"'
			where com_id in (:ll_com_id /*, :ll_correct_com_id*/)
			using sqlca;	
	
		end if
		*/
		li_res = NVL(dw_list.object.state_reversat[ll_row], 0)
		// $$HEX35$$1e044204310438044004300435043c04200042043e043b044c043a043e042000430442043204350440043604340435043d043d044b0435042000370430043f04380441043804$$ENDHEX$$, $$HEX20$$3d043504200032043a043b044e04470435043d043d044b04350420003204200030043a0442044b04$$ENDHEX$$-$$HEX6$$3e0442044704350442044b04$$ENDHEX$$
		// SYBASE-11823 $$HEX57$$12043e0437043d0430043304400430043604340435043d043804350420003f043e0441044004350434043d0438043a043e04320420003f043e04370438044604380438042000210422041e0420041d041e04200034043b044f0420001a0412042000310440043e043a04350440043e043204$$ENDHEX$$.
		// $$HEX12$$11043e04330430043a043e04320441043a04380439042000$$ENDHEX$$11.03.2024 $$HEX16$$34043e0431043004320438043b042000430441043b043e043204380435042000$$ENDHEX$$state_reversat <> 2 - $$HEX12$$1d04150420001e042204110418042004100422042c042000$$ENDHEX$$($$HEX19$$3d043504200032043a043b044e044704300442044c042000320420003e044204470451044204$$ENDHEX$$) $$HEX8$$3a043e043c0438044104410438043804$$ENDHEX$$, $$HEX35$$38043c0435044e044904380435042000320420003604430440043d0430043b0435042000380437043c0435043d0435043d043804390420004104420430044204430441042000$$ENDHEX$$"$$HEX8$$1e0442043b043e04360435043d043e04$$ENDHEX$$".
		IF (dw_list.object.state[ll_row] = 'A' or dw_list.object.state[ll_row] = 'D') and NVL(dw_list.object.rep_id[ll_row], -1) <= 0 and NVL(dw_list.object.state_reversat[ll_row], 0) <> 2 THEN 
			
			//----------------------------------------------------------------------------------------------------------------
			// SYBASE-4860 $$HEX56$$14043e043104300432043b0435043d043804350420003c043504450430043d04380437043c043004200032044b0432043e043404300420003e044804380431043e043a0420003f04400438042000330435043d0435044004300446043804380420003e04420447043504420430042000$$ENDHEX$$($$HEX26$$34043004420430042000430432043e043b044c043d0435043d0438044f04200041043e0442044004430434043d0438043a043004$$ENDHEX$$) $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 24.05.2018 $$HEX1$$3304$$ENDHEX$$.
			//$$HEX56$$1f0440043e043204350440044f0435043c0420003d04430436043d043e0420003b04380420003104430434043504420420003a043e043d04420440043e043b043b04380440043e043204300442044c04200034043004420443042000430432043e043b043d0435043d0438044f040900$$ENDHEX$$
			//----------------------------------------------------------------------------------------------------------------
			if	dw_list.object.com_type[ll_row] ='S' or dw_list.object.com_type[ll_row] ='E' then lb_check_work_date = true
			//----------------------------------------------------------------------------------------------------------------
			// SYBASE-3330 $$HEX33$$11043b043e043a04380440043e0432043a043004200032044b043f043b043004420420001a041204200013043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$.19.04.2016
			//----------------------------------------------------------------------------------------------------------------
			IF li_ignore_closed_period <> 1 THEN
				li_res = uf_check_closed_period(-1, dw_list.object.com_id[ll_row],  ls_error)
			ELSE
				li_res = 1
			END IF
			IF li_res  = -2   THEN   // $$HEX10$$1e044804380431043a0430042000110414042000$$ENDHEX$$- $$HEX29$$3f04400435043a04400430044904300435043c0420004004300431043e0442044304200041042000370430043f0440043e04410430043c043804$$ENDHEX$$
				ls_error =  ls_error +  "~r~r$$HEX30$$12044b043f043e043b043d0435043d043804350420003e043f0435044004300446043804380420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$" 
				GOTO ERROR_EXIT
			ELSEIF li_res  < 0 THEN
				ls_num_agreement =  dw_list.object.num_agreement[ll_row] 
				ld_com_sum =  dw_list.object.upd_com_sum[ll_row] 
				ld_paym_date =  dw_list.object.payment_date[ll_row] 
				IF li_ignore_closed_period =0  THEN
					IF MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", ls_error + '~r'  +ls_num_agreement +', $$HEX3$$1a0412042000$$ENDHEX$$' + & 
														string(ld_com_sum, '#,##0.00') + '$$HEX3$$400443043104$$ENDHEX$$. $$HEX3$$3e0442042000$$ENDHEX$$' + & 
														string(ld_paym_date, 'dd.mm.yyyy') +  & 
														"~r~r$$HEX34$$12043a043b044e044704300442044c0420003f043e0434043e0431043d044b04350420003a043e043c04380441044104380438042000320420003e044204470435044204$$ENDHEX$$?", Question!, YesNo!)  = 1 THEN 
						li_ignore_closed_period = 1
					ELSE
						li_ignore_closed_period = -1
					END IF
				END IF
				IF li_ignore_closed_period = -1 THEN
					ll_closed_count = ll_closed_count + 1  // $$HEX3$$3a043e043b04$$ENDHEX$$-$$HEX25$$32043e04200031043b043e043a04380440043e04320430043d043d044b04450420003a043e043c0438044104410438043904$$ENDHEX$$
					IF ll_closed_count <= 20 THEN
						ls_closed_period_info = ls_closed_period_info + '~r'  +ls_num_agreement +', $$HEX3$$1a0412042000$$ENDHEX$$' + & 
														string(ld_com_sum, '#,##0.00') + '$$HEX3$$400443043104$$ENDHEX$$. $$HEX3$$3e0442042000$$ENDHEX$$' + & 
														string(ld_paym_date, 'dd.mm.yyyy')
					END IF
				END IF
			END IF
			
			//mol sy-15074
			//SUPRT-13419 AIS - $$HEX32$$320420003e04420447043504420420003d043504200034043e043104300432043b044f044e04420441044f0420003a043e043c04380441044104380438042000$$ENDHEX$$3881546  2025-06-19 $$HEX10$$21044304400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX22$$180441043f044004300432043b0435043d0420003a043e0434042000370430043f0440043e04410430042000$$ENDHEX$$($$HEX13$$43043104400430043b0420003a04300432044b0447043a043804$$ENDHEX$$), $$HEX18$$34043e043104300432043b0435043d0420003a043e043d04420440043e043b044c042000$$ENDHEX$$SQLCode
			ld_com_id = dw_list.object.com_id[ll_row]
			  SELECT ais_commission.prior_rep_id,   
						ais_commission.bill_id  
				 INTO :ld_prior_rep_id,   
						:ld_bill_id  
				 FROM ais_commission  
				WHERE ais_commission.com_id = :ld_com_id using sqlca;
				if sqlca.SQLCode < 0 then 
					dw_list.SetItem (ll_row, "comment", '$$HEX98$$1e044804380431043a043004200032044b043f043e043b043d0435043d0438044f042000370430043f0440043e044104300420001f04400438043d04300434043b04350436043804420420003b04380420003a043e043c0438044104410438044f0420003f044004350434043204300440043804420435043b044c043d043e043c044304200030043a0442044304200038043b0438042000410447043504420443042000420438043f043004200032043704300438043c043e0437043004470451044204$$ENDHEX$$!')
					GOTO NEXT_ROW
				end if
				if nvl(ld_prior_rep_id,0) <>0 or nvl(ld_bill_id,0) <>0 then
					dw_list.SetItem (ll_row, "comment", '$$HEX19$$120420003e04420447045104420420003d043504200032043a043b044e044704300435043c04$$ENDHEX$$. $$HEX60$$1f04400438043d04300434043b04350436043804420420003f044004350434043204300440043804420435043b044c043d043e043c044304200030043a0442044304200038043b0438042000410447043504420443042000420438043f043004200032043704300438043c043e0437043004470451044204$$ENDHEX$$!')
					GOTO NEXT_ROW
				end if
			//----------------------------------------------------------------------------------------------------------------		
			
			IF li_res = 1 or li_ignore_closed_period   = 1 THEN  // SYBASE-3330 $$HEX63$$1d0435044204200031043b043e043a04380440043e0432043a04380420003d043004200032044b043f043b0430044204430420001a041204200038043b04380420003504410442044c04200040043004370440043504480435043d04380435042000300434043c0438043d043804410442044004300442043e0440043004$$ENDHEX$$
				//SYBASE-7595 2021-01-07 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX3$$100418042104$$ENDHEX$$. $$HEX23$$1f0440043e043204350440043a043004200037043d043004470435043d0438044f0420003f043e043b044f042000$$ENDHEX$$"$$HEX8$$1e0440043804330438043d0430043b04$$ENDHEX$$" $$HEX4$$3204200010041404$$ENDHEX$$/$$HEX24$$1404210420003f04400438042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$
				//$$HEX34$$170430043d043e0432043e0420003f043504400435044704380442044b043204300435043c04200037043d043004470435043d043804350420003f043e043b044f042000$$ENDHEX$$
				ls_update_foundation = dw_list.GetItemString(ll_row, "update_foundation")
				if pos(ls_update_foundation, "$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>", 1) > 1 or pos(ls_update_foundation, "$$HEX18$$40043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>", 1) > 1 then
					//$$HEX26$$120420003a043e043c043804410441043804380420003504410442044c04200043043f043e043c0438043d0430043d0438043504$$ENDHEX$$, $$HEX20$$470442043e0420001e0440043804330438043d0430043b0420003d04350420004104340430043d04$$ENDHEX$$
					//$$HEX13$$150441043b0438042000330430043b043e0447043a0430042000$$ENDHEX$$"$$HEX26$$12043a043b044e04470430044f0420001a0412042000310435043704200020003e0440043804330438043d0430043b043e043204$$ENDHEX$$" $$HEX7$$30043a044204380432043d043004$$ENDHEX$$, $$HEX25$$42043e04200037043d043004470435043d043804350420003f043e043b044f0420001e0440043804330438043d0430043b04$$ENDHEX$$=$$HEX63$$1d04350420004104340430043d042000380433043d043e0440043804400443043504420441044f04200038042000320441043504200032044b043104400430043d043d044b04350420001a041204200034043e043b0436043d044b0420003f043e043f043004410442044c042000320420003e0442044704350442044b04$$ENDHEX$$.
					if cbx_ignore_original.checked then 
						//$$HEX17$$1f044204380447043a04300420003f043e0441044204300432043b0435043d043004$$ENDHEX$$, $$HEX18$$380433043d043e04400438044004430435043c0420003e044804380431043a0438042000$$ENDHEX$$"<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>" $$HEX2$$38042000$$ENDHEX$$"<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>"
					else
						//$$HEX7$$1f044204380447043a0438042000$$ENDHEX$$"$$HEX26$$12043a043b044e04470430044f0420001a0412042000310435043704200020003e0440043804330438043d0430043b043e043204$$ENDHEX$$" $$HEX3$$3d0435044204$$ENDHEX$$, $$HEX32$$4d044204430420003a043e043c0438044104410438044e042000320420003e04420447045104420420003d043504200032043a043b044e044704300435043c04$$ENDHEX$$.
						GOTO NEXT_ROW
					end if
				end if	
				ll_r = lds_com.InsertRow(0)
				if ll_r <= 0  then
					ls_error = "$$HEX48$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$. $$HEX14$$1a043e043f04380440043e04320430043d0438043504200032042000$$ENDHEX$$DS."
					GOTO ERROR_EXIT
				end if
				lds_com.SetItem(ll_r, "com_id", dw_list.object.com_id[ll_row])
				lds_com.SetItem(ll_r, "com_type", dw_list.object.com_type[ll_row])
				lds_com.SetItem(ll_r, "recep_name", dw_list.object.recep_name[ll_row])
				//lds_com.SetItem(ll_r, "entity_id", dw_list.object.entity_id[ll_row])
				//$$HEX67$$170430043f043e043b043d0438043c042000400435043a04320438043704380442044b04200034043b044f0420003f0440043e043204350440043a04380420003404300442044b042000430432043e043b044c043d0435043d0438044f04200048044204300442043d044b044504200041043e0442044004430434043d0438043a043e043204$$ENDHEX$$
				if	dw_list.object.com_type[ll_row] ='S' or dw_list.object.com_type[ll_row] ='E' then
					lds_com.SetItem(ll_r, "entity_name", dw_list.object.sale_name[ll_row])
					//lds_com.SetItem(ll_r, "entity_id", dw_list.object.entity_id[ll_row])
					lds_com.SetItem(ll_r, "work_date_to", dw_list.object.work_date_to[ll_row])
				end if
				IF  dw_list.object.com_type[ll_row] = 'A' THEN
					IF NVL(dw_list.object.b2b_policy[ll_row], "NO") = "YES" THEN
						lds_com.SetItem(ll_r, "b2b", 1)
					ELSE
						lds_com.SetItem(ll_r, "b2b", 0)
					END IF	
				ELSE
					lds_com.SetItem(ll_r, "b2b", 0)
				END IF
	//$$HEX16$$34043b044f0420003304400443043f043f04420440043e0432043a0438042000$$ENDHEX$$6 ($$HEX12$$3f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$) $$HEX41$$41043e044504400430043d044f0435043c0420003f043e043a0440044b044204380435042000380420003a043e043d04420440043004330435043d0442043004200014043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 20.08.2024 SYBASE-14769
				if ll_group = 6 then
					lds_com.SetItem(ll_r, "entity_id", ld_entity_id) 
					
					if ls_cover_name_list = '$$HEX13$$1004320442043e043c043004420438044704350441043a043804$$ENDHEX$$' then
						lds_com.SetItem(ll_r, "cover_name", ls_cover_name_list_by_entity) 
					else
						lds_com.SetItem(ll_r, "cover_name", ls_cover_name_list) 
					end if	// ls_cover_name_list = '$$HEX13$$1004320442043e043c043004420438044704350441043a043804$$ENDHEX$$' 			
				end if	// ll_group = 6 
				lds_com.SetItem(ll_r, "spid",ll_spid)
			END IF
			
		END IF
		NEXT_ROW:
		ll_row = dw_list.GetSelectedRow(ll_row)
	LOOP
	ll_rowcount = lds_com.rowcount() 
	
	if ll_group = 6 and ll_rowcount = 0 then
		if li_check_group_6_sum = 0 then
			ls_error =  '$$HEX47$$1d043504200032044b043104400430043d043e0420003d04380420003e0434043d043e0433043e0420003f043e0441044004350434043d0438043a043004200038043704200041043f044004300432043e0447043d0438043a0430042000$$ENDHEX$$"$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$"!'
		else
			ls_error =  '$$HEX26$$1f043e0441044004350434043d0438043a043804200038043704200041043f044004300432043e0447043d0438043a0430042000$$ENDHEX$$"$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$" $$HEX43$$3d043504200038043c0435044e044204200034043504390441044204320443044904350433043e042000430441043b043e04320438044f0420003d0430042000340430044204430420003e0442044704350442043004$$ENDHEX$$!'
		end if
		//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
		GOTO ERROR_EXIT
	end if
	
	//ldt_report_start_dt = datetime (today (), now ())
	select GetDate() INTO :ldt_report_start_dt from (select 'One' as 'X') T using sqlca;
	ls_generation_step = "$$HEX18$$1a043e043f0438044004430435043c042000370430043f04380441043804200032042000$$ENDHEX$$DS. "
	select GetDate() INTO :ldt_report_ready_dt from (select 'One' as 'X') T using sqlca;
	insert dbo.ais_report_generate_log 
	(id_group, grouping, our_subj_id, entity_id, system, recep_name, insure_kind, com_currency
		  , com_type, ag_id, flag_official, com_sum, rep_id, rep_sum, com_count, storno_sum
		  , info
		  , rep_number, sign_elec, id_dover, generation_auto
		  , report_ready_dt, rep_sum_new, storno_sum_new, spid, report_start_dt, register_operator, generation_start
		  , Report_time)
	values (NULL, :ll_group, -1, -1, '%', NULL, NULL, NULL
		  , '%', NULL, NULL, NULL, NULL, NULL, :ll_rowcount, NULL
		  , " <$$HEX1$$2004$$ENDHEX$$:" + case 0 when 1 then "$$HEX9$$22043504410442043e0432044b0439042000$$ENDHEX$$" else Null end + case 0 when 0 then "$$HEX6$$2004430447043d043e043904$$ENDHEX$$" when 1 then "$$HEX7$$1004320442043e043c0430044204$$ENDHEX$$" end 
				+ "; $$HEX1$$1f04$$ENDHEX$$:" + "golden" + "; $$HEX1$$2104$$ENDHEX$$:" + "DB" + "; H:" + :ls_host_name + "; SP:" + :ls_generation_step + :ls_error + ">"
		  , NULL, -1, NULL, 0
		  , :ldt_report_ready_dt, NULL, NULL, :ll_spid, :ldt_report_start_dt, :ls_user_name, :ldt_generation_start
		  , convert(datetime, cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60/24)*24 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60)*60 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60)*60 as varchar(2))
						+ "." + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt) - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000)*1000 as varchar(3)), 20)
	)
	//from (select 'One' as 'X') T 
	using sqlca; 
	IF sqlca.sqlcode <> 0 THEN
		ls_error =  "$$HEX49$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e0432042000$$ENDHEX$$" + ls_generation_step + "~r" + sqlca.sqlerrtext
		//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
		GOTO ERROR_EXIT
	END IF
	sqlca.of_commit()
	
	//----------------------------------------------------------------------------------------------------------------
	// SYBASE-3330 $$HEX33$$11043b043e043a04380440043e0432043a043004200032044b043f043b043004420420001a041204200013043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$.19.04.2016
	//----------------------------------------------------------------------------------------------------------------
	IF ll_closed_count > 0 THEN 
		ls_error = '$$HEX25$$12044b043f043b0430044204300420001a04120420003704300431043b043e043a04380440043e04320430043d0430042000$$ENDHEX$$( $$HEX36$$3f043b04300442043504360438042000370430043a0440044b0442044b0445042000440438043d0430043d0441043e0432044b04450420003f043504400438043e0434043e043204$$ENDHEX$$), $$HEX13$$32044104350433043e042000370430043f043804410435043904$$ENDHEX$$: ' +string(ll_closed_count) + ls_closed_period_info
		IF ll_closed_count > 20 THEN ls_error = ls_error + ' $$HEX3$$380420004204$$ENDHEX$$.$$HEX1$$3404$$ENDHEX$$....'
		ll_rowcount = lds_com.rowcount() 
		IF ll_rowcount  = 0 THEN  GOTO ERROR_EXIT
	
		IF MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$",  ls_error + "~r~r$$HEX28$$1f0440043e0434043e043b043604380442044c042000330435043d04350440043004460438044e0420003e0442044704350442043e043204$$ENDHEX$$?", Question!, YEsNo!) <> 1 THEN
			ls_error = '$$HEX35$$130435043d04350440043004460438044f0420003e044104420430043d043e0432043b0435043d04300420003f043e043b044c0437043e0432043004420435043b0435043c04$$ENDHEX$$.'
			GOTO ERROR_EXIT
		ELSE
			//$$HEX9$$1e0431043d0443043b044f0435043c042000$$ENDHEX$$ls_error, $$HEX44$$420430043a0420003a0430043a0420003f043e043b044c0437043e0432043004420435043b044c04200040043504480438043b0420003f0440043e0434043e043b043604300442044c0420004004300431043e0442044304$$ENDHEX$$.
			ls_error = ""
		END IF
	END IF
	//----------------------------------------------------------------------------------------------------------------
	
	//----------------------------------------------------------------------------------------------------------------
	// SYBASE-4860 $$HEX56$$14043e043104300432043b0435043d043804350420003c043504450430043d04380437043c043004200032044b0432043e043404300420003e044804380431043e043a0420003f04400438042000330435043d0435044004300446043804380420003e04420447043504420430042000$$ENDHEX$$($$HEX26$$34043004420430042000430432043e043b044c043d0435043d0438044f04200041043e0442044004430434043d0438043a043004$$ENDHEX$$) $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 24.05.2018 $$HEX1$$3304$$ENDHEX$$.
	//$$HEX52$$1f0440043e043204350440044f0435043c0420003d0430043b0438044704380435042000430432043e043b0435043d043d044b044504200041043e0442044004430434043d0438043a043e0432042000380420003f0440043e0434043004320446043e0432040900$$ENDHEX$$
	//$$HEX26$$1f043e04200040043504370443043b044c0442043004420430043c0420004304340430043b044f0435043c042000380437042000$$ENDHEX$$ds $$HEX21$$34043b044f04200041043e043704340430043d0438044f0420003a043e043c0438044104410438043904$$ENDHEX$$
	//----------------------------------------------------------------------------------------------------------------
	
	if lb_check_work_date then
		li_res = uf_check_work_date(ref lds_com)
		if li_res < 0 then
			ls_error = "$$HEX31$$1e044804380431043a04300420003f0440043e043204350440043a04380420003404300442044b042000430432043e043b044c043d0435043d0438044f04$$ENDHEX$$."
			GOTO ERROR_EXIT
		end if	
	end if
	//$$HEX17$$12044b0445043e043404200034043b044f0420003e0442043b04300434043a043804$$ENDHEX$$
	//If Handle(GetApplication()) = 0 then return 0
	
	//----------------------------------------------------------------------------------------------------------------
	// $$HEX13$$1f0440043e043204350440044f0435043c0420003a043e043b04$$ENDHEX$$-$$HEX21$$32043e0420003e0442043e043104400430043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$
	ll_rowcount = lds_com.rowcount() 
	if ll_rowcount<= 0 then
		if ll_group = 6 then
			ls_error = "$$HEX56$$1e04420441044304420441044204320443044e0442042000340430043d043d044b043504200034043b044f04200044043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043e04320420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$.~r~n" + & 
			"$$HEX86$$1e0442044704350442044b0420003f043e0420003f043e043a0440044b04420438044f043c04200032043e0437043c043e0436043d043e042000410444043e0440043c04380440043e043204300442044c04200042043e043b044c043a043e04200034043b044f0420003f043e0441044004350434043d0438043a043e043204200038043704200041043f04380441043a043004200040043004370440043504480435043d043d044b044504$$ENDHEX$$."
		else
			ls_error = "$$HEX43$$1e04420441044304420441044204320443044e0442042000340430043d043d044b043504200034043b044f04200044043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043e043204$$ENDHEX$$."
		end if
		GOTO ERROR_EXIT
	end if
	
	//sqlca.usp_get_trancount( ld_trancount)
	// $$HEX24$$270438044104420438043c0420003204400435043c0435043d043d0443044e0420004204300431043b04380446044304$$ENDHEX$$
	//DELETE FROM user_commission_for_report WHERE spid = @@SPID using sqlca;
	DELETE FROM user_commission_for_report WHERE spid = :ll_spid using sqlca;
	IF sqlca.sqlcode <> 0 THEN
		ls_error =  "$$HEX48$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$. $$HEX25$$2304340430043b0435043d043804350420003f0435044004350434042000330435043d043504400430044604380435043904$$ENDHEX$$.~r" + sqlca.sqlerrtext
		//sqlca.of_rollback()	-- ROLLBACK $$HEX70$$37043404350441044c0420003104350441043f043e043b043504370435043d042000420430043a0420003a0430043a04200032044b043f043e043b043d044f043b04300441044c0420003f0440043e044104420430044f0420003e043f04350440043004460438044f042000410420003e0434043d043e04390420004204300431043b043804460435043904$$ENDHEX$$. 
		//$$HEX20$$1e043d04300420003b04380431043e04200032044b043f043e043b043d0438043b04300441044c04$$ENDHEX$$, $$HEX8$$3b04380431043e0420003d0435044204$$ENDHEX$$. $$HEX21$$150441043b04380420003f0440043e04380437043e0448043b04300420003e044804380431043a043004$$ENDHEX$$, $$HEX45$$42043e0420003d0438044704350433043e0420004104340435043b0430043d043e0420003d043504200031044b043b043e042000380420003e0442043a04300442044b043204300442044c0420003d0435044704350433043e04$$ENDHEX$$.
		//$$HEX74$$2204400430043d04370430043a04460438044f04200034043b044f04200041043e0432043c043504410442043d043e0433043e04200032044b0432043e043b043d0435043d0438044f04200041043b043504340443044e0449043504390420003e043f043504400430044604380438042000420443044204200042043e043604350420003d04350420003d04430436043d043004$$ENDHEX$$. $$HEX38$$2d044204380420003e043f0435044004300446043804380420003d0435042000370430043204380441044f04420420003e0434043d04300420003e044204200034044004430433043e043904$$ENDHEX$$.
		GOTO ERROR_EXIT
	END IF
	
	//sqlca.usp_get_trancount( ld_trancount)
	
	// $$HEX38$$21043e044504400430043d044f0435043c0420003e0442043e043104400430043d043d044b0435042000340430043d043d044b04350420003d04300420004104350440043204350440042000$$ENDHEX$$($$HEX7$$32043e0420003204400435043c04$$ENDHEX$$. $$HEX8$$4204300431043b043804460443042000$$ENDHEX$$user_commission_for_report)
	is_MicroHelp = "$$HEX37$$21043e044504400430043d044f0435043c0420003e0442043e043104400430043d043d044b0435042000340430043d043d044b04350420003d0430042000410435044004320435044004$$ENDHEX$$."
	w_frame_ag.SetMicroHelp(is_MicroHelp)
	//ldt_report_start_dt = datetime (today (), now ())
	select GetDate() INTO :ldt_report_start_dt from (select 'One' as 'X') T using sqlca;
	IF lds_com.update(TRUE, TRUE) <> 1 THEN
		ls_error =  "$$HEX48$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$. $$HEX26$$21043e044504400430043d044f0435043c042000340430043d043d044b04350420003d0430042000410435044004320435044004$$ENDHEX$$. ~r" + sqlca.sqlerrtext
		//sqlca.of_rollback()	-- ROLLBACK $$HEX70$$37043404350441044c0420003104350441043f043e043b043504370435043d042000420430043a0420003a0430043a04200032044b043f043e043b043d044f043b04300441044c0420003f0440043e044104420430044f0420003e043f04350440043004460438044f042000410420003e0434043d043e04390420004204300431043b043804460435043904$$ENDHEX$$. 
		//$$HEX20$$1e043d04300420003b04380431043e04200032044b043f043e043b043d0438043b04300441044c04$$ENDHEX$$, $$HEX8$$3b04380431043e0420003d0435044204$$ENDHEX$$. $$HEX21$$150441043b04380420003f0440043e04380437043e0448043b04300420003e044804380431043a043004$$ENDHEX$$, $$HEX45$$42043e0420003d0438044704350433043e0420004104340435043b0430043d043e0420003d043504200031044b043b043e042000380420003e0442043a04300442044b043204300442044c0420003d0435044704350433043e04$$ENDHEX$$.
		GOTO ERROR_EXIT
	END IF
	// $$HEX21$$170430043a0440044b043204300435043c0420004204400430043d04370430043a04460438044e040900$$ENDHEX$$//$$HEX32$$150441043b0438042000320420003d043004470430043b0435042000440443043d043a0446043804380420003f043e044104420430043204380442044c042000$$ENDHEX$$sqlca.AutoCommit = TRUE, $$HEX23$$42043e0420004104420440043e043a04300420003d0438043604350420003d04350420003d04430436043d043004$$ENDHEX$$.
	sqlca.of_commit()		//$$HEX16$$1d0430042000320441044f043a0438043904200041043b044304470430043904$$ENDHEX$$, $$HEX19$$3004200042043e04200041043b0435044204300435044204200038043d043e04330434043004$$ENDHEX$$.
	
	ls_generation_step = "$$HEX26$$21043e044504400430043d044f0435043c042000340430043d043d044b04350420003d0430042000410435044004320435044004$$ENDHEX$$. "
	select GetDate() INTO :ldt_report_ready_dt from (select 'One' as 'X') T using sqlca;
	insert dbo.ais_report_generate_log 
	(id_group, grouping, our_subj_id, entity_id, system, recep_name, insure_kind, com_currency
		  , com_type, ag_id, flag_official, com_sum, rep_id, rep_sum, com_count, storno_sum
		  , info
		  , rep_number, sign_elec, id_dover, generation_auto
		  , report_ready_dt, rep_sum_new, storno_sum_new, spid, report_start_dt, register_operator, generation_start
		  , Report_time)
	values (NULL, :ll_group, -1, -1, '%', NULL, NULL, NULL
		  , '%', NULL, NULL, NULL, NULL, NULL, :ll_rowcount, NULL
		  , " <$$HEX1$$2004$$ENDHEX$$:" + case 0 when 1 then "$$HEX9$$22043504410442043e0432044b0439042000$$ENDHEX$$" else Null end + case 0 when 0 then "$$HEX6$$2004430447043d043e043904$$ENDHEX$$" when 1 then "$$HEX7$$1004320442043e043c0430044204$$ENDHEX$$" end 
				+ "; $$HEX1$$1f04$$ENDHEX$$:" + "golden" + "; $$HEX1$$2104$$ENDHEX$$:" + "DB" + "; H:" + :ls_host_name + "; SP:" + :ls_generation_step + :ls_error + ">"
		  , NULL, -1, NULL, 0
		  , :ldt_report_ready_dt, NULL, NULL, :ll_spid, :ldt_report_start_dt, :ls_user_name, :ldt_generation_start
		  , convert(datetime, cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60/24)*24 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60)*60 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60)*60 as varchar(2))
						+ "." + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt) - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000)*1000 as varchar(3)), 20)
	)
	//from (select 'One' as 'X') T 
	using sqlca; 
	IF sqlca.sqlcode <> 0 THEN
		ls_error =  "$$HEX49$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e0432042000$$ENDHEX$$" + ls_generation_step + "~r" + sqlca.sqlerrtext
		//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
		GOTO ERROR_EXIT
	END IF
	sqlca.of_commit()
	
	//----------------------------------------------------------------------------------------------------------------------------
	//  $$HEX16$$24043e0440043c04380440043e04320430043d04380435042000380441044504$$ENDHEX$$.$$HEX16$$340430043d043d044b044504200037043004320435044004480435043d043e04$$ENDHEX$$
	//----------------------------------------------------------------------------------------------------------------------------
	//sqlca.usp_get_trancount( ld_trancount)
	
	//----------------------------------------------------------------------------------------------------------------------------
	//		$$HEX15$$130415041d04150420041004260418042f04200010041a0422041e041204$$ENDHEX$$-$$HEX7$$1e0422042704150422041e041204$$ENDHEX$$
	//----------------------------------------------------------------------------------------------------------------------------
	// $$HEX8$$21043e0437043404300435043c042000$$ENDHEX$$datastore $$HEX22$$4104200040043504370443043b044c0442043004420430043c04380420004004300441044704350442043004$$ENDHEX$$, $$HEX28$$3e043d043e04200020003f043e044104420440043e0435043d043e0420003d04300420003f0440043e044604350434044304400435042000$$ENDHEX$$usp_generate_report_2013,
	// $$HEX47$$320420003a043e0442043e0440043e043904200032044b043f043e043b043d044f043504420441044f0420003f0440043e044604350434044304400430042000330435043d04350440043004460438043804200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$.
	// $$HEX13$$12043e0437043204400430044904300435043c044b0439042000$$ENDHEX$$recordset - $$HEX26$$40043504370443043b044c0442043004420420004004300431043e0442044b0420003f0440043e04460435043404430440044b04$$ENDHEX$$
	//----------------------------------------------------------------------------------------------------------------------------
	//SYBASE-9491 $$HEX5$$13044304400438043d04$$ENDHEX$$
	//$$HEX22$$12044b043f043e043b043d044f043504420441044f0420003f0440043e044604350434044304400430042000$$ENDHEX$$dbo.usp_generate_report_2020_9490 $$HEX34$$410420003304400443043f043f04380440043e0432043a043e04390420003f043e042000440438043b04380430043b0430043c04200032043c043504410442043e042000$$ENDHEX$$
	// dbo.usp_generate_report_2020
	lds_result = CREATE datastore
	lds_result.DataObject =  'd_ds_generate_report_result_9490'		
	lds_result.SetTransObject(sqlca)
	
	// $$HEX26$$21043e044504400430043d044f0435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit	//$$HEX39$$2d0442043e04200031044b043b043e0420004104340435043b0430043d043e04200032042000410430043c043e043c0420003d043004470430043b0435042000440443043d043a04460438043804$$ENDHEX$$.
	//lb_autocommit = sqlca.AutoCommit
	//sqlca.AutoCommit = TRUE
	
	//sqlca.usp_get_trancount( ld_trancount)
	
	// $$HEX26$$21043e04310441044204320435043d043d043e042000330435043d04350440043004460438044f04200030043a0442043e043204$$ENDHEX$$-$$HEX8$$3e0442044704350442043e0432042000$$ENDHEX$$($$HEX24$$32044b043f043e043b043d044f043504420441044f042000320420003f0440043e044604350434044304400435042000$$ENDHEX$$usp_generate_report_2013 $$HEX4$$34043b044f042000$$ENDHEX$$lds_result (d_ds_generate_report_result_9490)
	is_MicroHelp = "$$HEX26$$21043e04310441044204320435043d043d043e042000330435043d04350440043004460438044f04200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$."
	w_frame_ag.SetMicroHelp(is_MicroHelp)
	
	//ldt_report_start_dt = datetime (today (), now ())
	select GetDate() INTO :ldt_report_start_dt from (select 'One' as 'X') T using sqlca;
	ls_generation_step = "$$HEX26$$21043e04310441044204320435043d043d043e042000330435043d04350440043004460438044f04200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$. $$HEX6$$1d043004470430043b043e04$$ENDHEX$$. "
	select GetDate() INTO :ldt_report_ready_dt from (select 'One' as 'X') T using sqlca;
	insert dbo.ais_report_generate_log 
	(id_group, grouping, our_subj_id, entity_id, system, recep_name, insure_kind, com_currency
		  , com_type, ag_id, flag_official, com_sum, rep_id, rep_sum, com_count, storno_sum
		  , info
		  , rep_number, sign_elec, id_dover, generation_auto
		  , report_ready_dt, rep_sum_new, storno_sum_new, spid, report_start_dt, register_operator, generation_start
		  , Report_time)
	values (NULL, :ll_group, -1, -1, '%', NULL, NULL, NULL
		  , '%', NULL, NULL, NULL, NULL, NULL, :ll_rowcount, NULL
		  , " <$$HEX1$$2004$$ENDHEX$$:" + case 0 when 1 then "$$HEX9$$22043504410442043e0432044b0439042000$$ENDHEX$$" else Null end + case 0 when 0 then "$$HEX6$$2004430447043d043e043904$$ENDHEX$$" when 1 then "$$HEX7$$1004320442043e043c0430044204$$ENDHEX$$" end 
				+ "; $$HEX1$$1f04$$ENDHEX$$:" + "golden" + "; $$HEX1$$2104$$ENDHEX$$:" + "DB" + "; H:" + :ls_host_name + "; SP:" + :ls_generation_step + :ls_error + ">"
		  , NULL, -1, NULL, 0
		  , :ldt_report_ready_dt, NULL, NULL, :ll_spid, :ldt_report_start_dt, :ls_user_name, :ldt_generation_start
		  , convert(datetime, cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60/24)*24 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60)*60 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60)*60 as varchar(2))
						+ "." + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt) - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000)*1000 as varchar(3)), 20)
	)
	//from (select 'One' as 'X') T 
	using sqlca; 
	IF sqlca.sqlcode <> 0 THEN
		ls_error =  "$$HEX49$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e0432042000$$ENDHEX$$" + ls_generation_step + "~r" + sqlca.sqlerrtext
		//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
		GOTO ERROR_EXIT
	END IF
	sqlca.of_commit()
	
	// $$HEX57$$2204400430043d04370430043a04460438044f0420003e0442043a0440044b04320430043504420441044f04200038042000370430043a0440044b04320430043504420441044f042000320420004504400430043d0438043c043e04390420003f0440043e04460435043404430440043504$$ENDHEX$$.
	li_debug = 0
	//$$HEX4$$1f04400438042000$$ENDHEX$$li_debug = 0 @spid = ll_spid = 10 $$HEX51$$3f0435044004350434043004510442042000320420003f0440043e0446043504340443044004430420003f044004380437043d0430043a042000370430043f04430441043a04300420003804370420004d0442043e0433043e0420003e043a043d0430042000$$ENDHEX$$"$$HEX26$$12043e0437043d0430043304400430043604340435043d043804350420003f043e0441044004350434043d0438043a043e043204$$ENDHEX$$", $$HEX40$$37043d043004470435043d04380435042000410430043c043e0433043e0420003e043f0440043504340435043b044f043504420441044f042000320420003f0440043e04460435043404430440043504$$ENDHEX$$
	//$$HEX4$$1f04400438042000$$ENDHEX$$li_debug = 1 @spid = ll_spid $$HEX30$$3f0435044004350434043004510442042000320420003f0440043e04460435043404430440044304200037043d043004470435043d04380435042000$$ENDHEX$$spid, $$HEX38$$470442043e0431044b042000370430043f04430441044204380442044c0420003504510420004004430447043a0430043c04380420003804370420001004400442043804370430043d043004$$ENDHEX$$
	if li_debug = 0 then 
		ll_spid_db = ll_spid
		ll_spid = 10
		//$$HEX56$$1f0435044004350434043004340438043c0420003204400435043c044f0420003d043004470430043b0430042000330435043d0435044004300446043804380420003e0442044704510442043e0432042000320420003e043a043d04350420003a043e043c0438044104410438043904$$ENDHEX$$.
		ls_user_rep_number = string(ldt_generation_start, "yyyy-mm-dd hh:mm:ss.fff") + "#" + ls_user_rep_number			//16.06.2021 19:57:57.473
	end if
	
	//SYBASE-9490 Gurin
	//ld_company_id $$HEX20$$3c043e04360435044204200038043c04350442044c04200037043d043004470435043d0438043504$$ENDHEX$$:
	//	-1 $$HEX14$$3b044e04310430044f0420003a043e043c043f0430043d0438044f04$$ENDHEX$$
	//	-2 $$HEX26$$32044b043104400430043d043e0420003d04350441043a043e043b044c043a043e0420003a043e043c043f0430043d0438043904$$ENDHEX$$
	// $$HEX55$$3b044e0431043e04350420003f043e043b043e0436043804420435043b044c043d043e04350420004704380441043b043e0420003e0437043d0430044704300435044204200032044b044b043104400430043d043d0443044e0420003a043e043c043f0430043d0438044e042000$$ENDHEX$$($$HEX6$$440438043b04380430043b04$$ENDHEX$$) 
	// $$HEX45$$150441043b0438042000320420003e043a043d0435042000130435043d04350440043004460438044f0420003e0442044704350442043e04320420003204350440043d0443043b043e0441044c0420003f043e043b0435042000$$ENDHEX$$"$$HEX20$$1104350437042000430447043504420430042000440438043b04380430043b04300420001a041204$$ENDHEX$$" $$HEX13$$41043e04200037043d043004470435043d04380435043c042000$$ENDHEX$$1, 
	// $$HEX36$$42043e042000320420003f0440043e044104350434044304400435042000380441043f043e043b044c043704430435043c04200032044b043104400430043d043d043e0435042000$$ENDHEX$$ld_company_id $$HEX15$$34043b044f0420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$
	IF dw_list.inv_parmlinkage.of_getparmvalue("all_filials", la_value) = 1 THEN
		ldc_all_filials = nvl(Dec(la_value),0) 
	END IF
	
	IF ll_group > 0 AND ldc_all_filials = 0 THEN		
		ld_company_id = 0
	ELSE
		IF ldc_all_filials = 1 THEN
			IF dw_list.inv_parmlinkage.of_getparmvalue("company_id", la_value) = 1 THEN
				ld_company_id = Dec(la_value)
			END IF
		END IF
	END IF
	
	//string ls
	//ls = 'company_id = ' + String(ld_company_id) + '~r' + ' ll_group = ' + String(ll_group) + '~r' + 'ld_rep_id = ' + String(ld_rep_id) + '~r' + 'user_rep_number = ' + String(ls_user_rep_number) + '~r' + 'SPID = ' + String(ll_spid)
	//MessageBox('SPID' ,ls)
	//return 0
	ll_rowcount = lds_result.Retrieve(ld_company_id,  ll_group, ld_rep_id, ls_user_rep_number, 1, li_flag_external, li_debug, ll_spid, ls_cover_name_list)
	
	//ll_rowcount = lds_result.rowcount( )		//$$HEX22$$2104470438044204300435043c0420004704380441043b043e0420004104420440043e043a04200032042000$$ENDHEX$$DS, lds_result.Retrieve $$HEX11$$32043e04370432044004300449043004350442042000$$ENDHEX$$-1
	// $$HEX7$$1f043e04470438043d0438043b04$$ENDHEX$$, $$HEX38$$320420003f0440043e04460435043404430440043504200031044b043b04300420003d0435043a0440043804420438044704350441043a0430044f0420003e044804380431043a0430042000$$ENDHEX$$- $$HEX39$$43043a043004370430043d0420003d043504410443044904350441044204320443044e04490438043904200038043d04340435043a04410420003a0420004204300431043b043804460435042000$$ENDHEX$$ais_commissions idx_com_id - $$HEX15$$370430043c0435043d0438043b042000350433043e0420003d0430042000$$ENDHEX$$PK_ais_commission.
	//ll_rowcount - $$HEX30$$4104420430043b04300420003f043e043b0443044704300442044c0420004704380441043b043e04200020004104420440043e043a04200032042000$$ENDHEX$$lds_result
	//execute dbo.usp_generate_report_2013
	//@our_subj_id, 			numeric(10, 0)				ld_company_id				-- ID $$HEX21$$3a043e043c043f0430043d043804380420003f043e04200043043c043e043b04470430043d0438044e04$$ENDHEX$$
	//@grouping, 				int = 0,                     	ll_group						-- $$HEX15$$220438043f0420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$:
	//@rep_id, 					numeric(10, 0) = NULL	ld_rep_id						-- ID  $$HEX20$$410443044904350441044204320443044e044904350433043e0420003e0442044704350442043004$$ENDHEX$$, $$HEX30$$320420003a043e0442043e0440044b043904200031044304340443044204200034043e043104300432043b0435043d044b0420001a04120420002000$$ENDHEX$$($$HEX12$$42043e043b044c043a043e04200034043b044f0420002000$$ENDHEX$$@grouping = 0)
	//@user_rep_number		varchar(32) = NULL		ls_user_rep_number		-- $$HEX12$$1d043e043c043504400420003e0442044704350442043004$$ENDHEX$$, $$HEX23$$37043004340430043d043d044b04390420003f043e043b044c0437043e0432043004420435043b0435043c042000$$ENDHEX$$($$HEX12$$42043e043b044c043a043e04200034043b044f0420002000$$ENDHEX$$@grouping = 3)
	//@include_storno			int = 1						1                 				-- $$HEX43$$3f044004380437043d0430043a042000200032043a043b044e04470435043d0438044f0420003204200030043a0442044b042000410442043e0440043d04380440043e04320430043d043d044b04450420001a041204$$ENDHEX$$
	//@flag_external			int = 0                   		li_flag_external				-- $$HEX37$$3f044004380437043d0430043a042000370430043f043e043b043d0435043d0438044f0420003d043e043c043504400430042000380420003404300442044b04200030043a0442043004$$ENDHEX$$. SYBASE-7122 2020-09-29 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 
	//@debug 					int = NULL                     0								-- $$HEX5$$20043504360438043c04$$ENDHEX$$: $$HEX8$$3e0442043b04300434043a0438042000$$ENDHEX$$@debug = 1; NULL $$HEX4$$38043b0438042000$$ENDHEX$$0 - $$HEX13$$4004300431043e04470438043904200040043504360438043c04$$ENDHEX$$; 55 - $$HEX32$$3004320442043e043c043004420438044704350441043a0430044f042000330435043d04350440043004460438044f0420003e0442044704510442043e043204$$ENDHEX$$.
	//@spid 						int = NULL                     Null							-- $$HEX25$$22043e043b044c043a043e04200034043b044f04200040043504360438043c04300420003e0442043b04300434043a043804$$ENDHEX$$, $$HEX9$$37043d043004470435043d04380435042000$$ENDHEX$$@spid $$HEX37$$3c043e0436043d043e0420003f043504400435043404300442044c042000470435044004350437042000320445043e0434043d043e04390420003f043004400430043c04350442044004$$ENDHEX$$, $$HEX12$$38043d04300447043504200031043504400451043c042000$$ENDHEX$$@@SPID
	
	// -- $$HEX15$$220438043f0420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$:
	// --      0  - $$HEX11$$3e044204410443044204410442043204430435044204$$ENDHEX$$, $$HEX30$$32043a043b044e04470435043d0438043504200032042000410443044904350441044204320443044e0449043804390420003e044204470435044204$$ENDHEX$$
	// $$HEX14$$21044204300440044b0439042000320430044004380430043d044204$$ENDHEX$$.
	// --      1  - $$HEX23$$3304400443043f043f04380440043e0432043a04300420003f043e0420003a043e043c043f0430043d0438043804$$ENDHEX$$, $$HEX10$$3f043e0441044004350434043d0438043a044304$$ENDHEX$$, $$HEX7$$410438044104420435043c043504$$ENDHEX$$, $$HEX16$$32043804340443042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$, $$HEX6$$320430043b044e0442043504$$ENDHEX$$, $$HEX7$$420438043f04430420001a041204$$ENDHEX$$, $$HEX2$$30043304$$ENDHEX$$.$$HEX8$$34043e0433043e0432043e0440044304$$ENDHEX$$
	// --      2  - $$HEX23$$3304400443043f043f04380440043e0432043a04300420003f043e0420003a043e043c043f0430043d0438043804$$ENDHEX$$, $$HEX10$$3f043e0441044004350434043d0438043a044304$$ENDHEX$$, $$HEX6$$320430043b044e0442043504$$ENDHEX$$, $$HEX7$$420438043f04430420001a041204$$ENDHEX$$
	// --      3  - $$HEX23$$3304400443043f043f04380440043e0432043a04300420003f043e0420003a043e043c043f0430043d0438043804$$ENDHEX$$, $$HEX6$$320430043b044e0442043504$$ENDHEX$$, $$HEX7$$420438043f04430420001a041204$$ENDHEX$$
	//
	// $$HEX13$$1d043e0432044b0439042000320430044004380430043d044204$$ENDHEX$$.
	//1		$$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$, $$HEX8$$410438044104420435043c0430043c04$$ENDHEX$$, $$HEX29$$34043e0433043e0432043e04400430043c0420003804200032043804340430043c042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$
	//2		$$HEX26$$3f043e0420003f043e0441044004350434043d0438043a0430043c0420003804200034043e0433043e0432043e04400430043c04$$ENDHEX$$
	//3		$$HEX15$$31043504370420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$
	//4		$$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$, $$HEX8$$410438044104420435043c0430043c04$$ENDHEX$$, $$HEX9$$34043e0433043e0432043e04400430043c04$$ENDHEX$$, $$HEX34$$32043804340430043c042000410442044004300445043e04320430043d0438044f042000380420003a0430043d0430043b0430043c0420003f0440043e04340430043604$$ENDHEX$$
	//5		$$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$, $$HEX20$$410438044104420435043c0430043c0420003804200034043e0433043e0432043e04400430043c04$$ENDHEX$$
	//
	//$$HEX35$$220435043f04350440044c0420004d0442043e04200041043e043e0442043204350442044104420432044304420420003f043004400430043c0435044204400430043c042000$$ENDHEX$$DW - $$HEX16$$3c043e0436043d043e0420003a043e0434042000430431044004300442044c04$$ENDHEX$$!
	//this.SetValue("rep_group", 1, "$$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$, $$HEX8$$410438044104420435043c0430043c04$$ENDHEX$$, $$HEX9$$34043e0433043e0432043e04400430043c04$$ENDHEX$$, $$HEX34$$32043804340430043c042000410442044004300445043e04320430043d0438044f042000380420003a0430043d0430043b0430043c0420003f0440043e04340430043604$$ENDHEX$$~t4")
	//this.SetValue("rep_group", 2, "$$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$, $$HEX8$$410438044104420435043c0430043c04$$ENDHEX$$, $$HEX29$$34043e0433043e0432043e04400430043c0420003804200032043804340430043c042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$~t1")
	//this.SetValue("rep_group", 3, "$$HEX26$$3f043e0420003f043e0441044004350434043d0438043a0430043c0420003804200034043e0433043e0432043e04400430043c04$$ENDHEX$$~t2")
	//this.SetValue("rep_group", 4, "$$HEX15$$31043504370420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$~t3") 	// SYBASE-2796 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 20.04.2015 
	//this.SetValue("rep_group", 5, "$$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$, $$HEX20$$410438044104420435043c0430043c0420003804200034043e0433043e0432043e04400430043c04$$ENDHEX$$~t5")
	
	//@include_storno int = 1                 -- $$HEX43$$3f044004380437043d0430043a042000200032043a043b044e04470435043d0438044f0420003204200030043a0442044b042000410442043e0440043d04380440043e04320430043d043d044b04450420001a041204$$ENDHEX$$
	is_MicroHelp = "$$HEX15$$130435043d04350440043004460438044f04200030043a0442043e043204$$ENDHEX$$-$$HEX17$$3e0442044704350442043e043204200037043004320435044004480435043d043004$$ENDHEX$$."
	w_frame_ag.SetMicroHelp(is_MicroHelp)
	//    ,system	varchar(3)
	//    ,recep_name	varchar(32)
	//    ,insure_kind	varchar(5)
	//    ,com_currency	varchar(3)
	//    ,com_type	char(1)
	
	//ldt_report_start_dt = datetime (today (), now ())
	select GetDate() INTO :ldt_report_start_dt from (select 'One' as 'X') T using sqlca;
	ls_generation_step = "$$HEX15$$130435043d04350440043004460438044f04200030043a0442043e043204$$ENDHEX$$-$$HEX17$$3e0442044704350442043e043204200037043004320435044004480435043d043004$$ENDHEX$$. "
	select GetDate() INTO :ldt_report_ready_dt from (select 'One' as 'X') T using sqlca;
	insert dbo.ais_report_generate_log 
	(id_group, grouping, our_subj_id, entity_id, system, recep_name, insure_kind, com_currency
		  , com_type, ag_id, flag_official, com_sum, rep_id, rep_sum, com_count, storno_sum
		  , info
		  , rep_number, sign_elec, id_dover, generation_auto
		  , report_ready_dt, rep_sum_new, storno_sum_new, spid, report_start_dt, register_operator, generation_start
		  , Report_time)
	values (NULL, :ll_group, -1, -1, '%', NULL, NULL, NULL
		  , '%', NULL, NULL, NULL, NULL, NULL, :ll_rowcount, NULL
		  , " <$$HEX1$$2004$$ENDHEX$$:" + case 0 when 1 then "$$HEX9$$22043504410442043e0432044b0439042000$$ENDHEX$$" else Null end + case 0 when 0 then "$$HEX6$$2004430447043d043e043904$$ENDHEX$$" when 1 then "$$HEX7$$1004320442043e043c0430044204$$ENDHEX$$" end 
				+ "; $$HEX1$$1f04$$ENDHEX$$:" + "golden" + "; $$HEX1$$2104$$ENDHEX$$:" + "DB" + "; H:" + :ls_host_name + "; SP:" + :ls_generation_step + :ls_error + ">"
		  , NULL, -1, NULL, 0
		  , :ldt_report_ready_dt, NULL, NULL, :ll_spid_db, :ldt_report_start_dt, :ls_user_name, :ldt_generation_start
		  , convert(datetime, cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60/24)*24 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60)*60 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60)*60 as varchar(2))
						+ "." + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt) - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000)*1000 as varchar(3)), 20)
	)
	using sqlca; 
	
	IF sqlca.sqlcode <> 0 THEN
		ls_error =  "$$HEX49$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e0432042000$$ENDHEX$$" + ls_generation_step + "~r" + sqlca.sqlerrtext
		//sqlca.of_rollback()
		//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
		GOTO ERROR_EXIT
	END IF
	sqlca.of_commit()
	
	//$$HEX25$$1f043e04470435043c04430420004d0442043e042000340435043b0430043504420441044f04200037043404350441044c04$$ENDHEX$$, $$HEX25$$300420003d0435042000320420004504400430043d0438043c043e04390420003f0440043e04460435043404430440043504$$ENDHEX$$?
	//$$HEX27$$1f0440043e044104420430043204380442044c04200037043d043004470435043d0438044f042000320420003f043e043b044f042000$$ENDHEX$$external_number	= rep_number, external_date = CONVERT(date, create_date) $$HEX8$$4204300431043b04380446044b042000$$ENDHEX$$ais_report
	//$$HEX21$$350441043b04380420003204370432043504340435043d04300420003f044204380447043a0430042000$$ENDHEX$$"$$HEX27$$170430043f043e043b043d04380442044c0420003d043e043c04350440042000380420003404300442044304200030043a0442043004$$ENDHEX$$" $$HEX36$$320420003e043a043d043504200032044b0431043e044004300420003304400443043f043f04380440043e0432043a043804200034043b044f0420003e0442044704350442043004$$ENDHEX$$.
	//SYBASE-7122 2020-09-29 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX51$$240443043d043a04460438043e043d0430043b0420003f043504400435043d043504410451043d042000320420003f0440043e044604350434044304400443042000330435043d0435044004300446043804380420003e0442044704510442043e0432042000$$ENDHEX$$(usp_generate_report_2013)
	//int i
	//if li_flag_external>0 then
	//	for i=1 to ll_rowcount
	//		ld_rep_id=lds_result.GetItemNumber(i,'rep_id')
	//		UPDATE ais_report
	//		SET external_number	= rep_number, external_date = CONVERT(date, create_date)
	//		WHERE rep_id	=	:ld_rep_id and 
	//					external_number IS NULL AND 
	//					external_date IS NULL
	//		using sqlca;
	//		IF sqlca.sqlcode <> 0 THEN
	//			ls_error =  "$$HEX24$$1e044804380431043a04300420003e0431043d043e0432043b0435043d0438044f0420003f043e043b04350439042000$$ENDHEX$$external_number $$HEX2$$38042000$$ENDHEX$$external_date $$HEX11$$34043b044f0420003e04420447043504420430042000$$ENDHEX$$ID = " + string(ld_rep_id) + "~r~n" + sqlca.sqlerrtext
	//			GOTO ERROR_EXIT
	//		END IF
	//	next
	//end if
	
	//----------------------------------------------------------------------------------------------------------------------------
	//  $$HEX25$$130435043d04350440043004460438044f04200030043a0442043e043204200037043004320435044004480435043d043004$$ENDHEX$$
	//----------------------------------------------------------------------------------------------------------------------------
	
	// $$HEX39$$2304340430043b044f0435043c0420003204410435042000340430043d043d044b04350420003804370420003204400435043c0435043d043d043e04390420004204300431043b04380446044b04$$ENDHEX$$
	ls_generation_step = "$$HEX30$$2304340430043b044f0435043c042000340430043d043d044b04350420003f043e0441043b0435042000330435043d04350440043004460438043804$$ENDHEX$$."
	//DELETE FROM user_commission_for_report WHERE spid = @@SPID using sqlca;
	DELETE FROM user_commission_for_report WHERE spid = :ll_spid_db using sqlca;
	IF sqlca.sqlcode <> 0 THEN
		ls_error =  "$$HEX48$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$. " + ls_generation_step + "~r" + sqlca.sqlerrtext
		//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
		GOTO ERROR_EXIT
	END IF
	sqlca.of_commit()
	
	//----------------------------------------------------------------------------------------------------------------------------
	// $$HEX23$$1e0442043e04310440043004360435043d0438043504200040043504370443043b044c044204300442043e043204$$ENDHEX$$
	is_MicroHelp = "$$HEX23$$1e0442043e04310440043004360435043d0438043504200040043504370443043b044c044204300442043e043204$$ENDHEX$$."
	w_frame_ag.SetMicroHelp(is_MicroHelp)
	
	//ldt_report_start_dt = datetime (today (), now ())
	select GetDate() INTO :ldt_report_start_dt from (select 'One' as 'X') T using sqlca;
	ls_generation_step = "$$HEX23$$1e0442043e04310440043004360435043d0438043504200040043504370443043b044c044204300442043e043204$$ENDHEX$$. "
	select GetDate() INTO :ldt_report_ready_dt from (select 'One' as 'X') T using sqlca;
	insert dbo.ais_report_generate_log 
	(id_group, grouping, our_subj_id, entity_id, system, recep_name, insure_kind, com_currency
		  , com_type, ag_id, flag_official, com_sum, rep_id, rep_sum, com_count, storno_sum
		  , info
		  , rep_number, sign_elec, id_dover, generation_auto
		  , report_ready_dt, rep_sum_new, storno_sum_new, spid, report_start_dt, register_operator, generation_start
		  , Report_time)
	values (NULL, :ll_group, -1, -1, '%', NULL, NULL, NULL
		  , '%', NULL, NULL, NULL, NULL, NULL, :ll_rowcount, NULL
		  , " <$$HEX1$$2004$$ENDHEX$$:" + case 0 when 1 then "$$HEX9$$22043504410442043e0432044b0439042000$$ENDHEX$$" else Null end + case 0 when 0 then "$$HEX6$$2004430447043d043e043904$$ENDHEX$$" when 1 then "$$HEX7$$1004320442043e043c0430044204$$ENDHEX$$" end 
				+ "; $$HEX1$$1f04$$ENDHEX$$:" + "golden" + "; $$HEX1$$2104$$ENDHEX$$:" + "DB" + "; H:" + :ls_host_name + "; SP:" + :ls_generation_step + :ls_error + ">"
		  , NULL, -1, NULL, 0
		  , :ldt_report_ready_dt, NULL, NULL, :ll_spid_db, :ldt_report_start_dt, :ls_user_name, :ldt_generation_start
		  , convert(datetime, cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60/24)*24 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60)*60 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60)*60 as varchar(2))
						+ "." + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt) - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000)*1000 as varchar(3)), 20)
	)
	//from (select 'One' as 'X') T 
	using sqlca; 
	IF sqlca.sqlcode <> 0 THEN
		ls_error =  "$$HEX48$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$. " + ls_generation_step + "~r" + sqlca.sqlerrtext
		//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
		GOTO ERROR_EXIT
	END IF
	sqlca.of_commit()
	
	//$$HEX37$$1f0440043e0441043c043e0442044004200040043504370443043b044c044204300442043e0432042000330435043d0435044004300446043804380420003e0442044704510442043004$$ENDHEX$$.
	//$$HEX22$$1f043e043a04300420004d0442043e0420003e04410442043004320438043c04200037043404350441044c04$$ENDHEX$$, $$HEX23$$470442043e0431044b04200040043e0431043e04420420003d043504200041043b043e043c0430043b0441044f04$$ENDHEX$$. $$HEX22$$1f043e0442043e043c0420003f043504400435043d043504410435043c0420003f043e0441043b0435042000$$ENDHEX$$MessageBox
	OpenWithParm ( lwnd_result, lds_result, "w_generate_report_result" )
	// Retrieve $$HEX68$$41043f04380441043a04300420001a041204200032044b043f043e043b043d044f043504420441044f04200042043e043b044c043a043e04200034043b044f04200041043b044304470430044f04200041043e043704340430043d0438044f04200045043e0442044f04200031044b0420003e0434043d043e0433043e04200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$
	if ll_rowcount > 0 then 
		//IF lds_result.Find("NOT IsNull(rep_id) ", 1, ll_rowcount) > 0 THEN	cb_filter.post event clicked()
		//$$HEX18$$1f043e043a043004360435043c04200032044104350420004104420440043e043a043804$$ENDHEX$$.
		if ll_group = 6 then
			//$$HEX16$$14043b044f0420003304400443043f043f04380440043e0432043a0438042000$$ENDHEX$$6 $$HEX42$$41043f04380441043e043a0420003a043e043c043804410441043804390420003d04350420003e0431043d043e0432043b044f0435043c0420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$.
		else
			IF ll_rowcount > 0 THEN	cb_filter.post event clicked()
		end if
	end if
	//----------------------------------------------------------------------------------------------------------------------------
	ERROR_EXIT:
	// $$HEX16$$150441043b04380420003e044804380431043a043004200031044b043b043004$$ENDHEX$$, $$HEX3$$42043e042000$$ENDHEX$$ls_error $$HEX8$$3d0435043f044304410442043e043504$$ENDHEX$$, $$HEX25$$32044b0432043e04340438043c04200041043e043e043104490435043d043804350420003e04310420004d0442043e043c04$$ENDHEX$$.
	if ls_error <> "" then 
		MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$",  "608!~r" + ls_error)
	else
		
		if ll_count_original > 0 then
			ls_error = "$$HEX17$$12044b043104400430043d043d044b0435042000370430043f043804410438042000$$ENDHEX$$($$HEX5$$32044104350433043e04$$ENDHEX$$: " + string(ll_rowcount_selected) + ") $$HEX28$$41043e04340435044004360430043b04380420001a041204200031043504370420003e0440043804330438043d0430043b043e0432042000$$ENDHEX$$(" + string(ll_count_original) + ")."
		else
			ls_error = "$$HEX17$$12044b043104400430043d043d044b0435042000370430043f043804410438042000$$ENDHEX$$($$HEX5$$32044104350433043e04$$ENDHEX$$: " + string(ll_rowcount_selected) + ") $$HEX30$$3d043504200041043e04340435044004360430043b04380420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$."
		end if
		//$$HEX13$$150441043b0438042000330430043b043e0447043a0430042000$$ENDHEX$$"$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$" $$HEX7$$30043a044204380432043d043004$$ENDHEX$$, $$HEX25$$42043e04200037043d043004470435043d043804350420003f043e043b044f0420001e0440043804330438043d0430043b04$$ENDHEX$$=$$HEX63$$1d04350420004104340430043d042000380433043d043e0440043804400443043504420441044f04200038042000320441043504200032044b043104400430043d043d044b04350420001a041204200034043e043b0436043d044b0420003f043e043f043004410442044c042000320420003e0442044704350442044b04$$ENDHEX$$.
		if cbx_ignore_original.checked and ll_count_original > 0 then 
			ls_error = ls_error + "~r~n$$HEX8$$130430043b043e0447043a0430042000$$ENDHEX$$'$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$' $$HEX12$$31044b043b043004200010041a042204180412041d041004$$ENDHEX$$.~r~n$$HEX35$$1a041204200031043504370420003e0440043804330438043d0430043b043e043204200032043a043b044e04470435043d044b042000320420003e0442044704510442044b04$$ENDHEX$$." 
		end if
		if not cbx_ignore_original.checked and ll_count_original > 0 then 
			ls_error = ls_error + "~r~n$$HEX8$$130430043b043e0447043a0430042000$$ENDHEX$$'$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$' $$HEX14$$31044b043b04300420001d04150410041a042204180412041d041004$$ENDHEX$$.~r~n$$HEX38$$1a041204200031043504370420003e0440043804330438043d0430043b043e0432042000320420003e0442044704510442044b0420001d041504200012041a041b042e04270415041d042b04$$ENDHEX$$." 
		end if
		
		MessageBox("$$HEX27$$130435043d04350440043004460438044f0420003e0442044704350442043e043204200037043004320435044004480435043d043004$$ENDHEX$$.",  ls_error, Information!)
	end if
	////$$HEX37$$1f0440043e0441043c043e0442044004200040043504370443043b044c044204300442043e0432042000330435043d0435044004300446043804380420003e0442044704510442043004$$ENDHEX$$.
	////$$HEX22$$1f043e043a04300420004d0442043e04200037043404350441044c042000370430043a0440043e0435043c04$$ENDHEX$$, $$HEX23$$470442043e0431044b04200040043e0431043e04420420003d043504200041043b043e043c0430043b0441044f04$$ENDHEX$$.
	//OpenWithParm ( lwnd_result, lds_result, "w_generate_report_result" )
	//// Retrieve $$HEX68$$41043f04380441043a04300420001a041204200032044b043f043e043b043d044f043504420441044f04200042043e043b044c043a043e04200034043b044f04200041043b044304470430044f04200041043e043704340430043d0438044f04200045043e0442044f04200031044b0420003e0434043d043e0433043e04200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$
	//if ll_rowcount > 0 then 
	//	//IF lds_result.Find("NOT IsNull(rep_id) ", 1, ll_rowcount) > 0 THEN	cb_filter.post event clicked()
	//	//$$HEX18$$1f043e043a043004360435043c04200032044104350420004104420440043e043a043804$$ENDHEX$$.
	//	if ll_group = 6 then
	//		//$$HEX16$$14043b044f0420003304400443043f043f04380440043e0432043a0438042000$$ENDHEX$$6 $$HEX42$$41043f04380441043e043a0420003a043e043c043804410441043804390420003d04350420003e0431043d043e0432043b044f0435043c0420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$.
	//	else
	//		IF ll_rowcount > 0 THEN	cb_filter.post event clicked()
	//	end if
	//end if
	//
	//$$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
	sqlca.AutoCommit = lb_autocommit
	//sqlca.usp_get_trancount( ld_trancount)
	
	if IsValid(lds_com) then destroy lds_com
	if IsValid(lds_result) then destroy lds_result
	return 0												
end function

public function integer uf_report_generate (long ll_group, long ll_spid, string ls_host_name, string ls_user_name, datetime ldt_generation_start, long ld_rep_id, long ll_count_original, long ll_rowcount_selected, boolean lb_autocommit, integer li_flag_external, string ls_cover_name_list, long ld_company_id, long ll_rowcount, long ll_selected, string ls_user_rep_number, n_ds ds_dataobr);Any la_value
// SYBASE-3330
Boolean lb_check_work_date
//SYBASE-17256
Boolean lb_BrokerList = False

//SYBASE-7595
Date ld_today
// SYBASE-3330
DateTime ld_paym_date
//SYBASE-7595
DateTime ldt_report_ready_dt, ldt_report_start_dt

DataStore lds_com, lds_result

Decimal ld_entity_id_prev, ld_entity_id 
// SYBASE-3330
Decimal ld_com_sum, ld_com_id, ld_prior_rep_id, ld_bill_id
//SYBASE-7595
Decimal ldc_all_filials

Integer li_res 
// SYBASE-3330
Integer li_ignore_closed_period, li_debug, ll_spid_db
//SYBASE-7595
Integer li_check_group_6_sum, li_check_group_6

Long ll_r 
// SYBASE-3330
Long ll_closed_count
//SYBASE-7595
Long ll_Current_row,  ll_row
// SYBASE-17256
Long ll_RowDataObr=0

String ls_error 
// SYBASE-3330
String ls_closed_period_info, ls_num_agreement
//SYBASE-7595
String ls_cover_name_list_by_entity, is_MicroHelp, ls_generation_step, ls_update_foundation
// SYBASE-17256
String ls_Find

Window lwnd_result

	If IsValid(ds_DataObr) then lb_BrokerList = ds_DataObr.rowcount() > 0
	//----------------------------------------------------------------------------------------------------------------------------
	//		$$HEX29$$1804210425041e0414041d042b0415042000140410041d041d042b041504200014041b042f042000130415041d04150420041004260418041804$$ENDHEX$$
	//----------------------------------------------------------------------------------------------------------------------------
	// $$HEX8$$21043e0437043404300435043c042000$$ENDHEX$$datastore $$HEX29$$34043b044f042000370430043f0438044104380420003e0442043e043104400430043d043d044b04450420001a04120420003204200011041404$$ENDHEX$$
	lds_com = create datastore
	lds_com.DataObject =  'd_ds_user_commission_for_report'
	lds_com.SetTransObject(sqlca)
													
	SetPointer(HourGlass!)
	
	// SYBASE-3330 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$.19.04.2016 $$HEX10$$40043004370440043504480435043d0438043504$$ENDHEX$$
	IF gnv_app.ib_admin_role THEN
		li_ignore_closed_period = 0
	ELSE
		li_ignore_closed_period = -1
	END IF
	ls_closed_period_info = ''  
	ll_closed_count = 0
	lb_check_work_date =  false
	ll_Current_row = 0
	 
	// $$HEX29$$1a043e043f0438044004430435043c0420003e0442043e043104400430043d043d044b0435042000370430043f04380441043804200032042000$$ENDHEX$$datastore
	//$$HEX66$$2104200041043504400432043504400430042000110414042000470438044204300435043c042000420435043a044304490443044e04200034043004420443042000380420003204400435043c044f04200034043b044f0420003b043e04330430042000330435043d0435044004300446043804380420003e0442044704510442043004$$ENDHEX$$.
	//ldt_report_start_dt = datetime (today (), now ())
	select GetDate() INTO :ldt_report_start_dt from (select 'One' as 'X') T using sqlca;
	
	ld_today = Date(ldt_report_start_dt)
	ld_entity_id_prev = 0
	li_check_group_6_sum = 0
	SetNull(ls_cover_name_list_by_entity)
	// SYBASE-17256 $$HEX5$$27043004330430042000$$ENDHEX$$17.06.2025.  $$HEX39$$1f0440043804200032044b0431043e0440043504200041043f043e0441043e043104300420003304400443043f043f04380440043e0432043a04380420003e0442044704350442043e0432042000$$ENDHEX$$"$$HEX22$$1f043e04200041043f044004300432043e0447043d0438043a0443042000310440043e043a04350440043004$$ENDHEX$$" $$HEX46$$3e043104400430043104300442044b043204300435043c0430044f0420004104420440043e043a04300420003104350440043504420441044f0420003804370420003f0435044004350447043d044f0420004104420440043e043a04$$ENDHEX$$, $$HEX13$$3e0442043e043104400430043d043d044b044504200032042000$$ENDHEX$$DS.
	// $$HEX17$$2d0442043e042000410432044f04370430043d043e04200041042000420435043c04$$ENDHEX$$, $$HEX28$$34043e043b0436043d044b04200031044b0442044c0420003e0442043e043104400430043d044b042000310440043e043a04350440044b04$$ENDHEX$$, $$HEX58$$3e0442044704350442044b0420003f043e0420003a043e0442043e0440044b043c0420003c0433043e04330443044204200031044b0442044c0420004104330435043d0435044004380440043e04320430043d044b04200032042000420435043a0443044904380439042000340435043d044c04$$ENDHEX$$, $$HEX36$$43043a043004370430043d043d044b043c04200041043f043e0441043e0431043e043c042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$.
	if lb_BrokerList then
		ll_RowDataObr++
		if ll_rowcount_selected > ds_dataobr.rowcount() then ll_rowcount_selected = ds_dataobr.rowcount()
		ld_com_id = ds_dataobr.object.com_id[ ll_RowDataObr ] 
		ls_Find = 'com_id=' + string(ld_com_id)
		ll_row = dw_list.find( ls_Find, 1, dw_list.rowcount( ) )
		if ll_row < 1 then
				return uf_report_error(  '$$HEX16$$1e044804380431043a04300420003e0431044004300431043e0442043a043804$$ENDHEX$$. $$HEX23$$1d04350420003e0431043d04300440044304360435043d04300420004104420440043e043a043004200041042000$$ENDHEX$$' + ls_Find, lb_autocommit )
		End if
	Else
		//$$HEX36$$11043504400451043c0420003d043e043c043504400420003f043504400432043e043904200032044b04340435043b0435043d043d043e0439042000370430043f04380441043804$$ENDHEX$$, $$HEX47$$350441043b043804200031044b043b04200032044b043104400430043d04200041043f043e0441043e04310420003304400443043f043f04380440043e0432043a04380420003e0442044704350442043e04320420001d04150420002000$$ENDHEX$$"$$HEX22$$1f043e04200041043f044004300432043e0447043d0438043a0443042000310440043e043a04350440043004$$ENDHEX$$" 
		ll_row = dw_list.GetSelectedRow(0)
	End if
	
	DO WHILE (ll_row > 0)
		ll_Current_row = ll_Current_row + 1
		is_MicroHelp = "$$HEX29$$1a043e043f0438044004430435043c0420003e0442043e043104400430043d043d044b0435042000370430043f04380441043804200032042000$$ENDHEX$$datastore: " + ". $$HEX21$$1e043104400430043104300442044b04320430044e0420004104420440043e043a044304200016212000$$ENDHEX$$" + string(ll_row) + " (" + string(ll_Current_row) + " $$HEX3$$380437042000$$ENDHEX$$" + string(ll_Selected) + ")"
		w_frame_ag.SetMicroHelp(is_MicroHelp)
		
		//SYBASE-14599 $$HEX63$$1e043304400430043d043804470435043d043804350420003d043004200044043e0440043c04380440043e04320430043d043804350420003e0442044704350442043e0432042000410420003304400443043f043f04380440043e0432043a043e04390420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$. 2024-07-23 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.
		//$$HEX54$$400430043704400435044804380442044c04200044043e0440043c04380440043e04320430043d043804350420003e0442044704350442043e043204200042043e043b044c043a043e04200034043b044f0420003f043e0441044004350434043d0438043a043e0432042000$$ENDHEX$$
		//$$HEX3$$10041e042000$$ENDHEX$$"$$HEX16$$1004120422041e042000240418041d0410041d0421042000110410041d041a04$$ENDHEX$$" (CB_id 2448119)  entity_id = 58173
		//$$HEX21$$10043a04460438043e043d04350440043d043e04350420003e043104490435044104420432043e042000$$ENDHEX$$"$$HEX5$$20041e041b042c042404$$ENDHEX$$" (CB_id 135335567)	entity_id = 6284
		if ll_group = 6 then
			ld_entity_id =  dw_list.object.entity_id[ll_row]
			
			  if ld_entity_id <> ld_entity_id_prev then 
				li_check_group_6 = 0
			//$$HEX16$$34043b044f0420003304400443043f043f04420440043e0432043a0438042000$$ENDHEX$$6 ($$HEX12$$3f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$) $$HEX39$$3f0440043e043204350440044f0435043c0420003d0430043b04380447043804350420003f043e0441044004350434043d0438043a0430042000320420004204300431043b043804460435042000$$ENDHEX$$ais_cover_type_subj_id
			//select count(1) INTO :li_check_group_6 from dbo.ais_cover_type_subj_id T where T.entity_id = :ld_entity_id using sqlca;
			
			//$$HEX5$$150441043b0438042000$$ENDHEX$$entity_name = '$$HEX3$$120441043504$$ENDHEX$$', $$HEX13$$42043e0420003c043e0436043d043e0420003204410435043c04$$ENDHEX$$, $$HEX17$$38043d04300447043504200042043e043b044c043a043e042000420435043c042000$$ENDHEX$$entity_id, $$HEX17$$3a0442043e0420003504410442044c0420003204200041043f04380441043a043504$$ENDHEX$$.
			//$$HEX11$$2104350439044704300441042000420430043c042000$$ENDHEX$$"$$HEX13$$22043e043b044c043a043e04200041043f04380441043e043a04$$ENDHEX$$;$$HEX3$$120441043504$$ENDHEX$$"
			//$$HEX18$$23043104400430043b042000120441043504200014043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 20.08.2024 SYBASE-14769
			//select count(1) INTO :li_check_group_6 from dbo.ais_cover_type_subj_id T where T.entity_id = :ld_entity_id or T.entity_id = -1 and T.entity_name = '$$HEX3$$120441043504$$ENDHEX$$' using sqlca;
			//$$HEX23$$150441043b04380420003f043e0441044004350434043d0438043a0430042000420430043c0420003d0435044204$$ENDHEX$$, $$HEX20$$3a043e043c0438044104410438044e0420003d043504200032043a043b044e044704300435043c04$$ENDHEX$$.
				select cover_name INTO :ls_cover_name_list_by_entity from dbo.ais_cover_type_subj_id T 
				where entity_id = :ld_entity_id and date_from <= :ld_today and date_to >= :ld_today 
				using sqlca;
	
					if sqlca.SQLCode = 100 then 
					SetNull(ls_cover_name_list_by_entity)		// $$HEX24$$3d0435044204200030043a044204430430043b044c043d043e0433043e0420003f043e043a0440044b04420438044f04$$ENDHEX$$
						
					select 1 INTO :li_check_group_6 from dbo.ais_cover_type_subj_id T where T.entity_id = :ld_entity_id using sqlca;
						if sqlca.SQLCode = 100 then &
						 li_check_group_6 = 0
				else
					li_check_group_6 = 1
				end if
				
				li_check_group_6_sum = li_check_group_6_sum + nvl(li_check_group_6,0)	// $$HEX43$$34043b044f04200044043e0440043c043804400432043e0430043d0438044f04200034043804300433043d043e044104420438044704350441043a043e0433043e04200041043e043e043104490435043d0438044f04$$ENDHEX$$
				ld_entity_id_prev = ld_entity_id
			 end if // if ld_entity_id <> ld_entity_id_prev
	
			if li_check_group_6 = 0 then
				//$$HEX65$$14043e0431043004320438043c0420003a043e043c043c0435043d044204300440043804390420003e0420003d04350432043e0437043c043e0436043d043e04410442043804200041043e043704340430043d0438044f0420003e0442044704510442043e04320420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$
				dw_list.SetItem (ll_row, "comment", '$$HEX19$$120420003e04420447045104420420003d043504200032043a043b044e044704300435043c04$$ENDHEX$$. $$HEX29$$1f043e0441044004350434043d0438043a04300420003d043504420420003204200041043f044004300432043e0447043d0438043a0435042000$$ENDHEX$$"$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$"!')
				GOTO NEXT_ROW
				
			elseif IsNull(ls_cover_name_list_by_entity) then
				dw_list.SetItem (ll_row, "comment", '$$HEX19$$120420003e04420447045104420420003d043504200032043a043b044e044704300435043c04$$ENDHEX$$. $$HEX29$$1f043e0441044004350434043d0438043a0420003504410442044c0420003204200041043f044004300432043e0447043d0438043a0435042000$$ENDHEX$$"$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$", $$HEX50$$3d043e0420003d0435044204200034043504390441044204320443044e044904380445042000430441043b043e0432043804390420003d04300420003404300442044304200041043e043704340430043d0438044f0420003e0442044704350442043004$$ENDHEX$$!')
				GOTO NEXT_ROW
			else 
				dw_list.SetItem (ll_row, "comment", '$$HEX29$$12043a043b044e044704300435043c042000320420003e04420447045104420420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$. $$HEX29$$1f043e0441044004350434043d0438043a0420003504410442044c0420003204200041043f044004300432043e0447043d0438043a0435042000$$ENDHEX$$"$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$".')
			end if
		end if
		
		/*
		// SYBASE-11823 $$HEX57$$12043e0437043d0430043304400430043604340435043d043804350420003f043e0441044004350434043d0438043a043e04320420003f043e04370438044604380438042000210422041e0420041d041e04200034043b044f0420001a0412042000310440043e043a04350440043e043204$$ENDHEX$$.
		// $$HEX12$$11043e04330430043a043e04320441043a04380439042000$$ENDHEX$$11.03.2024 $$HEX5$$350441043b0438042000$$ENDHEX$$state_reversat = 2 - $$HEX21$$370430043f0438044104300442044c0420003a043e043c043c0435043d04420430044004380439042000$$ENDHEX$$"$$HEX23$$1a04120420003204200016041804200041044204300442044304410420001e0442043b043e04360435043d043e04$$ENDHEX$$".
		if NVL(dw_list.object.state_reversat[ll_row], 0) = 2 then
			
			ll_com_id = dw_list.object.com_id[ll_row]
	
			update dbo.correct_data set
				purpose = '$$HEX15$$1a0412042000320420001604180420004104420430044204430441042000$$ENDHEX$$"$$HEX8$$1e0442043b043e04360435043d043e04$$ENDHEX$$"'
			where com_id in (:ll_com_id /*, :ll_correct_com_id*/)
			using sqlca;	
	
		end if
		*/
		li_res = NVL(dw_list.object.state_reversat[ll_row], 0)
		// $$HEX35$$1e044204310438044004300435043c04200042043e043b044c043a043e042000430442043204350440043604340435043d043d044b0435042000370430043f04380441043804$$ENDHEX$$, $$HEX20$$3d043504200032043a043b044e04470435043d043d044b04350420003204200030043a0442044b04$$ENDHEX$$-$$HEX6$$3e0442044704350442044b04$$ENDHEX$$
		// SYBASE-11823 $$HEX57$$12043e0437043d0430043304400430043604340435043d043804350420003f043e0441044004350434043d0438043a043e04320420003f043e04370438044604380438042000210422041e0420041d041e04200034043b044f0420001a0412042000310440043e043a04350440043e043204$$ENDHEX$$.
		// $$HEX12$$11043e04330430043a043e04320441043a04380439042000$$ENDHEX$$11.03.2024 $$HEX16$$34043e0431043004320438043b042000430441043b043e043204380435042000$$ENDHEX$$state_reversat <> 2 - $$HEX12$$1d04150420001e042204110418042004100422042c042000$$ENDHEX$$($$HEX19$$3d043504200032043a043b044e044704300442044c042000320420003e044204470451044204$$ENDHEX$$) $$HEX8$$3a043e043c0438044104410438043804$$ENDHEX$$, $$HEX35$$38043c0435044e044904380435042000320420003604430440043d0430043b0435042000380437043c0435043d0435043d043804390420004104420430044204430441042000$$ENDHEX$$"$$HEX8$$1e0442043b043e04360435043d043e04$$ENDHEX$$".
		IF (dw_list.object.state[ll_row] = 'A' or dw_list.object.state[ll_row] = 'D') and NVL(dw_list.object.rep_id[ll_row], -1) <= 0 and NVL(dw_list.object.state_reversat[ll_row], 0) <> 2 THEN 
			
			//----------------------------------------------------------------------------------------------------------------
			// SYBASE-4860 $$HEX56$$14043e043104300432043b0435043d043804350420003c043504450430043d04380437043c043004200032044b0432043e043404300420003e044804380431043e043a0420003f04400438042000330435043d0435044004300446043804380420003e04420447043504420430042000$$ENDHEX$$($$HEX26$$34043004420430042000430432043e043b044c043d0435043d0438044f04200041043e0442044004430434043d0438043a043004$$ENDHEX$$) $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 24.05.2018 $$HEX1$$3304$$ENDHEX$$.
			//$$HEX56$$1f0440043e043204350440044f0435043c0420003d04430436043d043e0420003b04380420003104430434043504420420003a043e043d04420440043e043b043b04380440043e043204300442044c04200034043004420443042000430432043e043b043d0435043d0438044f040900$$ENDHEX$$
			//----------------------------------------------------------------------------------------------------------------
			if	dw_list.object.com_type[ll_row] ='S' or dw_list.object.com_type[ll_row] ='E' then lb_check_work_date = true
			//----------------------------------------------------------------------------------------------------------------
			// SYBASE-3330 $$HEX33$$11043b043e043a04380440043e0432043a043004200032044b043f043b043004420420001a041204200013043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$.19.04.2016
			//----------------------------------------------------------------------------------------------------------------
			IF li_ignore_closed_period <> 1 THEN
				li_res = uf_check_closed_period(-1, dw_list.object.com_id[ll_row],  ls_error)
			ELSE
				li_res = 1
			END IF
			IF li_res  = -2   THEN   // $$HEX10$$1e044804380431043a0430042000110414042000$$ENDHEX$$- $$HEX29$$3f04400435043a04400430044904300435043c0420004004300431043e0442044304200041042000370430043f0440043e04410430043c043804$$ENDHEX$$
				ls_error =  ls_error +  "~r~r$$HEX30$$12044b043f043e043b043d0435043d043804350420003e043f0435044004300446043804380420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$" 
				if IsValid(lds_com) then destroy lds_com
				return uf_report_error(  ls_error, lb_autocommit )
			ELSEIF li_res  < 0 THEN
				ls_num_agreement =  dw_list.object.num_agreement[ll_row] 
				ld_com_sum =  dw_list.object.upd_com_sum[ll_row] 
				ld_paym_date =  dw_list.object.payment_date[ll_row] 
				IF li_ignore_closed_period =0  THEN
					IF MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", ls_error + '~r'  +ls_num_agreement +', $$HEX3$$1a0412042000$$ENDHEX$$' + & 
														string(ld_com_sum, '#,##0.00') + '$$HEX3$$400443043104$$ENDHEX$$. $$HEX3$$3e0442042000$$ENDHEX$$' + & 
														string(ld_paym_date, 'dd.mm.yyyy') +  & 
														"~r~r$$HEX34$$12043a043b044e044704300442044c0420003f043e0434043e0431043d044b04350420003a043e043c04380441044104380438042000320420003e044204470435044204$$ENDHEX$$?", Question!, YesNo!)  = 1 THEN 
						li_ignore_closed_period = 1
					ELSE
						li_ignore_closed_period = -1
					END IF
				END IF
				IF li_ignore_closed_period = -1 THEN
					ll_closed_count = ll_closed_count + 1  // $$HEX3$$3a043e043b04$$ENDHEX$$-$$HEX25$$32043e04200031043b043e043a04380440043e04320430043d043d044b04450420003a043e043c0438044104410438043904$$ENDHEX$$
					IF ll_closed_count <= 20 THEN
						ls_closed_period_info = ls_closed_period_info + '~r'  +ls_num_agreement +', $$HEX3$$1a0412042000$$ENDHEX$$' + & 
														string(ld_com_sum, '#,##0.00') + '$$HEX3$$400443043104$$ENDHEX$$. $$HEX3$$3e0442042000$$ENDHEX$$' + & 
														string(ld_paym_date, 'dd.mm.yyyy')
					END IF
				END IF
			END IF
			
			//mol sy-15074
			//SUPRT-13419 AIS - $$HEX32$$320420003e04420447043504420420003d043504200034043e043104300432043b044f044e04420441044f0420003a043e043c04380441044104380438042000$$ENDHEX$$3881546  2025-06-19 $$HEX10$$21044304400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX22$$180441043f044004300432043b0435043d0420003a043e0434042000370430043f0440043e04410430042000$$ENDHEX$$($$HEX13$$43043104400430043b0420003a04300432044b0447043a043804$$ENDHEX$$), $$HEX18$$34043e043104300432043b0435043d0420003a043e043d04420440043e043b044c042000$$ENDHEX$$SQLCode
			ld_com_id = dw_list.object.com_id[ll_row]
			  SELECT ais_commission.prior_rep_id,   
						ais_commission.bill_id  
				 INTO :ld_prior_rep_id,   
						:ld_bill_id  
				 FROM ais_commission  
				WHERE ais_commission.com_id = :ld_com_id using sqlca;
				if sqlca.SQLCode < 0 then 
					dw_list.SetItem (ll_row, "comment", '$$HEX98$$1e044804380431043a043004200032044b043f043e043b043d0435043d0438044f042000370430043f0440043e044104300420001f04400438043d04300434043b04350436043804420420003b04380420003a043e043c0438044104410438044f0420003f044004350434043204300440043804420435043b044c043d043e043c044304200030043a0442044304200038043b0438042000410447043504420443042000420438043f043004200032043704300438043c043e0437043004470451044204$$ENDHEX$$!')
					GOTO NEXT_ROW
				end if
				if nvl(ld_prior_rep_id,0) <>0 or nvl(ld_bill_id,0) <>0 then
					dw_list.SetItem (ll_row, "comment", '$$HEX19$$120420003e04420447045104420420003d043504200032043a043b044e044704300435043c04$$ENDHEX$$. $$HEX60$$1f04400438043d04300434043b04350436043804420420003f044004350434043204300440043804420435043b044c043d043e043c044304200030043a0442044304200038043b0438042000410447043504420443042000420438043f043004200032043704300438043c043e0437043004470451044204$$ENDHEX$$!')
					GOTO NEXT_ROW
				end if
			//----------------------------------------------------------------------------------------------------------------		
			
			IF li_res = 1 or li_ignore_closed_period   = 1 THEN  // SYBASE-3330 $$HEX63$$1d0435044204200031043b043e043a04380440043e0432043a04380420003d043004200032044b043f043b0430044204430420001a041204200038043b04380420003504410442044c04200040043004370440043504480435043d04380435042000300434043c0438043d043804410442044004300442043e0440043004$$ENDHEX$$
				//SYBASE-7595 2021-01-07 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX3$$100418042104$$ENDHEX$$. $$HEX23$$1f0440043e043204350440043a043004200037043d043004470435043d0438044f0420003f043e043b044f042000$$ENDHEX$$"$$HEX8$$1e0440043804330438043d0430043b04$$ENDHEX$$" $$HEX4$$3204200010041404$$ENDHEX$$/$$HEX24$$1404210420003f04400438042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$
				//$$HEX34$$170430043d043e0432043e0420003f043504400435044704380442044b043204300435043c04200037043d043004470435043d043804350420003f043e043b044f042000$$ENDHEX$$
				ls_update_foundation = dw_list.GetItemString(ll_row, "update_foundation")
				if pos(ls_update_foundation, "$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>", 1) > 1 or pos(ls_update_foundation, "$$HEX18$$40043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>", 1) > 1 then
					//$$HEX26$$120420003a043e043c043804410441043804380420003504410442044c04200043043f043e043c0438043d0430043d0438043504$$ENDHEX$$, $$HEX20$$470442043e0420001e0440043804330438043d0430043b0420003d04350420004104340430043d04$$ENDHEX$$
					//$$HEX13$$150441043b0438042000330430043b043e0447043a0430042000$$ENDHEX$$"$$HEX26$$12043a043b044e04470430044f0420001a0412042000310435043704200020003e0440043804330438043d0430043b043e043204$$ENDHEX$$" $$HEX7$$30043a044204380432043d043004$$ENDHEX$$, $$HEX25$$42043e04200037043d043004470435043d043804350420003f043e043b044f0420001e0440043804330438043d0430043b04$$ENDHEX$$=$$HEX63$$1d04350420004104340430043d042000380433043d043e0440043804400443043504420441044f04200038042000320441043504200032044b043104400430043d043d044b04350420001a041204200034043e043b0436043d044b0420003f043e043f043004410442044c042000320420003e0442044704350442044b04$$ENDHEX$$.
					if cbx_ignore_original.checked then 
						//$$HEX17$$1f044204380447043a04300420003f043e0441044204300432043b0435043d043004$$ENDHEX$$, $$HEX18$$380433043d043e04400438044004430435043c0420003e044804380431043a0438042000$$ENDHEX$$"<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>" $$HEX2$$38042000$$ENDHEX$$"<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>"
					else
						//$$HEX7$$1f044204380447043a0438042000$$ENDHEX$$"$$HEX26$$12043a043b044e04470430044f0420001a0412042000310435043704200020003e0440043804330438043d0430043b043e043204$$ENDHEX$$" $$HEX3$$3d0435044204$$ENDHEX$$, $$HEX32$$4d044204430420003a043e043c0438044104410438044e042000320420003e04420447045104420420003d043504200032043a043b044e044704300435043c04$$ENDHEX$$.
						GOTO NEXT_ROW
					end if
				end if	
				ll_r = lds_com.InsertRow(0)
				if ll_r <= 0  then
					ls_error = "$$HEX48$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$. $$HEX14$$1a043e043f04380440043e04320430043d0438043504200032042000$$ENDHEX$$DS."
					if IsValid(lds_com) then destroy lds_com
					return uf_report_error(  ls_error, lb_autocommit )
				end if
				lds_com.SetItem(ll_r, "com_id", dw_list.object.com_id[ll_row])
				lds_com.SetItem(ll_r, "com_type", dw_list.object.com_type[ll_row])
				lds_com.SetItem(ll_r, "recep_name", dw_list.object.recep_name[ll_row])
				//lds_com.SetItem(ll_r, "entity_id", dw_list.object.entity_id[ll_row])
				//$$HEX67$$170430043f043e043b043d0438043c042000400435043a04320438043704380442044b04200034043b044f0420003f0440043e043204350440043a04380420003404300442044b042000430432043e043b044c043d0435043d0438044f04200048044204300442043d044b044504200041043e0442044004430434043d0438043a043e043204$$ENDHEX$$
				if	dw_list.object.com_type[ll_row] ='S' or dw_list.object.com_type[ll_row] ='E' then
					lds_com.SetItem(ll_r, "entity_name", dw_list.object.sale_name[ll_row])
					//lds_com.SetItem(ll_r, "entity_id", dw_list.object.entity_id[ll_row])
					lds_com.SetItem(ll_r, "work_date_to", dw_list.object.work_date_to[ll_row])
				end if
				IF  dw_list.object.com_type[ll_row] = 'A' THEN
					IF NVL(dw_list.object.b2b_policy[ll_row], "NO") = "YES" THEN
						lds_com.SetItem(ll_r, "b2b", 1)
					ELSE
						lds_com.SetItem(ll_r, "b2b", 0)
					END IF	
				ELSE
					lds_com.SetItem(ll_r, "b2b", 0)
				END IF
	//$$HEX16$$34043b044f0420003304400443043f043f04420440043e0432043a0438042000$$ENDHEX$$6 ($$HEX12$$3f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$) $$HEX41$$41043e044504400430043d044f0435043c0420003f043e043a0440044b044204380435042000380420003a043e043d04420440043004330435043d0442043004200014043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 20.08.2024 SYBASE-14769
				if ll_group = 6 then
					lds_com.SetItem(ll_r, "entity_id", ld_entity_id) 
					
					if ls_cover_name_list = '$$HEX13$$1004320442043e043c043004420438044704350441043a043804$$ENDHEX$$' then
						lds_com.SetItem(ll_r, "cover_name", ls_cover_name_list_by_entity) 
					else
						lds_com.SetItem(ll_r, "cover_name", ls_cover_name_list) 
					end if	// ls_cover_name_list = '$$HEX13$$1004320442043e043c043004420438044704350441043a043804$$ENDHEX$$' 			
				end if	// ll_group = 6 
				lds_com.SetItem(ll_r, "spid",ll_spid)
			END IF
			
		END IF
		NEXT_ROW:
		if lb_BrokerList then // SYBASE-17256 $$HEX5$$27043004330430042000$$ENDHEX$$17.06.2025.  $$HEX39$$1f0440043804200032044b0431043e0440043504200041043f043e0441043e043104300420003304400443043f043f04380440043e0432043a04380420003e0442044704350442043e0432042000$$ENDHEX$$"$$HEX22$$1f043e04200041043f044004300432043e0447043d0438043a0443042000310440043e043a04350440043004$$ENDHEX$$" $$HEX46$$3e043104400430043104300442044b043204300435043c0430044f0420004104420440043e043a04300420003104350440043504420441044f0420003804370420003f0435044004350447043d044f0420004104420440043e043a04$$ENDHEX$$, $$HEX13$$3e0442043e043104400430043d043d044b044504200032042000$$ENDHEX$$DS.
			ll_RowDataObr++
			if ll_RowDataObr > ll_rowcount_selected then Exit  
			ld_com_id = ds_dataobr.object.com_id[ ll_RowDataObr ] 
			ls_Find = 'com_id=' + string(ld_com_id)
			ll_row = dw_list.find( ls_Find, 1, dw_list.rowcount( ) )
			if ll_row < 1 then
					return uf_report_error(  '$$HEX16$$1e044804380431043a04300420003e0431044004300431043e0442043a043804$$ENDHEX$$. $$HEX23$$1d04350420003e0431043d04300440044304360435043d04300420004104420440043e043a043004200041042000$$ENDHEX$$' + ls_Find, lb_autocommit )
			End if
		Else
			//$$HEX39$$11043504400451043c0420003d043e043c0435044004200041043b043504340443044e04490435043904200032044b04340435043b0435043d043d043e0439042000370430043f04380441043804$$ENDHEX$$, $$HEX47$$350441043b043804200031044b043b04200032044b043104400430043d04200041043f043e0441043e04310420003304400443043f043f04380440043e0432043a04380420003e0442044704350442043e04320420001d04150420002000$$ENDHEX$$"$$HEX22$$1f043e04200041043f044004300432043e0447043d0438043a0443042000310440043e043a04350440043004$$ENDHEX$$" 
			ll_row = dw_list.GetSelectedRow(ll_row)
		End if	
	LOOP
	ll_rowcount = lds_com.rowcount() 
	
	if ll_group = 6 and ll_rowcount = 0 then
		if li_check_group_6_sum = 0 then
			ls_error =  '$$HEX47$$1d043504200032044b043104400430043d043e0420003d04380420003e0434043d043e0433043e0420003f043e0441044004350434043d0438043a043004200038043704200041043f044004300432043e0447043d0438043a0430042000$$ENDHEX$$"$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$"!'
		else
			ls_error =  '$$HEX26$$1f043e0441044004350434043d0438043a043804200038043704200041043f044004300432043e0447043d0438043a0430042000$$ENDHEX$$"$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$" $$HEX43$$3d043504200038043c0435044e044204200034043504390441044204320443044904350433043e042000430441043b043e04320438044f0420003d0430042000340430044204430420003e0442044704350442043004$$ENDHEX$$!'
		end if
		//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
		if IsValid(lds_com) then destroy lds_com
		return uf_report_error(  ls_error, lb_autocommit )
	end if
	
	//ldt_report_start_dt = datetime (today (), now ())
	select GetDate() INTO :ldt_report_start_dt from (select 'One' as 'X') T using sqlca;
	ls_generation_step = "$$HEX18$$1a043e043f0438044004430435043c042000370430043f04380441043804200032042000$$ENDHEX$$DS. "
	select GetDate() INTO :ldt_report_ready_dt from (select 'One' as 'X') T using sqlca;
	insert dbo.ais_report_generate_log 
	(id_group, grouping, our_subj_id, entity_id, system, recep_name, insure_kind, com_currency
		  , com_type, ag_id, flag_official, com_sum, rep_id, rep_sum, com_count, storno_sum
		  , info
		  , rep_number, sign_elec, id_dover, generation_auto
		  , report_ready_dt, rep_sum_new, storno_sum_new, spid, report_start_dt, register_operator, generation_start
		  , Report_time)
	values (NULL, :ll_group, -1, -1, '%', NULL, NULL, NULL
		  , '%', NULL, NULL, NULL, NULL, NULL, :ll_rowcount, NULL
		  , " <$$HEX1$$2004$$ENDHEX$$:" + case 0 when 1 then "$$HEX9$$22043504410442043e0432044b0439042000$$ENDHEX$$" else Null end + case 0 when 0 then "$$HEX6$$2004430447043d043e043904$$ENDHEX$$" when 1 then "$$HEX7$$1004320442043e043c0430044204$$ENDHEX$$" end 
				+ "; $$HEX1$$1f04$$ENDHEX$$:" + "golden" + "; $$HEX1$$2104$$ENDHEX$$:" + "DB" + "; H:" + :ls_host_name + "; SP:" + :ls_generation_step + :ls_error + ">"
		  , NULL, -1, NULL, 0
		  , :ldt_report_ready_dt, NULL, NULL, :ll_spid, :ldt_report_start_dt, :ls_user_name, :ldt_generation_start
		  , convert(datetime, cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60/24)*24 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60)*60 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60)*60 as varchar(2))
						+ "." + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt) - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000)*1000 as varchar(3)), 20)
	)
	//from (select 'One' as 'X') T 
	using sqlca; 
	IF sqlca.sqlcode <> 0 THEN
		ls_error =  "$$HEX49$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e0432042000$$ENDHEX$$" + ls_generation_step + "~r" + sqlca.sqlerrtext
		//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
		if IsValid(lds_com) then destroy lds_com
		return uf_report_error(  ls_error, lb_autocommit )
	END IF
	sqlca.of_commit()
	
	//----------------------------------------------------------------------------------------------------------------
	// SYBASE-3330 $$HEX33$$11043b043e043a04380440043e0432043a043004200032044b043f043b043004420420001a041204200013043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$.19.04.2016
	//----------------------------------------------------------------------------------------------------------------
	IF ll_closed_count > 0 THEN 
		ls_error = '$$HEX25$$12044b043f043b0430044204300420001a04120420003704300431043b043e043a04380440043e04320430043d0430042000$$ENDHEX$$( $$HEX36$$3f043b04300442043504360438042000370430043a0440044b0442044b0445042000440438043d0430043d0441043e0432044b04450420003f043504400438043e0434043e043204$$ENDHEX$$), $$HEX13$$32044104350433043e042000370430043f043804410435043904$$ENDHEX$$: ' +string(ll_closed_count) + ls_closed_period_info
		IF ll_closed_count > 20 THEN ls_error = ls_error + ' $$HEX3$$380420004204$$ENDHEX$$.$$HEX1$$3404$$ENDHEX$$....'
		ll_rowcount = lds_com.rowcount() 
		IF ll_rowcount  = 0 THEN  
			if IsValid(lds_com) then destroy lds_com
			return uf_report_error(  ls_error, lb_autocommit )
		End if
	
		IF MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$",  ls_error + "~r~r$$HEX28$$1f0440043e0434043e043b043604380442044c042000330435043d04350440043004460438044e0420003e0442044704350442043e043204$$ENDHEX$$?", Question!, YEsNo!) <> 1 THEN
			ls_error = '$$HEX35$$130435043d04350440043004460438044f0420003e044104420430043d043e0432043b0435043d04300420003f043e043b044c0437043e0432043004420435043b0435043c04$$ENDHEX$$.'
			if IsValid(lds_com) then destroy lds_com
			return uf_report_error(  ls_error, lb_autocommit )
		ELSE
			//$$HEX9$$1e0431043d0443043b044f0435043c042000$$ENDHEX$$ls_error, $$HEX44$$420430043a0420003a0430043a0420003f043e043b044c0437043e0432043004420435043b044c04200040043504480438043b0420003f0440043e0434043e043b043604300442044c0420004004300431043e0442044304$$ENDHEX$$.
			ls_error = ""
		END IF
	END IF
	//----------------------------------------------------------------------------------------------------------------
	
	//----------------------------------------------------------------------------------------------------------------
	// SYBASE-4860 $$HEX56$$14043e043104300432043b0435043d043804350420003c043504450430043d04380437043c043004200032044b0432043e043404300420003e044804380431043e043a0420003f04400438042000330435043d0435044004300446043804380420003e04420447043504420430042000$$ENDHEX$$($$HEX26$$34043004420430042000430432043e043b044c043d0435043d0438044f04200041043e0442044004430434043d0438043a043004$$ENDHEX$$) $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 24.05.2018 $$HEX1$$3304$$ENDHEX$$.
	//$$HEX52$$1f0440043e043204350440044f0435043c0420003d0430043b0438044704380435042000430432043e043b0435043d043d044b044504200041043e0442044004430434043d0438043a043e0432042000380420003f0440043e0434043004320446043e0432040900$$ENDHEX$$
	//$$HEX26$$1f043e04200040043504370443043b044c0442043004420430043c0420004304340430043b044f0435043c042000380437042000$$ENDHEX$$ds $$HEX21$$34043b044f04200041043e043704340430043d0438044f0420003a043e043c0438044104410438043904$$ENDHEX$$
	//----------------------------------------------------------------------------------------------------------------
	
	if lb_check_work_date then
		li_res = uf_check_work_date(ref lds_com)
		if li_res < 0 then
			ls_error = "$$HEX31$$1e044804380431043a04300420003f0440043e043204350440043a04380420003404300442044b042000430432043e043b044c043d0435043d0438044f04$$ENDHEX$$."
			if IsValid(lds_com) then destroy lds_com
			return uf_report_error(  ls_error, lb_autocommit )
		end if	
	end if
	//$$HEX17$$12044b0445043e043404200034043b044f0420003e0442043b04300434043a043804$$ENDHEX$$
	//If Handle(GetApplication()) = 0 then return 0
	
	//----------------------------------------------------------------------------------------------------------------
	// $$HEX13$$1f0440043e043204350440044f0435043c0420003a043e043b04$$ENDHEX$$-$$HEX21$$32043e0420003e0442043e043104400430043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$
	ll_rowcount = lds_com.rowcount() 
	if ll_rowcount<= 0 then
		if ll_group = 6 then
			ls_error = "$$HEX56$$1e04420441044304420441044204320443044e0442042000340430043d043d044b043504200034043b044f04200044043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043e04320420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$.~r~n" + & 
			"$$HEX86$$1e0442044704350442044b0420003f043e0420003f043e043a0440044b04420438044f043c04200032043e0437043c043e0436043d043e042000410444043e0440043c04380440043e043204300442044c04200042043e043b044c043a043e04200034043b044f0420003f043e0441044004350434043d0438043a043e043204200038043704200041043f04380441043a043004200040043004370440043504480435043d043d044b044504$$ENDHEX$$."
		else
			ls_error = "$$HEX43$$1e04420441044304420441044204320443044e0442042000340430043d043d044b043504200034043b044f04200044043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043e043204$$ENDHEX$$."
		end if
		if IsValid(lds_com) then destroy lds_com
		return uf_report_error(  ls_error, lb_autocommit )
	end if
	
	//sqlca.usp_get_trancount( ld_trancount)
	// $$HEX24$$270438044104420438043c0420003204400435043c0435043d043d0443044e0420004204300431043b04380446044304$$ENDHEX$$
	//DELETE FROM user_commission_for_report WHERE spid = @@SPID using sqlca;
	DELETE FROM user_commission_for_report WHERE spid = :ll_spid using sqlca;
	IF sqlca.sqlcode <> 0 THEN
		ls_error =  "$$HEX48$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$. $$HEX25$$2304340430043b0435043d043804350420003f0435044004350434042000330435043d043504400430044604380435043904$$ENDHEX$$.~r" + sqlca.sqlerrtext
		//sqlca.of_rollback()	-- ROLLBACK $$HEX70$$37043404350441044c0420003104350441043f043e043b043504370435043d042000420430043a0420003a0430043a04200032044b043f043e043b043d044f043b04300441044c0420003f0440043e044104420430044f0420003e043f04350440043004460438044f042000410420003e0434043d043e04390420004204300431043b043804460435043904$$ENDHEX$$. 
		//$$HEX20$$1e043d04300420003b04380431043e04200032044b043f043e043b043d0438043b04300441044c04$$ENDHEX$$, $$HEX8$$3b04380431043e0420003d0435044204$$ENDHEX$$. $$HEX21$$150441043b04380420003f0440043e04380437043e0448043b04300420003e044804380431043a043004$$ENDHEX$$, $$HEX45$$42043e0420003d0438044704350433043e0420004104340435043b0430043d043e0420003d043504200031044b043b043e042000380420003e0442043a04300442044b043204300442044c0420003d0435044704350433043e04$$ENDHEX$$.
		//$$HEX74$$2204400430043d04370430043a04460438044f04200034043b044f04200041043e0432043c043504410442043d043e0433043e04200032044b0432043e043b043d0435043d0438044f04200041043b043504340443044e0449043504390420003e043f043504400430044604380438042000420443044204200042043e043604350420003d04350420003d04430436043d043004$$ENDHEX$$. $$HEX38$$2d044204380420003e043f0435044004300446043804380420003d0435042000370430043204380441044f04420420003e0434043d04300420003e044204200034044004430433043e043904$$ENDHEX$$.
		if IsValid(lds_com) then destroy lds_com
		return uf_report_error(  ls_error, lb_autocommit )
	END IF
	
	//sqlca.usp_get_trancount( ld_trancount)
	
	// $$HEX38$$21043e044504400430043d044f0435043c0420003e0442043e043104400430043d043d044b0435042000340430043d043d044b04350420003d04300420004104350440043204350440042000$$ENDHEX$$($$HEX7$$32043e0420003204400435043c04$$ENDHEX$$. $$HEX8$$4204300431043b043804460443042000$$ENDHEX$$user_commission_for_report)
	is_MicroHelp = "$$HEX37$$21043e044504400430043d044f0435043c0420003e0442043e043104400430043d043d044b0435042000340430043d043d044b04350420003d0430042000410435044004320435044004$$ENDHEX$$."
	w_frame_ag.SetMicroHelp(is_MicroHelp)
	//ldt_report_start_dt = datetime (today (), now ())
	select GetDate() INTO :ldt_report_start_dt from (select 'One' as 'X') T using sqlca;
	IF lds_com.update(TRUE, TRUE) <> 1 THEN
		ls_error =  "$$HEX48$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$. $$HEX26$$21043e044504400430043d044f0435043c042000340430043d043d044b04350420003d0430042000410435044004320435044004$$ENDHEX$$. ~r" + sqlca.sqlerrtext
		//sqlca.of_rollback()	-- ROLLBACK $$HEX70$$37043404350441044c0420003104350441043f043e043b043504370435043d042000420430043a0420003a0430043a04200032044b043f043e043b043d044f043b04300441044c0420003f0440043e044104420430044f0420003e043f04350440043004460438044f042000410420003e0434043d043e04390420004204300431043b043804460435043904$$ENDHEX$$. 
		//$$HEX20$$1e043d04300420003b04380431043e04200032044b043f043e043b043d0438043b04300441044c04$$ENDHEX$$, $$HEX8$$3b04380431043e0420003d0435044204$$ENDHEX$$. $$HEX21$$150441043b04380420003f0440043e04380437043e0448043b04300420003e044804380431043a043004$$ENDHEX$$, $$HEX45$$42043e0420003d0438044704350433043e0420004104340435043b0430043d043e0420003d043504200031044b043b043e042000380420003e0442043a04300442044b043204300442044c0420003d0435044704350433043e04$$ENDHEX$$.
		if IsValid(lds_com) then destroy lds_com
		return uf_report_error(  ls_error, lb_autocommit )
	END IF
	// $$HEX21$$170430043a0440044b043204300435043c0420004204400430043d04370430043a04460438044e040900$$ENDHEX$$//$$HEX32$$150441043b0438042000320420003d043004470430043b0435042000440443043d043a0446043804380420003f043e044104420430043204380442044c042000$$ENDHEX$$sqlca.AutoCommit = TRUE, $$HEX23$$42043e0420004104420440043e043a04300420003d0438043604350420003d04350420003d04430436043d043004$$ENDHEX$$.
	sqlca.of_commit()		//$$HEX16$$1d0430042000320441044f043a0438043904200041043b044304470430043904$$ENDHEX$$, $$HEX19$$3004200042043e04200041043b0435044204300435044204200038043d043e04330434043004$$ENDHEX$$.
	
	ls_generation_step = "$$HEX26$$21043e044504400430043d044f0435043c042000340430043d043d044b04350420003d0430042000410435044004320435044004$$ENDHEX$$. "
	select GetDate() INTO :ldt_report_ready_dt from (select 'One' as 'X') T using sqlca;
	insert dbo.ais_report_generate_log 
	(id_group, grouping, our_subj_id, entity_id, system, recep_name, insure_kind, com_currency
		  , com_type, ag_id, flag_official, com_sum, rep_id, rep_sum, com_count, storno_sum
		  , info
		  , rep_number, sign_elec, id_dover, generation_auto
		  , report_ready_dt, rep_sum_new, storno_sum_new, spid, report_start_dt, register_operator, generation_start
		  , Report_time)
	values (NULL, :ll_group, -1, -1, '%', NULL, NULL, NULL
		  , '%', NULL, NULL, NULL, NULL, NULL, :ll_rowcount, NULL
		  , " <$$HEX1$$2004$$ENDHEX$$:" + case 0 when 1 then "$$HEX9$$22043504410442043e0432044b0439042000$$ENDHEX$$" else Null end + case 0 when 0 then "$$HEX6$$2004430447043d043e043904$$ENDHEX$$" when 1 then "$$HEX7$$1004320442043e043c0430044204$$ENDHEX$$" end 
				+ "; $$HEX1$$1f04$$ENDHEX$$:" + "golden" + "; $$HEX1$$2104$$ENDHEX$$:" + "DB" + "; H:" + :ls_host_name + "; SP:" + :ls_generation_step + :ls_error + ">"
		  , NULL, -1, NULL, 0
		  , :ldt_report_ready_dt, NULL, NULL, :ll_spid, :ldt_report_start_dt, :ls_user_name, :ldt_generation_start
		  , convert(datetime, cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60/24)*24 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60)*60 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60)*60 as varchar(2))
						+ "." + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt) - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000)*1000 as varchar(3)), 20)
	)
	//from (select 'One' as 'X') T 
	using sqlca; 
	IF sqlca.sqlcode <> 0 THEN
		ls_error =  "$$HEX49$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e0432042000$$ENDHEX$$" + ls_generation_step + "~r" + sqlca.sqlerrtext
		if IsValid(lds_com) then destroy lds_com
		return uf_report_error(  ls_error, lb_autocommit )
	END IF
	sqlca.of_commit()
	
	//----------------------------------------------------------------------------------------------------------------------------
	//  $$HEX16$$24043e0440043c04380440043e04320430043d04380435042000380441044504$$ENDHEX$$.$$HEX16$$340430043d043d044b044504200037043004320435044004480435043d043e04$$ENDHEX$$
	//----------------------------------------------------------------------------------------------------------------------------
	//sqlca.usp_get_trancount( ld_trancount)
	
	//----------------------------------------------------------------------------------------------------------------------------
	//		$$HEX15$$130415041d04150420041004260418042f04200010041a0422041e041204$$ENDHEX$$-$$HEX7$$1e0422042704150422041e041204$$ENDHEX$$
	//----------------------------------------------------------------------------------------------------------------------------
	// $$HEX8$$21043e0437043404300435043c042000$$ENDHEX$$datastore $$HEX22$$4104200040043504370443043b044c0442043004420430043c04380420004004300441044704350442043004$$ENDHEX$$, $$HEX28$$3e043d043e04200020003f043e044104420440043e0435043d043e0420003d04300420003f0440043e044604350434044304400435042000$$ENDHEX$$usp_generate_report_2013,
	// $$HEX47$$320420003a043e0442043e0440043e043904200032044b043f043e043b043d044f043504420441044f0420003f0440043e044604350434044304400430042000330435043d04350440043004460438043804200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$.
	// $$HEX13$$12043e0437043204400430044904300435043c044b0439042000$$ENDHEX$$recordset - $$HEX26$$40043504370443043b044c0442043004420420004004300431043e0442044b0420003f0440043e04460435043404430440044b04$$ENDHEX$$
	//----------------------------------------------------------------------------------------------------------------------------
	//SYBASE-9491 $$HEX5$$13044304400438043d04$$ENDHEX$$
	//$$HEX22$$12044b043f043e043b043d044f043504420441044f0420003f0440043e044604350434044304400430042000$$ENDHEX$$dbo.usp_generate_report_2020_9490 $$HEX34$$410420003304400443043f043f04380440043e0432043a043e04390420003f043e042000440438043b04380430043b0430043c04200032043c043504410442043e042000$$ENDHEX$$
	// dbo.usp_generate_report_2020
	lds_result = CREATE datastore
	lds_result.DataObject =  'd_ds_generate_report_result_9490'		
	lds_result.SetTransObject(sqlca)
	
	// $$HEX26$$21043e044504400430043d044f0435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit	//$$HEX39$$2d0442043e04200031044b043b043e0420004104340435043b0430043d043e04200032042000410430043c043e043c0420003d043004470430043b0435042000440443043d043a04460438043804$$ENDHEX$$.
	//lb_autocommit = sqlca.AutoCommit
	//sqlca.AutoCommit = TRUE
	
	//sqlca.usp_get_trancount( ld_trancount)
	
	// $$HEX26$$21043e04310441044204320435043d043d043e042000330435043d04350440043004460438044f04200030043a0442043e043204$$ENDHEX$$-$$HEX8$$3e0442044704350442043e0432042000$$ENDHEX$$($$HEX24$$32044b043f043e043b043d044f043504420441044f042000320420003f0440043e044604350434044304400435042000$$ENDHEX$$usp_generate_report_2013 $$HEX4$$34043b044f042000$$ENDHEX$$lds_result (d_ds_generate_report_result_9490)
	is_MicroHelp = "$$HEX26$$21043e04310441044204320435043d043d043e042000330435043d04350440043004460438044f04200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$."
	w_frame_ag.SetMicroHelp(is_MicroHelp)
	
	//ldt_report_start_dt = datetime (today (), now ())
	select GetDate() INTO :ldt_report_start_dt from (select 'One' as 'X') T using sqlca;
	ls_generation_step = "$$HEX26$$21043e04310441044204320435043d043d043e042000330435043d04350440043004460438044f04200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$. $$HEX6$$1d043004470430043b043e04$$ENDHEX$$. "
	select GetDate() INTO :ldt_report_ready_dt from (select 'One' as 'X') T using sqlca;
	insert dbo.ais_report_generate_log 
	(id_group, grouping, our_subj_id, entity_id, system, recep_name, insure_kind, com_currency
		  , com_type, ag_id, flag_official, com_sum, rep_id, rep_sum, com_count, storno_sum
		  , info
		  , rep_number, sign_elec, id_dover, generation_auto
		  , report_ready_dt, rep_sum_new, storno_sum_new, spid, report_start_dt, register_operator, generation_start
		  , Report_time)
	values (NULL, :ll_group, -1, -1, '%', NULL, NULL, NULL
		  , '%', NULL, NULL, NULL, NULL, NULL, :ll_rowcount, NULL
		  , " <$$HEX1$$2004$$ENDHEX$$:" + case 0 when 1 then "$$HEX9$$22043504410442043e0432044b0439042000$$ENDHEX$$" else Null end + case 0 when 0 then "$$HEX6$$2004430447043d043e043904$$ENDHEX$$" when 1 then "$$HEX7$$1004320442043e043c0430044204$$ENDHEX$$" end 
				+ "; $$HEX1$$1f04$$ENDHEX$$:" + "golden" + "; $$HEX1$$2104$$ENDHEX$$:" + "DB" + "; H:" + :ls_host_name + "; SP:" + :ls_generation_step + :ls_error + ">"
		  , NULL, -1, NULL, 0
		  , :ldt_report_ready_dt, NULL, NULL, :ll_spid, :ldt_report_start_dt, :ls_user_name, :ldt_generation_start
		  , convert(datetime, cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60/24)*24 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60)*60 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60)*60 as varchar(2))
						+ "." + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt) - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000)*1000 as varchar(3)), 20)
	)
	//from (select 'One' as 'X') T 
	using sqlca; 
	IF sqlca.sqlcode <> 0 THEN
		ls_error =  "$$HEX49$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e0432042000$$ENDHEX$$" + ls_generation_step + "~r" + sqlca.sqlerrtext
		if IsValid(lds_com) then destroy lds_com; if IsValid(lds_result) then destroy lds_result
		return uf_report_error(  ls_error, lb_autocommit )
	END IF
	sqlca.of_commit()
	
	// $$HEX57$$2204400430043d04370430043a04460438044f0420003e0442043a0440044b04320430043504420441044f04200038042000370430043a0440044b04320430043504420441044f042000320420004504400430043d0438043c043e04390420003f0440043e04460435043404430440043504$$ENDHEX$$.
	li_debug = 0
	//$$HEX4$$1f04400438042000$$ENDHEX$$li_debug = 0 @spid = ll_spid = 10 $$HEX51$$3f0435044004350434043004510442042000320420003f0440043e0446043504340443044004430420003f044004380437043d0430043a042000370430043f04430441043a04300420003804370420004d0442043e0433043e0420003e043a043d0430042000$$ENDHEX$$"$$HEX26$$12043e0437043d0430043304400430043604340435043d043804350420003f043e0441044004350434043d0438043a043e043204$$ENDHEX$$", $$HEX40$$37043d043004470435043d04380435042000410430043c043e0433043e0420003e043f0440043504340435043b044f043504420441044f042000320420003f0440043e04460435043404430440043504$$ENDHEX$$
	//$$HEX4$$1f04400438042000$$ENDHEX$$li_debug = 1 @spid = ll_spid $$HEX30$$3f0435044004350434043004510442042000320420003f0440043e04460435043404430440044304200037043d043004470435043d04380435042000$$ENDHEX$$spid, $$HEX38$$470442043e0431044b042000370430043f04430441044204380442044c0420003504510420004004430447043a0430043c04380420003804370420001004400442043804370430043d043004$$ENDHEX$$
	if li_debug = 0 then 
		ll_spid_db = ll_spid
		ll_spid = 10
		//$$HEX56$$1f0435044004350434043004340438043c0420003204400435043c044f0420003d043004470430043b0430042000330435043d0435044004300446043804380420003e0442044704510442043e0432042000320420003e043a043d04350420003a043e043c0438044104410438043904$$ENDHEX$$.
		ls_user_rep_number = string(ldt_generation_start, "yyyy-mm-dd hh:mm:ss.fff") + "#" + ls_user_rep_number			//16.06.2021 19:57:57.473
	end if
	
	//SYBASE-9490 Gurin
	//ld_company_id $$HEX20$$3c043e04360435044204200038043c04350442044c04200037043d043004470435043d0438043504$$ENDHEX$$:
	//	-1 $$HEX14$$3b044e04310430044f0420003a043e043c043f0430043d0438044f04$$ENDHEX$$
	//	-2 $$HEX26$$32044b043104400430043d043e0420003d04350441043a043e043b044c043a043e0420003a043e043c043f0430043d0438043904$$ENDHEX$$
	// $$HEX55$$3b044e0431043e04350420003f043e043b043e0436043804420435043b044c043d043e04350420004704380441043b043e0420003e0437043d0430044704300435044204200032044b044b043104400430043d043d0443044e0420003a043e043c043f0430043d0438044e042000$$ENDHEX$$($$HEX6$$440438043b04380430043b04$$ENDHEX$$) 
	// $$HEX45$$150441043b0438042000320420003e043a043d0435042000130435043d04350440043004460438044f0420003e0442044704350442043e04320420003204350440043d0443043b043e0441044c0420003f043e043b0435042000$$ENDHEX$$"$$HEX20$$1104350437042000430447043504420430042000440438043b04380430043b04300420001a041204$$ENDHEX$$" $$HEX13$$41043e04200037043d043004470435043d04380435043c042000$$ENDHEX$$1, 
	// $$HEX36$$42043e042000320420003f0440043e044104350434044304400435042000380441043f043e043b044c043704430435043c04200032044b043104400430043d043d043e0435042000$$ENDHEX$$ld_company_id $$HEX15$$34043b044f0420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$
	IF dw_list.inv_parmlinkage.of_getparmvalue("all_filials", la_value) = 1 THEN
		ldc_all_filials = nvl(Dec(la_value),0) 
	END IF
	
	IF ll_group > 0 AND ldc_all_filials = 0 THEN		
		ld_company_id = 0
	ELSE
		IF ldc_all_filials = 1 THEN
			IF dw_list.inv_parmlinkage.of_getparmvalue("company_id", la_value) = 1 THEN
				ld_company_id = Dec(la_value)
			END IF
		END IF
	END IF
	
	ll_rowcount = lds_result.Retrieve(ld_company_id,  ll_group, ld_rep_id, ls_user_rep_number, 1, li_flag_external, li_debug, ll_spid, ls_cover_name_list)

	if li_debug = 1 then
		MessageBox( ' lds_result.Retrieve', 	'ld_company_id ~t= '   + String(nvl( String(ld_company_id) ,'Null') ) + &
													'~nll_group ~t~t= '   + String(nvl( String(ll_group) ,'Null') ) + &
													'~nls_user_rep_number ~t= '   + String(nvl( String(ls_user_rep_number) ,'Null') ) + &
													'~nli_flag_external ~t= '   + String(nvl( String(li_flag_external) ,'Null') ) + &
													'~nli_debug ~t~t= '   + String(nvl( String(li_debug) ,'Null') ) + &
													'~nll_spid ~t~t= '   + String(nvl( String(ll_spid) ,'Null') ) + &
													'~nls_cover_name_list ~t= '   + String(nvl( String( ls_cover_name_list) ,'Null') ) + &
													'~nll_rowcount ~t= '   + String(nvl( String( ll_rowcount) ,'Null') )  )
	End if

	
	//ll_rowcount = lds_result.rowcount( )		//$$HEX22$$2104470438044204300435043c0420004704380441043b043e0420004104420440043e043a04200032042000$$ENDHEX$$DS, lds_result.Retrieve $$HEX11$$32043e04370432044004300449043004350442042000$$ENDHEX$$-1
	// $$HEX7$$1f043e04470438043d0438043b04$$ENDHEX$$, $$HEX38$$320420003f0440043e04460435043404430440043504200031044b043b04300420003d0435043a0440043804420438044704350441043a0430044f0420003e044804380431043a0430042000$$ENDHEX$$- $$HEX39$$43043a043004370430043d0420003d043504410443044904350441044204320443044e04490438043904200038043d04340435043a04410420003a0420004204300431043b043804460435042000$$ENDHEX$$ais_commissions idx_com_id - $$HEX15$$370430043c0435043d0438043b042000350433043e0420003d0430042000$$ENDHEX$$PK_ais_commission.
	//ll_rowcount - $$HEX30$$4104420430043b04300420003f043e043b0443044704300442044c0420004704380441043b043e04200020004104420440043e043a04200032042000$$ENDHEX$$lds_result
	//execute dbo.usp_generate_report_2013
	//@our_subj_id, 			numeric(10, 0)				ld_company_id				-- ID $$HEX21$$3a043e043c043f0430043d043804380420003f043e04200043043c043e043b04470430043d0438044e04$$ENDHEX$$
	//@grouping, 				int = 0,                     	ll_group						-- $$HEX15$$220438043f0420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$:
	//@rep_id, 					numeric(10, 0) = NULL	ld_rep_id						-- ID  $$HEX20$$410443044904350441044204320443044e044904350433043e0420003e0442044704350442043004$$ENDHEX$$, $$HEX30$$320420003a043e0442043e0440044b043904200031044304340443044204200034043e043104300432043b0435043d044b0420001a04120420002000$$ENDHEX$$($$HEX12$$42043e043b044c043a043e04200034043b044f0420002000$$ENDHEX$$@grouping = 0)
	//@user_rep_number		varchar(32) = NULL		ls_user_rep_number		-- $$HEX12$$1d043e043c043504400420003e0442044704350442043004$$ENDHEX$$, $$HEX23$$37043004340430043d043d044b04390420003f043e043b044c0437043e0432043004420435043b0435043c042000$$ENDHEX$$($$HEX12$$42043e043b044c043a043e04200034043b044f0420002000$$ENDHEX$$@grouping = 3)
	//@include_storno			int = 1						1                 				-- $$HEX43$$3f044004380437043d0430043a042000200032043a043b044e04470435043d0438044f0420003204200030043a0442044b042000410442043e0440043d04380440043e04320430043d043d044b04450420001a041204$$ENDHEX$$
	//@flag_external			int = 0                   		li_flag_external				-- $$HEX37$$3f044004380437043d0430043a042000370430043f043e043b043d0435043d0438044f0420003d043e043c043504400430042000380420003404300442044b04200030043a0442043004$$ENDHEX$$. SYBASE-7122 2020-09-29 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 
	//@debug 					int = NULL                     0								-- $$HEX5$$20043504360438043c04$$ENDHEX$$: $$HEX8$$3e0442043b04300434043a0438042000$$ENDHEX$$@debug = 1; NULL $$HEX4$$38043b0438042000$$ENDHEX$$0 - $$HEX13$$4004300431043e04470438043904200040043504360438043c04$$ENDHEX$$; 55 - $$HEX32$$3004320442043e043c043004420438044704350441043a0430044f042000330435043d04350440043004460438044f0420003e0442044704510442043e043204$$ENDHEX$$.
	//@spid 						int = NULL                     Null							-- $$HEX25$$22043e043b044c043a043e04200034043b044f04200040043504360438043c04300420003e0442043b04300434043a043804$$ENDHEX$$, $$HEX9$$37043d043004470435043d04380435042000$$ENDHEX$$@spid $$HEX37$$3c043e0436043d043e0420003f043504400435043404300442044c042000470435044004350437042000320445043e0434043d043e04390420003f043004400430043c04350442044004$$ENDHEX$$, $$HEX12$$38043d04300447043504200031043504400451043c042000$$ENDHEX$$@@SPID
	
	// -- $$HEX15$$220438043f0420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$:
	// --      0  - $$HEX11$$3e044204410443044204410442043204430435044204$$ENDHEX$$, $$HEX30$$32043a043b044e04470435043d0438043504200032042000410443044904350441044204320443044e0449043804390420003e044204470435044204$$ENDHEX$$
	// $$HEX14$$21044204300440044b0439042000320430044004380430043d044204$$ENDHEX$$.
	// --      1  - $$HEX23$$3304400443043f043f04380440043e0432043a04300420003f043e0420003a043e043c043f0430043d0438043804$$ENDHEX$$, $$HEX10$$3f043e0441044004350434043d0438043a044304$$ENDHEX$$, $$HEX7$$410438044104420435043c043504$$ENDHEX$$, $$HEX16$$32043804340443042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$, $$HEX6$$320430043b044e0442043504$$ENDHEX$$, $$HEX7$$420438043f04430420001a041204$$ENDHEX$$, $$HEX2$$30043304$$ENDHEX$$.$$HEX8$$34043e0433043e0432043e0440044304$$ENDHEX$$
	// --      2  - $$HEX23$$3304400443043f043f04380440043e0432043a04300420003f043e0420003a043e043c043f0430043d0438043804$$ENDHEX$$, $$HEX10$$3f043e0441044004350434043d0438043a044304$$ENDHEX$$, $$HEX6$$320430043b044e0442043504$$ENDHEX$$, $$HEX7$$420438043f04430420001a041204$$ENDHEX$$
	// --      3  - $$HEX23$$3304400443043f043f04380440043e0432043a04300420003f043e0420003a043e043c043f0430043d0438043804$$ENDHEX$$, $$HEX6$$320430043b044e0442043504$$ENDHEX$$, $$HEX7$$420438043f04430420001a041204$$ENDHEX$$
	//
	// $$HEX13$$1d043e0432044b0439042000320430044004380430043d044204$$ENDHEX$$.
	//1		$$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$, $$HEX8$$410438044104420435043c0430043c04$$ENDHEX$$, $$HEX29$$34043e0433043e0432043e04400430043c0420003804200032043804340430043c042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$
	//2		$$HEX26$$3f043e0420003f043e0441044004350434043d0438043a0430043c0420003804200034043e0433043e0432043e04400430043c04$$ENDHEX$$
	//3		$$HEX15$$31043504370420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$
	//4		$$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$, $$HEX8$$410438044104420435043c0430043c04$$ENDHEX$$, $$HEX9$$34043e0433043e0432043e04400430043c04$$ENDHEX$$, $$HEX34$$32043804340430043c042000410442044004300445043e04320430043d0438044f042000380420003a0430043d0430043b0430043c0420003f0440043e04340430043604$$ENDHEX$$
	//5		$$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$, $$HEX20$$410438044104420435043c0430043c0420003804200034043e0433043e0432043e04400430043c04$$ENDHEX$$
	//
	//$$HEX35$$220435043f04350440044c0420004d0442043e04200041043e043e0442043204350442044104420432044304420420003f043004400430043c0435044204400430043c042000$$ENDHEX$$DW - $$HEX16$$3c043e0436043d043e0420003a043e0434042000430431044004300442044c04$$ENDHEX$$!
	//this.SetValue("rep_group", 1, "$$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$, $$HEX8$$410438044104420435043c0430043c04$$ENDHEX$$, $$HEX9$$34043e0433043e0432043e04400430043c04$$ENDHEX$$, $$HEX34$$32043804340430043c042000410442044004300445043e04320430043d0438044f042000380420003a0430043d0430043b0430043c0420003f0440043e04340430043604$$ENDHEX$$~t4")
	//this.SetValue("rep_group", 2, "$$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$, $$HEX8$$410438044104420435043c0430043c04$$ENDHEX$$, $$HEX29$$34043e0433043e0432043e04400430043c0420003804200032043804340430043c042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$~t1")
	//this.SetValue("rep_group", 3, "$$HEX26$$3f043e0420003f043e0441044004350434043d0438043a0430043c0420003804200034043e0433043e0432043e04400430043c04$$ENDHEX$$~t2")
	//this.SetValue("rep_group", 4, "$$HEX15$$31043504370420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$~t3") 	// SYBASE-2796 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 20.04.2015 
	//this.SetValue("rep_group", 5, "$$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$, $$HEX20$$410438044104420435043c0430043c0420003804200034043e0433043e0432043e04400430043c04$$ENDHEX$$~t5")
	
	//@include_storno int = 1                 -- $$HEX43$$3f044004380437043d0430043a042000200032043a043b044e04470435043d0438044f0420003204200030043a0442044b042000410442043e0440043d04380440043e04320430043d043d044b04450420001a041204$$ENDHEX$$
	is_MicroHelp = "$$HEX15$$130435043d04350440043004460438044f04200030043a0442043e043204$$ENDHEX$$-$$HEX17$$3e0442044704350442043e043204200037043004320435044004480435043d043004$$ENDHEX$$."
	w_frame_ag.SetMicroHelp(is_MicroHelp)
	//    ,system	varchar(3)
	//    ,recep_name	varchar(32)
	//    ,insure_kind	varchar(5)
	//    ,com_currency	varchar(3)
	//    ,com_type	char(1)
	
	//ldt_report_start_dt = datetime (today (), now ())
	select GetDate() INTO :ldt_report_start_dt from (select 'One' as 'X') T using sqlca;
	ls_generation_step = "$$HEX15$$130435043d04350440043004460438044f04200030043a0442043e043204$$ENDHEX$$-$$HEX17$$3e0442044704350442043e043204200037043004320435044004480435043d043004$$ENDHEX$$. "
	select GetDate() INTO :ldt_report_ready_dt from (select 'One' as 'X') T using sqlca;
	insert dbo.ais_report_generate_log 
	(id_group, grouping, our_subj_id, entity_id, system, recep_name, insure_kind, com_currency
		  , com_type, ag_id, flag_official, com_sum, rep_id, rep_sum, com_count, storno_sum
		  , info
		  , rep_number, sign_elec, id_dover, generation_auto
		  , report_ready_dt, rep_sum_new, storno_sum_new, spid, report_start_dt, register_operator, generation_start
		  , Report_time)
	values (NULL, :ll_group, -1, -1, '%', NULL, NULL, NULL
		  , '%', NULL, NULL, NULL, NULL, NULL, :ll_rowcount, NULL
		  , " <$$HEX1$$2004$$ENDHEX$$:" + case 0 when 1 then "$$HEX9$$22043504410442043e0432044b0439042000$$ENDHEX$$" else Null end + case 0 when 0 then "$$HEX6$$2004430447043d043e043904$$ENDHEX$$" when 1 then "$$HEX7$$1004320442043e043c0430044204$$ENDHEX$$" end 
				+ "; $$HEX1$$1f04$$ENDHEX$$:" + "golden" + "; $$HEX1$$2104$$ENDHEX$$:" + "DB" + "; H:" + :ls_host_name + "; SP:" + :ls_generation_step + :ls_error + ">"
		  , NULL, -1, NULL, 0
		  , :ldt_report_ready_dt, NULL, NULL, :ll_spid_db, :ldt_report_start_dt, :ls_user_name, :ldt_generation_start
		  , convert(datetime, cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60/24)*24 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60)*60 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60)*60 as varchar(2))
						+ "." + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt) - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000)*1000 as varchar(3)), 20)
	)
	using sqlca; 
	
	IF sqlca.sqlcode <> 0 THEN
		ls_error =  "$$HEX49$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e0432042000$$ENDHEX$$" + ls_generation_step + "~r" + sqlca.sqlerrtext
		//sqlca.of_rollback()
		//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
		if IsValid(lds_com) then destroy lds_com; if IsValid(lds_result) then destroy lds_result
		return uf_report_error(  ls_error, lb_autocommit )
	END IF
	sqlca.of_commit()
	
	//$$HEX25$$1f043e04470435043c04430420004d0442043e042000340435043b0430043504420441044f04200037043404350441044c04$$ENDHEX$$, $$HEX25$$300420003d0435042000320420004504400430043d0438043c043e04390420003f0440043e04460435043404430440043504$$ENDHEX$$?
	//$$HEX27$$1f0440043e044104420430043204380442044c04200037043d043004470435043d0438044f042000320420003f043e043b044f042000$$ENDHEX$$external_number	= rep_number, external_date = CONVERT(date, create_date) $$HEX8$$4204300431043b04380446044b042000$$ENDHEX$$ais_report
	//$$HEX21$$350441043b04380420003204370432043504340435043d04300420003f044204380447043a0430042000$$ENDHEX$$"$$HEX27$$170430043f043e043b043d04380442044c0420003d043e043c04350440042000380420003404300442044304200030043a0442043004$$ENDHEX$$" $$HEX36$$320420003e043a043d043504200032044b0431043e044004300420003304400443043f043f04380440043e0432043a043804200034043b044f0420003e0442044704350442043004$$ENDHEX$$.
	//SYBASE-7122 2020-09-29 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX51$$240443043d043a04460438043e043d0430043b0420003f043504400435043d043504410451043d042000320420003f0440043e044604350434044304400443042000330435043d0435044004300446043804380420003e0442044704510442043e0432042000$$ENDHEX$$(usp_generate_report_2013)
	//int i
	//if li_flag_external>0 then
	//	for i=1 to ll_rowcount
	//		ld_rep_id=lds_result.GetItemNumber(i,'rep_id')
	//		UPDATE ais_report
	//		SET external_number	= rep_number, external_date = CONVERT(date, create_date)
	//		WHERE rep_id	=	:ld_rep_id and 
	//					external_number IS NULL AND 
	//					external_date IS NULL
	//		using sqlca;
	//		IF sqlca.sqlcode <> 0 THEN
	//			ls_error =  "$$HEX24$$1e044804380431043a04300420003e0431043d043e0432043b0435043d0438044f0420003f043e043b04350439042000$$ENDHEX$$external_number $$HEX2$$38042000$$ENDHEX$$external_date $$HEX11$$34043b044f0420003e04420447043504420430042000$$ENDHEX$$ID = " + string(ld_rep_id) + "~r~n" + sqlca.sqlerrtext
	//			GOTO ERROR_EXIT
	//		END IF
	//	next
	//end if
	
	//----------------------------------------------------------------------------------------------------------------------------
	//  $$HEX25$$130435043d04350440043004460438044f04200030043a0442043e043204200037043004320435044004480435043d043004$$ENDHEX$$
	//----------------------------------------------------------------------------------------------------------------------------
	
	// $$HEX39$$2304340430043b044f0435043c0420003204410435042000340430043d043d044b04350420003804370420003204400435043c0435043d043d043e04390420004204300431043b04380446044b04$$ENDHEX$$
	ls_generation_step = "$$HEX30$$2304340430043b044f0435043c042000340430043d043d044b04350420003f043e0441043b0435042000330435043d04350440043004460438043804$$ENDHEX$$."
	//DELETE FROM user_commission_for_report WHERE spid = @@SPID using sqlca;
	DELETE FROM user_commission_for_report WHERE spid = :ll_spid_db using sqlca;
	IF sqlca.sqlcode <> 0 THEN
		ls_error =  "$$HEX48$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$. " + ls_generation_step + "~r" + sqlca.sqlerrtext
		//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
		if IsValid(lds_com) then destroy lds_com; if IsValid(lds_result) then destroy lds_result
		return uf_report_error(  ls_error, lb_autocommit )
	END IF
	sqlca.of_commit()
	
	//----------------------------------------------------------------------------------------------------------------------------
	// $$HEX23$$1e0442043e04310440043004360435043d0438043504200040043504370443043b044c044204300442043e043204$$ENDHEX$$
	is_MicroHelp = "$$HEX23$$1e0442043e04310440043004360435043d0438043504200040043504370443043b044c044204300442043e043204$$ENDHEX$$."
	w_frame_ag.SetMicroHelp(is_MicroHelp)
	
	//ldt_report_start_dt = datetime (today (), now ())
	select GetDate() INTO :ldt_report_start_dt from (select 'One' as 'X') T using sqlca;
	ls_generation_step = "$$HEX23$$1e0442043e04310440043004360435043d0438043504200040043504370443043b044c044204300442043e043204$$ENDHEX$$. "
	select GetDate() INTO :ldt_report_ready_dt from (select 'One' as 'X') T using sqlca;
	insert dbo.ais_report_generate_log 
	(id_group, grouping, our_subj_id, entity_id, system, recep_name, insure_kind, com_currency
		  , com_type, ag_id, flag_official, com_sum, rep_id, rep_sum, com_count, storno_sum
		  , info
		  , rep_number, sign_elec, id_dover, generation_auto
		  , report_ready_dt, rep_sum_new, storno_sum_new, spid, report_start_dt, register_operator, generation_start
		  , Report_time)
	values (NULL, :ll_group, -1, -1, '%', NULL, NULL, NULL
		  , '%', NULL, NULL, NULL, NULL, NULL, :ll_rowcount, NULL
		  , " <$$HEX1$$2004$$ENDHEX$$:" + case 0 when 1 then "$$HEX9$$22043504410442043e0432044b0439042000$$ENDHEX$$" else Null end + case 0 when 0 then "$$HEX6$$2004430447043d043e043904$$ENDHEX$$" when 1 then "$$HEX7$$1004320442043e043c0430044204$$ENDHEX$$" end 
				+ "; $$HEX1$$1f04$$ENDHEX$$:" + "golden" + "; $$HEX1$$2104$$ENDHEX$$:" + "DB" + "; H:" + :ls_host_name + "; SP:" + :ls_generation_step + :ls_error + ">"
		  , NULL, -1, NULL, 0
		  , :ldt_report_ready_dt, NULL, NULL, :ll_spid_db, :ldt_report_start_dt, :ls_user_name, :ldt_generation_start
		  , convert(datetime, cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60/24)*24 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60/60)*60 as varchar(2))
						+ ":" + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000 - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000/60)*60 as varchar(2))
						+ "." + cast(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt) - ceiling(DATEDIFF(ms, :ldt_report_start_dt, :ldt_report_ready_dt)/1000)*1000 as varchar(3)), 20)
	)
	//from (select 'One' as 'X') T 
	using sqlca; 
	IF sqlca.sqlcode <> 0 THEN
		ls_error =  "$$HEX48$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$. " + ls_generation_step + "~r" + sqlca.sqlerrtext
		//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
		if IsValid(lds_com) then destroy lds_com; if IsValid(lds_result) then destroy lds_result
		return uf_report_error(  ls_error, lb_autocommit )
	END IF
	sqlca.of_commit()
	
 	//$$HEX37$$1f0440043e0441043c043e0442044004200040043504370443043b044c044204300442043e0432042000330435043d0435044004300446043804380420003e0442044704510442043004$$ENDHEX$$.
	//$$HEX22$$1f043e043a04300420004d0442043e0420003e04410442043004320438043c04200037043404350441044c04$$ENDHEX$$, $$HEX23$$470442043e0431044b04200040043e0431043e04420420003d043504200041043b043e043c0430043b0441044f04$$ENDHEX$$. $$HEX22$$1f043e0442043e043c0420003f043504400435043d043504410435043c0420003f043e0441043b0435042000$$ENDHEX$$MessageBox
	OpenWithParm ( lwnd_result, lds_result, "w_generate_report_result" )
	// Retrieve $$HEX68$$41043f04380441043a04300420001a041204200032044b043f043e043b043d044f043504420441044f04200042043e043b044c043a043e04200034043b044f04200041043b044304470430044f04200041043e043704340430043d0438044f04200045043e0442044f04200031044b0420003e0434043d043e0433043e04200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$
	if ll_rowcount > 0 then 
		//IF lds_result.Find("NOT IsNull(rep_id) ", 1, ll_rowcount) > 0 THEN	cb_filter.post event clicked()
		//$$HEX18$$1f043e043a043004360435043c04200032044104350420004104420440043e043a043804$$ENDHEX$$.
		if ll_group = 6 then
			//$$HEX16$$14043b044f0420003304400443043f043f04380440043e0432043a0438042000$$ENDHEX$$6 $$HEX42$$41043f04380441043e043a0420003a043e043c043804410441043804390420003d04350420003e0431043d043e0432043b044f0435043c0420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$.
		else
			IF ll_rowcount > 0 THEN	cb_filter.post event clicked()
		end if
	end if
	////----------------------------------------------------------------------------------------------------------------------------
	//ERROR_EXIT:
	//// $$HEX16$$150441043b04380420003e044804380431043a043004200031044b043b043004$$ENDHEX$$, $$HEX3$$42043e042000$$ENDHEX$$ls_error $$HEX8$$3d0435043f044304410442043e043504$$ENDHEX$$, $$HEX25$$32044b0432043e04340438043c04200041043e043e043104490435043d043804350420003e04310420004d0442043e043c04$$ENDHEX$$. 
	//if ls_error <> "" then 
	//	MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$",  "608!~r" + ls_error)
	//else
	//	
	//	if ll_count_original > 0 then
	//		ls_error = "$$HEX17$$12044b043104400430043d043d044b0435042000370430043f043804410438042000$$ENDHEX$$($$HEX5$$32044104350433043e04$$ENDHEX$$: " + string(ll_rowcount_selected) + ") $$HEX28$$41043e04340435044004360430043b04380420001a041204200031043504370420003e0440043804330438043d0430043b043e0432042000$$ENDHEX$$(" + string(ll_count_original) + ")."
	//	else
	//		ls_error = "$$HEX17$$12044b043104400430043d043d044b0435042000370430043f043804410438042000$$ENDHEX$$($$HEX5$$32044104350433043e04$$ENDHEX$$: " + string(ll_rowcount_selected) + ") $$HEX30$$3d043504200041043e04340435044004360430043b04380420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$."
	//	end if
	//	//$$HEX13$$150441043b0438042000330430043b043e0447043a0430042000$$ENDHEX$$"$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$" $$HEX7$$30043a044204380432043d043004$$ENDHEX$$, $$HEX25$$42043e04200037043d043004470435043d043804350420003f043e043b044f0420001e0440043804330438043d0430043b04$$ENDHEX$$=$$HEX63$$1d04350420004104340430043d042000380433043d043e0440043804400443043504420441044f04200038042000320441043504200032044b043104400430043d043d044b04350420001a041204200034043e043b0436043d044b0420003f043e043f043004410442044c042000320420003e0442044704350442044b04$$ENDHEX$$.
	//	if cbx_ignore_original.checked and ll_count_original > 0 then 
	//		ls_error = ls_error + "~r~n$$HEX8$$130430043b043e0447043a0430042000$$ENDHEX$$'$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$' $$HEX12$$31044b043b043004200010041a042204180412041d041004$$ENDHEX$$.~r~n$$HEX35$$1a041204200031043504370420003e0440043804330438043d0430043b043e043204200032043a043b044e04470435043d044b042000320420003e0442044704510442044b04$$ENDHEX$$." 
	//	end if
	//	if not cbx_ignore_original.checked and ll_count_original > 0 then 
	//		ls_error = ls_error + "~r~n$$HEX8$$130430043b043e0447043a0430042000$$ENDHEX$$'$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$' $$HEX14$$31044b043b04300420001d04150410041a042204180412041d041004$$ENDHEX$$.~r~n$$HEX38$$1a041204200031043504370420003e0440043804330438043d0430043b043e0432042000320420003e0442044704510442044b0420001d041504200012041a041b042e04270415041d042b04$$ENDHEX$$." 
	//	end if
	//	
	//	MessageBox("$$HEX27$$130435043d04350440043004460438044f0420003e0442044704350442043e043204200037043004320435044004480435043d043004$$ENDHEX$$.",  ls_error, Information!)
	//end if
	//////$$HEX37$$1f0440043e0441043c043e0442044004200040043504370443043b044c044204300442043e0432042000330435043d0435044004300446043804380420003e0442044704510442043004$$ENDHEX$$.
	//////$$HEX22$$1f043e043a04300420004d0442043e04200037043404350441044c042000370430043a0440043e0435043c04$$ENDHEX$$, $$HEX23$$470442043e0431044b04200040043e0431043e04420420003d043504200041043b043e043c0430043b0441044f04$$ENDHEX$$.
	////OpenWithParm ( lwnd_result, lds_result, "w_generate_report_result" )
	////// Retrieve $$HEX68$$41043f04380441043a04300420001a041204200032044b043f043e043b043d044f043504420441044f04200042043e043b044c043a043e04200034043b044f04200041043b044304470430044f04200041043e043704340430043d0438044f04200045043e0442044f04200031044b0420003e0434043d043e0433043e04200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$
	////if ll_rowcount > 0 then 
	////	//IF lds_result.Find("NOT IsNull(rep_id) ", 1, ll_rowcount) > 0 THEN	cb_filter.post event clicked()
	////	//$$HEX18$$1f043e043a043004360435043c04200032044104350420004104420440043e043a043804$$ENDHEX$$.
	////	if ll_group = 6 then
	////		//$$HEX16$$14043b044f0420003304400443043f043f04380440043e0432043a0438042000$$ENDHEX$$6 $$HEX42$$41043f04380441043e043a0420003a043e043c043804410441043804390420003d04350420003e0431043d043e0432043b044f0435043c0420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$.
	////	else
	////		IF ll_rowcount > 0 THEN	cb_filter.post event clicked()
	////	end if
	////end if
	////
	////$$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
	//sqlca.AutoCommit = lb_autocommit
	////sqlca.usp_get_trancount( ld_trancount)
	
	if IsValid(lds_com) then destroy lds_com
	if IsValid(lds_result) then destroy lds_result
	return 0									
end function

public function integer uf_report_get_cover_name_list (integer ll_group, ref string ls_cover_name_list, ref boolean lb_autocommit);	// SYBASE-17256 $$HEX5$$27043004330430042000$$ENDHEX$$08.07.2025   $$HEX36$$32044b04320435043b0420003e0431044004300431043e0442043a0443042000320420003e044204340435043b044c043d0443044e042000440443043d043a04460438044e042000$$ENDHEX$$
	// SYBASE-14271 $$HEX12$$11043e04330430043a043e04320441043a04380439042000$$ENDHEX$$20.06.2024.
	// $$HEX21$$12043e0437043204400430044904300435043c044b04390420003f043004400430043c04350442044004$$ENDHEX$$: $$HEX15$$41043f04380441043e043a0420003f043e043a0440044b04420438043904$$ENDHEX$$

Any la_cover_name_list

	IF ll_group = 6 then
		IF dw_list.inv_parmlinkage.of_getparmvalue("cover_name_list", la_cover_name_list) <> 1 then 
			return uf_report_error(   "$$HEX33$$1e044804380431043a04300420003f0440043804200032044b0431043e0440043504200041043f04380441043a04300420003f043e043a0440044b04420438043904$$ENDHEX$$.", lb_autocommit )
		END IF
		
		ls_cover_name_list = nvl(String(la_cover_name_list), '$$HEX3$$120441043504$$ENDHEX$$')
		
		if Mid(ls_cover_name_list, 1, 4) = '$$HEX3$$120441043504$$ENDHEX$$;' then
			ls_cover_name_list = '$$HEX3$$120441043504$$ENDHEX$$'
		elseif Pos(lower(ls_cover_name_list),lower('$$HEX13$$1004320442043e043c043004420438044704350441043a043804$$ENDHEX$$')) > 0 then
			ls_cover_name_list = '$$HEX13$$1004320442043e043c043004420438044704350441043a043804$$ENDHEX$$'
		end if
	END IF
	return 0

end function

public function string uf_set_update_foundation (string as_old, string as_new, boolean ab_new_first);// SYBASE-18766 $$HEX38$$1a043e044004400435043a044204380440043e0432043a04300420003e0441043d043e04320430043d0438044f04200034043b044f042000380437043c0435043d0435043d04380439042000$$ENDHEX$$ABogachenkov 16.02.2026
// $$HEX38$$240443043d043a04460438044f04200044043e0440043c043804400443043504420420003d043e0432043e043504200037043d043004470435043d043804350420003f043e043b044f042000$$ENDHEX$$update_foundation $$HEX33$$4104200043044704350442043e043c0420003e043304400430043d043804470435043d0438044f042000350433043e04200034043b0438043d044b04200032042000$$ENDHEX$$255 $$HEX8$$410438043c0432043e043b043e043204$$ENDHEX$$
// as_old $$HEX16$$41044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$+ char(13) + char(10)
// $$HEX17$$1a043e043c043c0435043d0442043004400438043904200032043804340430042000$$ENDHEX$$<$$HEX24$$1a04120420003f04400438043d044f044204300420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$, $$HEX22$$3d043e0420003e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>, $$HEX41$$3a043e0442043e0440044b04390420003f0440043e0441044204300432043b044f043504420441044f0420003f044004380420003004320442043e043c043004420438044704350441043a043e043c042000$$ENDHEX$$
// $$HEX17$$3f04400438043d044f0442043804380420003a043e043c0438044104410438043904$$ENDHEX$$, $$HEX31$$320441043504330434043004200034043e043b04360435043d04200031044b0442044c042000410430043c044b043c0420003f043504400432044b043c04$$ENDHEX$$, $$HEX12$$350441043b04380420003e043d0420003504410442044c04$$ENDHEX$$.
// $$HEX5$$350441043b0438042000$$ENDHEX$$ab_new_first = true - $$HEX19$$3d043e0432044b04390420003a043e043c043c0435043d044204300440043804390420003404$$ENDHEX$$.$$HEX1$$3104$$ENDHEX$$. $$HEX6$$3f043504400432044b043c04$$ENDHEX$$

string  ls_upfo='', ls_first_comm='', ls_tmp, ls_new, ls_old
integer li_not_enough, li_pos, li_start_pos=1
boolean lb_star=true

// $$HEX8$$1f0440043e0432043504400438043c04$$ENDHEX$$, $$HEX40$$350441043b04380420003d043e0432044b04390420003a043e043c043c0435043d0442043004400438043904200043043604350420003504410442044c0420003204200041044204300440043e043c04$$ENDHEX$$, $$HEX21$$42043e04200034043e043104300432043b044f0442044c0420003d043504200031044304340435043c04$$ENDHEX$$
ls_old = f_global_replace (f_global_replace (f_global_replace (as_old, ' ', ''), char(13), ''), char(10), '')
ls_new = f_global_replace (f_global_replace (f_global_replace (as_new, ' ', ''), char(13), ''), char(10), '')
if pos (ls_old, ls_new) > 0 then return left (as_old, len (as_old) -2)

if ab_new_first then
	// $$HEX25$$41043d043004470430043b04300420003d043e0432044b04390420003a043e043c043c0435043d0442043004400438043904$$ENDHEX$$
	ls_upfo = as_new 
	if len (ls_upfo) >= 253 or as_old = '' then
		ls_upfo = left (ls_upfo, 255)
	else
		if as_new <> '' and as_old <> '' then ls_upfo += char(13) + char(10)
		ls_tmp = left (as_old, len (as_old) -2)
		li_not_enough = len (ls_upfo) + 1 + len (ls_tmp) - 255
		if li_not_enough > 0 then
			// $$HEX13$$3d043504200032043b0435043704300435043c04200032042000$$ENDHEX$$255
			ls_tmp = mid (ls_tmp, li_not_enough +1)
			do while left (ls_tmp, 1) = char(13) or left (ls_tmp, 1) = char(10)
				ls_tmp = mid (ls_tmp, 2)
				lb_star=false
			loop
			if lb_star then ls_tmp = '*'+ ls_tmp	// $$HEX14$$470442043e0431044b0420003f043e043a0430043704300442044c04$$ENDHEX$$, $$HEX33$$470442043e0420003a043e043c043c0435043d0442043004400438043904200031044b043b0420003e04310440043504370430043d04200041043b04350432043004$$ENDHEX$$
		end if
		ls_upfo += ls_tmp
	end if

else
	if len (as_old) + len (as_new) <= 255 then
		ls_upfo = as_old + as_new
		
	elseif len (as_new) >= 253 then
		ls_upfo = as_new
	
	else
		if left (as_old, 1) ='<' and pos (as_old, '>') > 0 then 
			// $$HEX31$$3004320442043e043c043004420438044704350441043a043804390420003a043e043c043c0435043d044204300440043804390420003504410442044c04$$ENDHEX$$
			li_start_pos = pos (as_old, '>') + 1
			if li_start_pos + 1 + len (as_new) > 255 then
				// $$HEX27$$3004320442043e043c043004420438044704350441043a043804390420003a043e043c043c0435043d04420430044004380439042000$$ENDHEX$$+ $$HEX16$$3d043e0432044b04390420003f044004350432044b04480430044e0442042000$$ENDHEX$$255 $$HEX8$$410438043c0432043e043b043e043204$$ENDHEX$$. 
				// $$HEX52$$1e044204400435043704300435043c0420003e044204200041044204300440043e0433043e04200041043a043e043b044c043a043e04200032043b04350437043504420420003804200034043e043104300432043b044f0435043c0420003d043e0432044b043904$$ENDHEX$$. $$HEX11$$1d04300420004d0442043e043c042000320441045104$$ENDHEX$$
				ls_upfo = left (as_old, 255 - len (as_new) - 2) + char(13) + char(10) + as_new
				
			else
				// $$HEX79$$3f043e0441043b04350420003004320442043e043c043004420438044704350441043a043e0433043e0420003a043e043c043c0435043d0442043004400438044f0420004304340430043b044f0435043c0420003d04350432043b043504370430044e044904380435042000410438043c0432043e043b044b0420003804200034043e043104300432043b044f0435043c0420003d043e0432044b043904$$ENDHEX$$
				ls_first_comm = left (as_old, li_start_pos -1)
				ls_tmp = trim (mid (as_old, li_start_pos))
				// $$HEX13$$4304340430043b0438043c04200041043b043504320430042000$$ENDHEX$$char(13) $$HEX2$$38042000$$ENDHEX$$char(10), $$HEX10$$350441043b04380420003504410442044c042000$$ENDHEX$$
				do while left (ls_tmp, 1) = char(13) or left (ls_tmp, 1) = char(10)
					ls_tmp = mid (ls_tmp, 2)
				loop
				li_not_enough = len (ls_first_comm) + 3 + len (as_new) - 255
				ls_tmp = mid (ls_tmp, li_not_enough +1)
				do while left (ls_tmp, 1) = char(13) or left (ls_tmp, 1) = char(10)
					ls_tmp = mid (ls_tmp, 2)
					lb_star=false
				loop
				ls_upfo = ls_first_comm + char(13) + char(10)
				if lb_star then ls_upfo += '*'	// $$HEX14$$470442043e0431044b0420003f043e043a0430043704300442044c04$$ENDHEX$$, $$HEX33$$470442043e0420003a043e043c043c0435043d0442043004400438043904200031044b043b0420003e04310440043504370430043d04200041043b04350432043004$$ENDHEX$$
				ls_upfo += as_new
			end if
			
		else
			// $$HEX31$$3004320442043e043c043004420438044704350441043a043e0433043e0420003a043e043c043c0435043d0442043004400438044f0420003d0435044204$$ENDHEX$$
			li_not_enough = len (as_old) + 1 + len (as_new) - 255
			ls_tmp = mid (as_old, li_not_enough +1)
			do while left (ls_tmp, 1) = char(13) or left (ls_tmp, 1) = char(10)
				ls_tmp = mid (ls_tmp, 2)
				lb_star=false
			loop
			ls_upfo = ''
			if lb_star then ls_upfo += '*'	// $$HEX14$$470442043e0431044b0420003f043e043a0430043704300442044c04$$ENDHEX$$, $$HEX33$$470442043e0420003a043e043c043c0435043d0442043004400438043904200031044b043b0420003e04310440043504370430043d04200041043b04350432043004$$ENDHEX$$
			ls_upfo += ls_tmp + as_new
		end if
	end if		
end if

return ls_upfo


end function

on w_middleman_commission_b2b.create
int iCurrent
call super::create
this.pb_ag_find=create pb_ag_find
this.cbx_all_base=create cbx_all_base
this.st_policy_filter=create st_policy_filter
this.ddlb_policy_filter=create ddlb_policy_filter
this.cb_sellers_report_auto=create cb_sellers_report_auto
this.cb_sellers_comm_auto=create cb_sellers_comm_auto
this.st_2=create st_2
this.cbx_ignore_original=create cbx_ignore_original
this.cb_report_auto_cons=create cb_report_auto_cons
this.st_1=create st_1
this.cb_report_auto_agent=create cb_report_auto_agent
this.cb_comm_auto=create cb_comm_auto
this.p_11=create p_11
this.p_10=create p_10
this.p_9=create p_9
this.p_8=create p_8
this.p_7=create p_7
this.p_6=create p_6
this.p_5=create p_5
this.p_4=create p_4
this.p_3=create p_3
this.p_2=create p_2
this.p_1=create p_1
this.sle_mid_name=create sle_mid_name
this.st_mid_name=create st_mid_name
this.cb_import_act=create cb_import_act
this.cb_dep=create cb_dep
this.cbx_full=create cbx_full
this.cbx_ignore_date=create cbx_ignore_date
this.cbx_ignore=create cbx_ignore
this.cb_report=create cb_report
this.ddlb_state=create ddlb_state
this.cb_state=create cb_state
this.st_state=create st_state
this.cb_close=create cb_close
this.cb_filter=create cb_filter
this.cb_save=create cb_save
this.cb_excel=create cb_excel
this.cb_add=create cb_add
this.cb_delete=create cb_delete
this.dw_list=create dw_list
this.cb_select_all=create cb_select_all
this.cbx_null=create cbx_null
this.gb_1=create gb_1
this.gb_2=create gb_2
this.cb_edit=create cb_edit
this.gb_3=create gb_3
this.dw_insure_kind=create dw_insure_kind
this.dw_reception_area=create dw_reception_area
this.dw_filter=create dw_filter
this.st_datetest=create st_datetest
iCurrent=UpperBound(this.Control)
this.Control[iCurrent+1]=this.pb_ag_find
this.Control[iCurrent+2]=this.cbx_all_base
this.Control[iCurrent+3]=this.st_policy_filter
this.Control[iCurrent+4]=this.ddlb_policy_filter
this.Control[iCurrent+5]=this.cb_sellers_report_auto
this.Control[iCurrent+6]=this.cb_sellers_comm_auto
this.Control[iCurrent+7]=this.st_2
this.Control[iCurrent+8]=this.cbx_ignore_original
this.Control[iCurrent+9]=this.cb_report_auto_cons
this.Control[iCurrent+10]=this.st_1
this.Control[iCurrent+11]=this.cb_report_auto_agent
this.Control[iCurrent+12]=this.cb_comm_auto
this.Control[iCurrent+13]=this.p_11
this.Control[iCurrent+14]=this.p_10
this.Control[iCurrent+15]=this.p_9
this.Control[iCurrent+16]=this.p_8
this.Control[iCurrent+17]=this.p_7
this.Control[iCurrent+18]=this.p_6
this.Control[iCurrent+19]=this.p_5
this.Control[iCurrent+20]=this.p_4
this.Control[iCurrent+21]=this.p_3
this.Control[iCurrent+22]=this.p_2
this.Control[iCurrent+23]=this.p_1
this.Control[iCurrent+24]=this.sle_mid_name
this.Control[iCurrent+25]=this.st_mid_name
this.Control[iCurrent+26]=this.cb_import_act
this.Control[iCurrent+27]=this.cb_dep
this.Control[iCurrent+28]=this.cbx_full
this.Control[iCurrent+29]=this.cbx_ignore_date
this.Control[iCurrent+30]=this.cbx_ignore
this.Control[iCurrent+31]=this.cb_report
this.Control[iCurrent+32]=this.ddlb_state
this.Control[iCurrent+33]=this.cb_state
this.Control[iCurrent+34]=this.st_state
this.Control[iCurrent+35]=this.cb_close
this.Control[iCurrent+36]=this.cb_filter
this.Control[iCurrent+37]=this.cb_save
this.Control[iCurrent+38]=this.cb_excel
this.Control[iCurrent+39]=this.cb_add
this.Control[iCurrent+40]=this.cb_delete
this.Control[iCurrent+41]=this.dw_list
this.Control[iCurrent+42]=this.cb_select_all
this.Control[iCurrent+43]=this.cbx_null
this.Control[iCurrent+44]=this.gb_1
this.Control[iCurrent+45]=this.gb_2
this.Control[iCurrent+46]=this.cb_edit
this.Control[iCurrent+47]=this.gb_3
this.Control[iCurrent+48]=this.dw_insure_kind
this.Control[iCurrent+49]=this.dw_reception_area
this.Control[iCurrent+50]=this.dw_filter
this.Control[iCurrent+51]=this.st_datetest
end on

on w_middleman_commission_b2b.destroy
call super::destroy
destroy(this.pb_ag_find)
destroy(this.cbx_all_base)
destroy(this.st_policy_filter)
destroy(this.ddlb_policy_filter)
destroy(this.cb_sellers_report_auto)
destroy(this.cb_sellers_comm_auto)
destroy(this.st_2)
destroy(this.cbx_ignore_original)
destroy(this.cb_report_auto_cons)
destroy(this.st_1)
destroy(this.cb_report_auto_agent)
destroy(this.cb_comm_auto)
destroy(this.p_11)
destroy(this.p_10)
destroy(this.p_9)
destroy(this.p_8)
destroy(this.p_7)
destroy(this.p_6)
destroy(this.p_5)
destroy(this.p_4)
destroy(this.p_3)
destroy(this.p_2)
destroy(this.p_1)
destroy(this.sle_mid_name)
destroy(this.st_mid_name)
destroy(this.cb_import_act)
destroy(this.cb_dep)
destroy(this.cbx_full)
destroy(this.cbx_ignore_date)
destroy(this.cbx_ignore)
destroy(this.cb_report)
destroy(this.ddlb_state)
destroy(this.cb_state)
destroy(this.st_state)
destroy(this.cb_close)
destroy(this.cb_filter)
destroy(this.cb_save)
destroy(this.cb_excel)
destroy(this.cb_add)
destroy(this.cb_delete)
destroy(this.dw_list)
destroy(this.cb_select_all)
destroy(this.cbx_null)
destroy(this.gb_1)
destroy(this.gb_2)
destroy(this.cb_edit)
destroy(this.gb_3)
destroy(this.dw_insure_kind)
destroy(this.dw_reception_area)
destroy(this.dw_filter)
destroy(this.st_datetest)
end on

event open;call super::open;int li_right_ignore
string ls_modify
string ls_login, ls_filters, ls_filt[], ls_tmp=''
long   ll_n, i
n_cst_string	lnv_string

this.of_setresize(true)

this.inv_resize.of_register(dw_list, "ScaleToRight&Bottom")

//this.inv_resize.of_register(cbx_full, "FixedToRight")

//this.inv_resize.of_register(cb_filter, "FixedToRight")
//this.inv_resize.of_register(p_1, "FixedToRight")

//this.inv_resize.of_register(gb_1, "FixedToRight")
//this.inv_resize.of_register(st_mid_name, "FixedToRight")
//this.inv_resize.of_register(sle_mid_name, "FixedToRight")
//this.inv_resize.of_register(cb_dep, "FixedToRight")
//this.inv_resize.of_register(p_2, "FixedToRight")

//this.inv_resize.of_register(gb_2, "FixedToRight")
//this.inv_resize.of_register(cbx_ignore, "FixedToRight")
//this.inv_resize.of_register(cbx_ignore_date, "FixedToRight")
//this.inv_resize.of_register(cb_report, "FixedToRight")
//this.inv_resize.of_register(p_3, "FixedToRight")
//this.inv_resize.of_register(cb_import_act, "FixedToRight")
//this.inv_resize.of_register(p_4, "FixedToRight")

this.inv_resize.of_register(cb_add, "FixedToBottom")
this.inv_resize.of_register(cb_select_all, "FixedToBottom")
this.inv_resize.of_register(cb_edit, "FixedToBottom")
this.inv_resize.of_register(cb_delete, "FixedToBottom")
this.inv_resize.of_register(cb_close, "FixedToRight&Bottom")
this.inv_resize.of_register(st_datetest, "FixedToRight&Bottom")
this.inv_resize.of_register(cb_save, "FixedToRight&Bottom")
this.inv_resize.of_register(p_10, "FixedToRight&Bottom")
this.inv_resize.of_register(p_11, "FixedToRight&Bottom")
this.inv_resize.of_register(cb_excel, "FixedToBottom")
this.inv_resize.of_register(cb_state, "FixedToBottom")
this.inv_resize.of_register(st_state, "FixedToBottom")
this.inv_resize.of_register(ddlb_state, "FixedToBottom")
this.inv_resize.of_register(cbx_null, "FixedToBottom")
this.inv_resize.of_register(p_5, "FixedToBottom")
this.inv_resize.of_register(p_6, "FixedToBottom")
this.inv_resize.of_register(p_7, "FixedToBottom")
this.inv_resize.of_register(p_8, "FixedToBottom")
this.inv_resize.of_register(p_9, "FixedToBottom")
this.inv_resize.of_register (pb_ag_find, "FixedToBottom")	// SYBASE-19995 28.09.2026

this.inv_resize.of_register (st_2, "FixedToRight")
this.inv_resize.of_register(cb_comm_auto, "FixedToRight")
this.inv_resize.of_register (cb_sellers_comm_auto, "FixedToRight")
this.inv_resize.of_register(cb_report_auto_agent, "FixedToRight")
this.inv_resize.of_register(cb_report_auto_cons, "FixedToRight")
this.inv_resize.of_register (cb_sellers_report_auto, "FixedToRight")
//this.inv_resize.of_register(st_test, "FixedToRight")
this.inv_resize.of_register(st_1, "FixedToRight")
this.inv_resize.of_register(gb_3, "FixedToRight")


ddlb_state.Enabled = (gnv_app.ib_admin_role   or gnv_app.ib_operator_role  or gnv_app.ib_b2b_role  )
cb_state.Enabled = (gnv_app.ib_admin_role   or gnv_app.ib_operator_role )
cb_edit.Enabled = (gnv_app.ib_admin_role   or gnv_app.ib_operator_role )
cb_save.Enabled = (gnv_app.ib_admin_role   or gnv_app.ib_operator_role  or gnv_app.ib_b2b_role  )
cb_import_act.Enabled = (gnv_app.ib_admin_role   or gnv_app.ib_operator_role )
//cb_import_act.Enabled = (gnv_app.ib_admin_role   or  UPPER(sqlca.logid) = 'PASHUMA' or UPPER(sqlca.logid ) = 'MASYAIR' or UPPER(sqlca.logid ) = 'EHKTOIR')

// $$HEX23$$1f04400430043204300420003d04300420003f043504400435043a043b044e0447043004420435043b044c042000$$ENDHEX$$cbx_ignore
SetNull(li_right_ignore)
IF (gnv_app.ib_admin_role   or gnv_app.ib_operator_role ) then
	select sum(1) into :li_right_ignore
	from gb_sys_user_parm sp
	where sp.user_login = suser_name()
	and   sp.group_code in ('operator', 'admin') 
	and sp.parm_code = "our_subj_id" 
	and  sp.parm_value = '-1' using sqlca;
END IF
cbx_ignore.enabled = (nvl(li_right_ignore, -1) > 0 and gnv_app.ib_form_report )

/*
if gnv_app.ib_cb_audit then
	gb_1.visible = false
	cb_dep.visible = false
	p_2.visible = false
	st_mid_name.visible = false
	sle_mid_name.visible = false
	cb_report.visible = false
	/////////////////////////////////
	cb_import_act.visible = false
	p_4.visible = false
	/////////////////////////////////////
	cbx_ignore.visible = false
	cbx_ignore_date.visible = false
	p_3.visible = false
	
	gb_2.visible = false
	// SYBASE-17167  ABogachenkov  03.06.2025  $$HEX20$$3f043e043a04300437042000320441043504450420003f043e043b04380441043e04320420002000$$ENDHEX$$gb_1 -> t_act_template, gb_work_out -> t_work_out
	//ls_modify ="dep_id_t.visible='0' dep_id.visible='0' t_3.visible='0' dep_all.visible='0' dep_ex.visible='0' b_dep_delete.visible='0' b_dep_select.visible='0' agr_policy_number.visible='0'  t_20.visible='0' flag_official.visible='0' t_11.visible='0' report_type.visible='0' report_type_t.visible='0' id_act_template.visible='0' gb_1.visible='0' work_date_to.visible='0' work_date_dn.visible='0' gb_work_out.visible='0' b2b.visible='0' t_13.visible='0' rep_date_from.visible='0' rep_date_to.visible='0' t_14.visible='0' t_15.visible='0' payment_id.visible='0' payment_id.visible='0' coll_id.visible='0' rep_number.visible='0' t_21.visible='0' t_22.visible='0' t_19.visible='0' state.visible='0' t_10.visible='0' bill_status.visible='0' t_16.visible='0'"
	ls_modify ="dep_id_t.visible='0' dep_id.visible='0' t_3.visible='0' dep_all.visible='0' dep_ex.visible='0' b_dep_delete.visible='0' b_dep_select.visible='0' agr_policy_number.visible='0'  t_20.visible='0' flag_official.visible='0' t_11.visible='0' report_type.visible='0' report_type_t.visible='0' id_act_template.visible='0' t_act_template.visible='0' work_date_to.visible='0' work_date_dn.visible='0' t_work_out.visible='0' b2b.visible='0' t_13.visible='0' rep_date_from.visible='0' rep_date_to.visible='0' t_14.visible='0' t_15.visible='0' payment_id.visible='0' payment_id.visible='0' coll_id.visible='0' rep_number.visible='0' t_21.visible='0' t_22.visible='0' t_19.visible='0' state.visible='0' t_10.visible='0' bill_status.visible='0' t_16.visible='0'"
	dw_filter.modify(ls_modify)
	
	dw_filter.Object.dep_all.visible=false
	dw_filter.Object.dep_ex.visible=false
	dw_filter.Object.b_dep_delete.visible=false
	dw_filter.Object.b_dep_select.visible=false
	dw_filter.Object.t_1.visible=false
	dw_filter.Object.recep_name.visible=false
	
	ls_modify ="update_foundation.visible='0' agr_agreement.visible='0'  percent_max.visible='0' state.visible='0' rep_number.visible='0' rep_state.visible='0' rep_date.visible='0' policy_new.visible='0' report_name.visible='0' reestr_date.visible='0' pp_sum.visible='0' pp_currency.visible='0' update_user.visible='0' link_user.visible='0' link_datetime.visible='0'  com_id.visible='0' paym_info.visible='0' purpose.visible='0' comp_multidrive.visible='0' comment.visible='0' correct.visible='0' bill_status.visible='0'"
	if dw_list.dataobject = "d_agent_commission_list" then
		ls_modify +=" compute_b2b.visible='0'"
	end if	
	dw_list.modify(ls_modify)
	dw_list.modify(ls_modify)
	cb_excel.visible = false
	cb_edit.visible = false
	cb_delete.visible = false
	cb_select_all.visible = false
	st_state.visible = false
	ddlb_state.visible = false
	cb_state.visible = false
	cbx_null.visible = false
	cb_save.visible = false
	p_5.visible = false
	p_6.visible = false
	p_7.visible = false
	p_8.visible = false
	p_9.visible = false
	p_10.visible = false
	
	dw_list.Object.recep_name.Visible = 0
	dw_list.Object.dep_full_name.Visible = 0
	dw_list.Object.state_reversat.Visible = 0

	cbx_ignore_original.visible = false
end if
*/


// SYBASE-7123 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2020-12-15
//$$HEX56$$14043e044104420443043f0420003a04200040043504360438043c04430420004204350441044204380440043e04320430043d0438044f042000440443043d043a04460438043e043d0430043b04300420003204200031043e04350432043e043c04200040043504360438043c043504$$ENDHEX$$.
//$$HEX8$$1f0440043e0432043504400438043c04$$ENDHEX$$, $$HEX65$$470442043e042000340430043d043d043e043c04430420003f043e043b044c0437043e0432043004420435043b044e04200034043e04370432043e043b0435043d043e0420003f043e043b044c0437043e043204300442044c0441044f0420004d04420438043c04200038043d0441044204400443043c0435043d0442043e043c04$$ENDHEX$$.
integer	li_return
boolean	lb_enabled
select count(*) into :li_return from dbo.user_advanced
where us_id = suser_id()
using SQLCA;
//$$HEX31$$150441043b04380420003e043d0420003504410442044c0420003204200041043f04380441043a0435042000380437043104400430043d043d044b044504$$ENDHEX$$, $$HEX23$$42043e0433043404300420003f043e0434043a043b044e04470438043c04200034043e044104420443043f042000$$ENDHEX$$
IF li_return = 1 THEN
	lb_enabled = True
ELSE
	lb_enabled = False
END IF
//$$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2021-03-22 
//$$HEX96$$14043e044104420443043f0420003a0420003a043d043e043f043a0430043c0420001004320442043e043c0430044204380447043504410433043e0420003f044004380451043c04300420003a043e043c0438044104410438043904200038042000330435043d0435044004300446043804380420003e0442044704510442043e043204200042043e043b044c043a043e04200034043b044f0420004d0442043804450420003f043e043b044c0437043e0432043004420435043b0435043904$$ENDHEX$$.
select count(*) into :ls_login from dbo.user_advanced
where us_id = suser_id()
using SQLCA;

//$$HEX44$$12043804340438043c043e04410442044c04200032043a043b044e04470430043504420441044f04200042043e043b044c043a043e04200034043b044f0420004d0442043804450420001b043e04330438043d043e043204$$ENDHEX$$: 
SELECT lower(suser_name()) INTO :ls_login FROM (select 'One' as 'X') T using sqlca;
//'KutyrEk','SerdyAn','EhktoIr','KoryaYu','Agronsky','PAmaeva','KartsKr'

// SYBASE-14623 /14625 ABogachenkov 27.11.2024 $$HEX45$$14043e044104420443043f0420003a0420003d043e0432043e043c0443042000440443043d043a04460438043e043d0430043b04430420003d04430436043d043e0420003404300442044c04200042043e043b044c043a043e04$$ENDHEX$$:
//
// Nikitina Irina <INikitina@renins.com>; EhktoIr
// Koryagina Yulia <YKoryagina@renins.com>; KoryaYu
// Flegentova Yulia <YFlegentova@srtv.renins.com>; DavydYu1 
// Butorina Mariya <MButorina@renins.com>; ButorMa
// Kutyrina Ekaterina <EKutyrina@renins.com>; KutyrEk
// Lacheva Ekaterina <ELacheva@renins.com>; LacheEk
// Karpova Olga <OKarpova2@renins.com>; KarpoOl3
// Gorokhov Nikita <NGorokhov@renins.com>; GorokNi
// $$HEX14$$12043004400435043d0446043e043204300420002e043b0438044f04$$ENDHEX$$;  VarenYu		// $$HEX14$$4204350441044204380440043e043204490438044604300420002000$$ENDHEX$$23.01.2025   ABogachenkov 
// $$HEX18$$280438043f0438043b043e0432043004200015043a04300442043504400438043d043004$$ENDHEX$$; shipiek	// 11.02.2026   ABogachenkov
choose case ls_login
	case 'kutyrek', 'serdyan', 'agronsky', 'gurinev', 'abogachenkov', 'butorma', 'karpool3', 'lacheek', 'gorokni', &
		  'ehktoir', 'koryayu', 'davydyu1', 'varenyu', 'abogatov', 'vchaga', 'shipiek'
		gb_3.visible = True 
		st_1.visible = True
		cb_comm_auto.visible = True
		cb_report_auto_agent.visible = True
		cb_report_auto_cons.visible = True
		st_2.visible = True
		cb_sellers_comm_auto.visible = True
		cb_sellers_report_auto.visible = True
	case else
		gb_3.visible = False
		st_1.visible = False
		cb_comm_auto.visible = False
		cb_report_auto_agent.visible = False
		cb_report_auto_cons.visible = False
		st_2.visible = False
		cb_sellers_comm_auto.visible = False
		cb_sellers_report_auto.visible = False
end choose

// SYBASE-17167  ABogachenkov  03.06.2025  $$HEX67$$370430043f043e043b043d0438043c04200032044b043f043004340430044e04490438043904200041043f04380441043e043a04200041042000430441043b043e04320438044f043c0438042000440438043b044c04420440043004200034043b044f0420003f043e043a0430043704300420003f043e043b04380441043e04320420002000$$ENDHEX$$-->>
select dbo.fn_policy_actual_filter_clause () into :ls_filters from (select 'One' as 'X') T ;
if sqlca.sqlcode <> 0 then
	messageBox ('$$HEX9$$1e044804380431043a043004200011041404$$ENDHEX$$', '$$HEX26$$1e044804380431043a04300420003f0440043804200032044b0437043e04320435042000440443043d043a044604380438042000$$ENDHEX$$dbo.fn_policy_actual_filter_clause: ~n'+ sqlca.sqlErrtext, StopSign!)
	ls_filters = is_policy_filter_def
end if

ll_n = lnv_string.of_ParseToArray (ls_filters, "#", ls_filt)
if ll_n <= 0 then
	MessageBox ('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX51$$1e044804380431043a04300420003f043e043b044304470435043d0438044f04200041043f04380441043a0430042000430441043b043e04320438043904200034043b044f0420003f043e043a0430043704300420003f043e043b04380441043e0432042000$$ENDHEX$$(dbo.fn_policy_actual_filter_clause): ~n'+ nvl (ls_filters, 'null'), StopSign!)
	ls_filt[1]= is_policy_filter_def
end if
for i = 1 to upperBound (ls_filt)
	if pos (ls_filt[i], '&&') <= 0 then
		MessageBox ('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX53$$1e044804380431043a04300420003204200041044204400443043a0442044304400435042000430441043b043e04320438044f042000440438043b044c04420440043004200034043b044f0420003f043e043a0430043704300420003f043e043b04380441043e043204$$ENDHEX$$: '+ nvl (ls_filt[i], 'null'), StopSign!)
		continue
	end if
	ddlb_policy_filter.AddItem (ls_filt[i])
next
if ddlb_policy_filter.TotalItems () <= 0 then 
	ls_filt[1]= is_policy_filter_def
	ddlb_policy_filter.AddItem (is_policy_filter_def)
end if
	
ddlb_policy_filter.SelectItem (1)
ls_tmp = trim (mid (ls_filt[1], pos (ls_filt[1], '&&') + 2))
if ls_tmp <> '%' then is_policy_filter = ls_tmp
//	<<--

/*
//SYBASE-13904
int		ll_ret
ll_ret = 1		//$$HEX20$$1f043e04200043043c043e043b04470430043d0438044e042000410442043004320438043c042000$$ENDHEX$$1 - $$HEX9$$40043004370440043504480435043d043e04$$ENDHEX$$.
//ll_ret = sqlca.usp_check_user_special_right("Error_cdp")	//$$HEX47$$150441043b0438042000430420003f043e043b044c0437043e0432043004420435043b044f04200043044104420430043d043e0432043b0435043d042000370430043f0440043504420420003d0430042000400435044104430440044104$$ENDHEX$$, $$HEX21$$3f0440043e0446043504340443044004300420003204350440043d045104420420003d043e043b044c04$$ENDHEX$$.
ll_ret = sqlca.usp_check_user_special_right("cdp")	//$$HEX47$$150441043b0438042000430420003f043e043b044c0437043e0432043004420435043b044f04200043044104420430043d043e0432043b0435043d042000370430043f0440043504420420003d0430042000400435044104430440044104$$ENDHEX$$, $$HEX21$$3f0440043e0446043504340443044004300420003204350440043d045104420420003d043e043b044c04$$ENDHEX$$.
if ll_ret = 0 then
	dw_filter.object.report_type_t.visible = false
	dw_filter.object.report_type.visible = false
	dw_filter.object.t_bad.visible = false
	dw_filter.object.bad_report_type.visible = false
end if
*/

//SYBASE-19051 $$HEX15$$1f0440043e043204350440043a0430042000260411042000200424042000$$ENDHEX$$2026 04.2026 20260317 Gronskiy
this.event ue_change_for_cb()

dw_insure_kind.post event ue_display()
dw_reception_area.post event ue_display()

dw_filter.post event ue_display()
//this.post event ue_apply_rights()
dw_filter.post event ue_change_company(gd_our_subj_id)
is_id_filial = string(gd_our_subj_id)
is_id_department = ''
dw_filter.post event ue_filter_period()



//cb_filter.post event clicked()


end event

event resize;call super::resize;
if (newwidth < 4540) then this.Width = 4540
if (newheight < 2140) then this.Height = 2140
end event

event pfc_postopen;call super::pfc_postopen;// ************************************************
// Modified: 18.01.2022	by: Gronskiy
//     What: 	SYBASE-9039 $$HEX58$$21043e043704340430043d0438043504200041043f044004300432043e0447043d0438043a043004200034043b044f0420003f043e0441044004350434043d0438043a043e04320420004104200040043e043b044c044e042000110440043e043a04350440042000320420001004180421042000$$ENDHEX$$
// ************************************************
string ls_pbobject
int li_enabled

ls_pbobject = 'w_middleman_commission_b2b.dw_filter.from_broker_ref'
select dbo.uf_check_enabled(:ls_pbobject) into :li_enabled from sysusers;
if li_enabled <> 1 Then dw_filter.object.from_broker_ref.visible = 0

end event

type pb_ag_find from u_pb within w_middleman_commission_b2b
integer x = 3049
integer y = 1988
integer width = 297
integer height = 100
integer taborder = 210
string text = "$$HEX8$$1d043004390442043804200010041404$$ENDHEX$$"
string powertiptext = "$$HEX38$$1e043f0440043504340435043b04380442044c04200010041404200034043b044f04200032044b04340435043b0435043d043d044b04450420003a043e043c04380441044104380439042000$$ENDHEX$$($$HEX2$$41042000$$ENDHEX$$Ctrl - $$HEX15$$42043e043b044c043a043e0420003f043e04380441043a04200010041404$$ENDHEX$$)"
long backcolor = 134217750
end type

event clicked;call super::clicked;// SYBASE-19995  ABogachenkov 28.09.2026  $$HEX25$$180441043f044004300432043b0435043d043804350420003a043e043c043804410441043804390420003104350437042000$$ENDHEX$$AG_ID
long ll_rc

//parent.event ue_find_ag_id (/*integer ai_update*/, /*boolean ab_wo_ag_only*/, /*boolean ai_show_result */)

if keyDown (KeyControl!) then
	// $$HEX15$$1f0440043e04410442043e0420003d043004390442043804200010041404$$ENDHEX$$, $$HEX17$$34043004360435042000350441043b04380420003e043d0420003504410442044c04$$ENDHEX$$, $$HEX20$$3804200032044b0432043504410442043804200038043d0444043e0440043c043004460438044e04$$ENDHEX$$. $$HEX15$$1104350437042000370430043f0438044104380420003204200011041404$$ENDHEX$$
	ll_rc = parent.event ue_find_ag_id (0, false, true)
	
else
	ll_rc = parent.event ue_find_ag_id (1, true, true)
end if

end event

type cbx_all_base from checkbox within w_middleman_commission_b2b
integer x = 1353
integer y = 792
integer width = 933
integer height = 64
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = " $$HEX32$$1f043e043a0430043704300442044c04200032044104350420003e0441043d043e04320430043d0438044f042000380437043c0435043d0435043d0438043904$$ENDHEX$$"
end type

event clicked;// SYBASE-18766 $$HEX38$$1a043e044004400435043a044204380440043e0432043a04300420003e0441043d043e04320430043d0438044f04200034043b044f042000380437043c0435043d0435043d04380439042000$$ENDHEX$$ABogachenkov 11.02.2026
if this.checked then
	dw_list.Object.update_foundation.Height.AutoSize = "Yes"
	dw_list.Object.DataWindow.Detail.Height.AutoSize = "Yes"
else
	//dw_list.Object.DataWindow.Detail.Height.AutoSize = "No"
	dw_list.Object.update_foundation.Height.AutoSize = "No"
end if
end event

type st_policy_filter from statictext within w_middleman_commission_b2b
integer x = 2853
integer y = 368
integer width = 485
integer height = 52
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long backcolor = 67108864
string text = "$$HEX17$$1f043e043a04300437044b043204300442044c0420003f043e043b04380441044b04$$ENDHEX$$"
alignment alignment = right!
boolean focusrectangle = false
end type

type ddlb_policy_filter from dropdownlistbox within w_middleman_commission_b2b
integer x = 3360
integer y = 352
integer width = 1029
integer height = 408
integer taborder = 210
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
boolean sorted = false
boolean vscrollbar = true
borderstyle borderstyle = stylelowered!
end type

event selectionchanged;// SYBASE-17167  ABogachenkov  03.06.2025  $$HEX18$$3f043e043a04300437042000320441043504450420003f043e043b04380441043e043204$$ENDHEX$$
// $$HEX43$$43044104420430043d043e04320438043c042000420435043a0443044904380439042000440438043b044c0442044004200034043b044f0420003f043e043a0430043704300420003f043e043b04380441043e043204$$ENDHEX$$
string ls_new, ls_filter

ls_new = mid (this.text, pos (this.text, '&&') + 2)

if ls_new <> '%' then 
	is_policy_filter = ls_new
else
	is_policy_filter = ''
end if

ls_filter = of_dwlist_filter_define ()

dw_list.setfilter (ls_filter)	
	
dw_list.Filter ()
dw_list.Sort ()
of_show_rowcount ()

end event

type cb_sellers_report_auto from commandbutton within w_middleman_commission_b2b
integer x = 4498
integer y = 844
integer width = 951
integer height = 96
integer taborder = 260
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
string pointer = "HyperLink!"
string text = "$$HEX8$$1f0440043e0434043004320446044b04$$ENDHEX$$"
end type

event clicked;// SYBASE-14625  $$HEX55$$1004320442043e043c043004420438044704350441043a0430044f042000330435043d04350440043004460438044f0420003e0442044704350442043e04320420003f043e04200048044204300442043d044b043c0420003f0440043e04340430043204460430043c0420002000$$ENDHEX$$2024-11-05  ABogachenkov
// SYBASE-15913  2025-01-27  ABogachenkov  $$HEX16$$12044b0437043e04320420003f0440043e04460435043404430440044b042000$$ENDHEX$$usp_sellers_generate_report_a $$HEX6$$470435044004350437042000$$ENDHEX$$sqlca
pointer oldpointer
long    ll_rc, ll_spid=0
string  ls_err_text, ls_text_from_proc

ll_rc = MessageBox ("$$HEX32$$1004320442043e043c043004420438044704350441043a0430044f042000330435043d04350440043004460438044f0420003e0442044704510442043e043204$$ENDHEX$$", "$$HEX61$$170430043f04430441043a0420003f0440043e044604350441044104300420003004320442043e043c043004420438044704350441043a043e0439042000330435043d0435044004300446043804380420003e0442044704510442043e04320420003f043e0420001f0440043e04340430043204460430043c04$$ENDHEX$$. $$HEX6$$1d0430044704300442044c04$$ENDHEX$$?", Question!, YesNo!, 2)
if ll_rc = 2 then return 0

oldpointer = SetPointer (HourGlass!)

sqlca.AutoCommit = TRUE

ll_rc = sqlca.usp_sellers_generate_report_a (ll_spid)

if SQLCA.sqlcode = 0 then
	ls_err_text = ""
else
	ls_err_text = SQLCA.sqlerrtext 
end if

sqlca.AutoCommit = FALSE

SetPointer (oldpointer)
if ls_err_text = "" then
	ls_text_from_proc = "$$HEX14$$1a043e043404200032043e0437043204400430044204300420002000$$ENDHEX$$= " + string (ll_rc) + &
	                "~r~n$$HEX55$$1004320442043e043c043004420438044704350441043a0430044f042000330435043d04350440043004460438044f0420003e0442044704510442043e04320420003f043e0420001f0440043e04340430043204460430043c04200037043004320435044004480435043d043004$$ENDHEX$$.~r~n$$HEX40$$20043504370443043b044c044204300442044b0420004004300431043e0442044b042000320420003f0440043e0442043e043a043e043b0435042000380420003d04300420003f043e04470442043504$$ENDHEX$$."
	MessageBox ("$$HEX32$$1004320442043e043c043004420438044704350441043a0430044f042000330435043d04350440043004460438044f0420003e0442044704510442043e043204$$ENDHEX$$", ls_text_from_proc, Exclamation!) 
else
	MessageBox ("Stored Procedure Error!", "$$HEX14$$1a043e043404200032043e0437043204400430044204300420002000$$ENDHEX$$= " + string (ll_rc) + "~r~n$$HEX27$$1e044804380431043a043004200032044b043f043e043b043d0435043d0438044f0420003f0440043e04460435043404430440044b04$$ENDHEX$$! ~r~n" + ls_err_text, StopSign!) 
end if

//DECLARE usp_sellers_generate_report_a PROCEDURE FOR @rc = dbo.usp_sellers_generate_report_a @spid = 0 ;
//
//li_RC = MessageBox ( "$$HEX32$$1004320442043e043c043004420438044704350441043a0430044f042000330435043d04350440043004460438044f0420003e0442044704510442043e043204$$ENDHEX$$", "$$HEX61$$170430043f04430441043a0420003f0440043e044604350441044104300420003004320442043e043c043004420438044704350441043a043e0439042000330435043d0435044004300446043804380420003e0442044704510442043e04320420003f043e0420001f0440043e04340430043204460430043c04$$ENDHEX$$. $$HEX6$$1d0430044704300442044c04$$ENDHEX$$?", Question!, YesNo!, 2)
//if li_RC = 2 then return 0
//
//sqlca.AutoCommit = TRUE
//
//oldpointer = SetPointer (HourGlass!)
//
//EXECUTE usp_sellers_generate_report_a;
//
//if SQLCA.sqlcode = 0 then
//	ls_err_text = ""
//else
//	ls_err_text = SQLCA.sqlerrtext 
//end if
//FETCH usp_sellers_generate_report_a INTO :li_RC;
// 
//CLOSE usp_sellers_generate_report_a;
//
//sqlca.AutoCommit = FALSE
//
//SetPointer (oldpointer)
//if ls_err_text = "" then
//	ls_text_from_proc = "$$HEX14$$1a043e043404200032043e0437043204400430044204300420002000$$ENDHEX$$= " + string (li_RC) + &
//	                "~r~n$$HEX55$$1004320442043e043c043004420438044704350441043a0430044f042000330435043d04350440043004460438044f0420003e0442044704510442043e04320420003f043e0420001f0440043e04340430043204460430043c04200037043004320435044004480435043d043004$$ENDHEX$$.~r~n$$HEX40$$20043504370443043b044c044204300442044b0420004004300431043e0442044b042000320420003f0440043e0442043e043a043e043b0435042000380420003d04300420003f043e04470442043504$$ENDHEX$$."
//	MessageBox ("$$HEX32$$1004320442043e043c043004420438044704350441043a0430044f042000330435043d04350440043004460438044f0420003e0442044704510442043e043204$$ENDHEX$$", ls_text_from_proc, Exclamation!) 
//else
//	MessageBox ("Stored Procedure Error!", "$$HEX14$$1a043e043404200032043e0437043204400430044204300420002000$$ENDHEX$$= " + string(li_RC) + "~r~n$$HEX27$$1e044804380431043a043004200032044b043f043e043b043d0435043d0438044f0420003f0440043e04460435043404430440044b04$$ENDHEX$$! ~r~n" + ls_err_text, StopSign!) 
//end if

//PREPARE SQLSA FROM "execute @rc = myproc @parm1=?, @parm2=? OUTPUT ";
//DECLARE my_proc DYNAMIC PROCEDURE FOR SQLSA ; 
//EXECUTE DYNAMIC my_proc USING :var1, :var2 ; 
////fetch result set. . . 
////fetch return value and output parameter
//FETCH my_proc INTO : ReturnVal, :var2; 
//CLOSE my_proc ;
//

end event

type cb_sellers_comm_auto from commandbutton within w_middleman_commission_b2b
integer x = 4498
integer y = 304
integer width = 951
integer height = 96
integer taborder = 230
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
string pointer = "HyperLink!"
string text = "$$HEX8$$1f0440043e0434043004320446044b04$$ENDHEX$$"
end type

event clicked;// SYBASE-14625  $$HEX30$$1004320442043e043c043004420438044704350441043a043804390420003f044004380451043c0420003a043e043c04380441044104380439042000$$ENDHEX$$($$HEX35$$41043c0435043d0430042000410442043004420443044104300420001a0412042000410420001d043e0432044b04390420003d04300420001f04400438043d044f0442043e04$$ENDHEX$$) $$HEX22$$3f043e04200048044204300442043d044b043c0420003f0440043e04340430043204460430043c0420002000$$ENDHEX$$2024-10-29  ABogachenkov
pointer oldpointer 
int	  li_RC
long    ll_rc, ll_pos, ll_preview = 0
string  ls_sql, ls_result='', ls_logid

ls_result = space (1024)

li_RC = MessageBox ("$$HEX29$$1004320442043e043c043004420438044704350441043a043804390420003f044004380451043c0420003a043e043c0438044104410438043904$$ENDHEX$$", "$$HEX60$$170430043f04430441043a0420003f0440043e044604350441044104300420003004320442043e043c043004420438044704350441043a043e0433043e0420003f044004380451043c04300420003a043e043c043804410441043804390420003f043e0420003f0440043e04340430043204460430043c04$$ENDHEX$$. $$HEX6$$1d0430044704300442044c04$$ENDHEX$$?", Question!, YesNo!, 2)
if li_RC = 2 then return 0

oldpointer = SetPointer(HourGlass!)

sqlca.AutoCommit = TRUE

ll_rc = sqlca.usp_sellers_commission_accept (ll_preview, ls_result)

if sqlca.sqlcode <> 0 then
	ls_result = sqlca.sqlerrtext
	ll_rc = -1
else
	if ll_rc <> 0 then ll_rc = -1   // $$HEX6$$3e044804380431043a043004$$ENDHEX$$
	ll_pos = pos (ls_result, '#')
	if ll_pos > 0 then
		ls_logid = mid (ls_result, ll_pos +1)	// id $$HEX17$$370430043f043804410438042000320420004204300431043b043804460435042000$$ENDHEX$$commission_accept_log, $$HEX16$$3d0430042000320441044f043a0438043904200041043b044304470430043904$$ENDHEX$$
		ls_result = left (ls_result, ll_pos -1)
	end if
end if

sqlca.AutoCommit = FALSE

SetPointer (oldpointer)

if ll_rc < 0 then
	MessageBox ("$$HEX29$$1004320442043e043c043004420438044704350441043a043804390420003f044004380451043c0420003a043e043c0438044104410438043904$$ENDHEX$$", "$$HEX28$$1e044804380431043a043004200032044b043f043e043b043d0435043d0438044f0420003f0440043e04460435043404430440044b042000$$ENDHEX$$usp_sellers_commission_accept: ~r~n" + &
	             ls_result, StopSign!) 
else
	ls_result = "$$HEX19$$1e0431044004300431043e04420430043d043e0420003a043e043c0438044104410438043904$$ENDHEX$$: " + nvl (ls_result, '?')
	MessageBox ("$$HEX29$$1004320442043e043c043004420438044704350441043a043804390420003f044004380451043c0420003a043e043c0438044104410438043904$$ENDHEX$$", "$$HEX61$$1f0440043e04460435044104410420003004320442043e043c043004420438044704350441043a043e0433043e0420003f044004380451043c04300420003a043e043c043804410441043804390420003f043e0420003f0440043e04340430043204460430043c04200037043004320435044004480435043d04$$ENDHEX$$. "+ ls_result, Exclamation!) 
end if

//DECLARE usp_sellers_commission_accept PROCEDURE FOR dbo.usp_sellers_commission_accept @preview = :li_preview USING sqlca;
//sqlca.AutoCommit = TRUE
//EXECUTE usp_sellers_commission_accept;
//sqlca.AutoCommit = FALSE
//
//if SQLCA.sqlcode = -1 then
//	MessageBox ("$$HEX29$$1004320442043e043c043004420438044704350441043a043804390420003f044004380451043c0420003a043e043c0438044104410438043904$$ENDHEX$$", "$$HEX28$$1e044804380431043a043004200032044b043f043e043b043d0435043d0438044f0420003f0440043e04460435043404430440044b042000$$ENDHEX$$usp_sellers_commission_accept: ~r~n" + &
//	             SQLCA.sqlerrtext, StopSign!) 
//else
//	MessageBox ("$$HEX29$$1004320442043e043c043004420438044704350441043a043804390420003f044004380451043c0420003a043e043c0438044104410438043904$$ENDHEX$$", "$$HEX61$$1f0440043e04460435044104410420003004320442043e043c043004420438044704350441043a043e0433043e0420003f044004380451043c04300420003a043e043c043804410441043804390420003f043e0420003f0440043e04340430043204460430043c04200037043004320435044004480435043d04$$ENDHEX$$.", Exclamation!) 
//end if
//
end event

type st_2 from statictext within w_middleman_commission_b2b
integer x = 4576
integer y = 36
integer width = 800
integer height = 128
integer textsize = -10
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 134217857
long backcolor = 67108864
string text = "$$HEX29$$1004320442043e043c043004420438044704350441043a043804390420003f044004380435043c0420003a043e043c0438044104410438043904$$ENDHEX$$"
alignment alignment = center!
boolean focusrectangle = false
end type

type cbx_ignore_original from checkbox within w_middleman_commission_b2b
integer x = 2853
integer y = 184
integer width = 731
integer height = 64
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 8388608
long backcolor = 67108864
string text = "$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$"
boolean checked = true
end type

type cb_report_auto_cons from commandbutton within w_middleman_commission_b2b
integer x = 4498
integer y = 724
integer width = 951
integer height = 96
integer taborder = 250
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
string pointer = "HyperLink!"
string text = "$$HEX12$$1a043e043d04410443043b044c04420430043d0442044b04$$ENDHEX$$"
end type

event clicked;//DECLARE mis_update PROCEDURE FOR dbo.mis_update_file_name	@column = :column, @ag_id = :ln_ag_id ,@docpath=:docpath USING sqlca;
//DECLARE deptproc PROCEDURE FOR    @rc = dbo.deptroster    @deptno = :lDeptno,    @totsal = 0 output,    @avgsal = 0 outputUSING SQLCA;

pointer oldpointer // Declares a pointer variable
integer	li_RC, li_preview
string		ls_err_text, ls_text_from_proc
li_preview = 0

DECLARE usp_generate_report_auto PROCEDURE FOR @rc = dbo.usp_generate_report_auto @agent_role_id = 3, @spid = 0 USING sqlca;

li_RC = MessageBox ( "$$HEX32$$1004320442043e043c043004420438044704350441043a0430044f042000330435043d04350440043004460438044f0420003e0442044704510442043e043204$$ENDHEX$$", "$$HEX65$$170430043f04430441043a0420003f0440043e044604350441044104300420003004320442043e043c043004420438044704350441043a043e0439042000330435043d0435044004300446043804380420003e0442044704510442043e04320420003f043e0420001a043e043d04410443043b044c04420430043d04420430043c04$$ENDHEX$$. $$HEX6$$1d04300447043d0451043c04$$ENDHEX$$?", Question!, OKCancel!, 2 )
if li_RC = 2 then return 0

oldpointer = SetPointer(HourGlass!)

sqlca.AutoCommit = TRUE
EXECUTE usp_generate_report_auto;

//$$HEX36$$1f0440043e04460435043404430440043004200034043e043b0436043d04300420003204350440043d04430442044c0420003e0434043d04430420004104420440043e043a044304$$ENDHEX$$: select err_text = "$$HEX42$$1004320442043e043c043004420438044704350441043a0430044f042000330435043d04350440043004460438044f0420003e0442044704510442043e043204200037043004320435044004480435043d043004$$ENDHEX$$. $$HEX29$$20043504370443043b044c044204300442044b0420004004300431043e0442044b042000320420003f0440043e0442043e043a043e043b043504$$ENDHEX$$."
//$$HEX29$$1f043e0442043e043c0443042000460438043a043b0420003d0430043c0420003f043e043a04300420003d04350420003d044304360435043d04$$ENDHEX$$!
// Loop through all rows in the first result set.

//DO WHILE SQLCA.sqlcode = 0
//	// Fetch the next row from the first result set.    
//	FETCH usp_generate_report_auto INTO :ls_text_from_proc;
//LOOP
//
//if SQLCA.sqlcode = 0 then// Issue an error message since it failed.   
//	ls_err_text = ""
//else
//	ls_err_text = SQLCA.sqlerrtext 
//end if

// Issue an extra FETCH to get the Return Value and Output Parameters.    
//FETCH usp_generate_report_auto INTO :li_RC;

if SQLCA.sqlcode = 0 then// Issue an error message since it failed.   
	ls_err_text = ""
else
	ls_err_text = SQLCA.sqlerrtext 
end if

CLOSE usp_generate_report_auto;

sqlca.AutoCommit = FALSE
// Performs some long activity

SetPointer(oldpointer)
if ls_err_text = "" then// Issue an error message since it failed.   
	ls_text_from_proc = "$$HEX14$$1a043e043404200032043e0437043204400430044204300420002000$$ENDHEX$$= " + string(li_RC) + "~r~n$$HEX42$$1004320442043e043c043004420438044704350441043a0430044f042000330435043d04350440043004460438044f0420003e0442044704510442043e043204200037043004320435044004480435043d043004$$ENDHEX$$.~r~n$$HEX29$$20043504370443043b044c044204300442044b0420004004300431043e0442044b042000320420003f0440043e0442043e043a043e043b043504$$ENDHEX$$."
	MessageBox("Stored Procedure Finish!", ls_text_from_proc, Exclamation!) 
else
	MessageBox("Stored Procedure Error!", "$$HEX14$$1a043e043404200032043e0437043204400430044204300420002000$$ENDHEX$$= " + string(li_RC) + "~r~n$$HEX27$$1e044804380431043a043004200032044b043f043e043b043d0435043d0438044f0420003f0440043e04460435043404430440044b04$$ENDHEX$$! ~r~n" + ls_err_text, StopSign!) 
end if

end event

type st_1 from statictext within w_middleman_commission_b2b
integer x = 4498
integer y = 460
integer width = 951
integer height = 128
integer textsize = -10
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 134217857
long backcolor = 67108864
string text = "$$HEX32$$1004320442043e043c043004420438044704350441043a0430044f042000330435043d04350440043004460438044f0420003e0442044704510442043e043204$$ENDHEX$$"
alignment alignment = center!
boolean focusrectangle = false
end type

type cb_report_auto_agent from commandbutton within w_middleman_commission_b2b
integer x = 4498
integer y = 604
integer width = 951
integer height = 96
integer taborder = 240
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
string pointer = "HyperLink!"
string text = "$$HEX6$$1004330435043d0442044b04$$ENDHEX$$"
end type

event clicked;//DECLARE mis_update PROCEDURE FOR dbo.mis_update_file_name	@column = :column, @ag_id = :ln_ag_id ,@docpath=:docpath USING sqlca;

pointer oldpointer // Declares a pointer variable
integer	li_RC, li_preview
string		ls_err_text, ls_text_from_proc
li_preview = 0

DECLARE usp_generate_report_auto PROCEDURE FOR @rc = dbo.usp_generate_report_auto @agent_role_id = 0, @spid = 0 USING sqlca;

li_RC = MessageBox ( "$$HEX32$$1004320442043e043c043004420438044704350441043a0430044f042000330435043d04350440043004460438044f0420003e0442044704510442043e043204$$ENDHEX$$", "$$HEX59$$170430043f04430441043a0420003f0440043e044604350441044104300420003004320442043e043c043004420438044704350441043a043e0439042000330435043d0435044004300446043804380420003e0442044704510442043e04320420003f043e0420001004330435043d04420430043c04$$ENDHEX$$. $$HEX6$$1d04300447043d0451043c04$$ENDHEX$$?", Question!, OKCancel!, 2 )
if li_RC = 2 then return 0

oldpointer = SetPointer(HourGlass!)

sqlca.AutoCommit = TRUE
EXECUTE usp_generate_report_auto;

//$$HEX36$$1f0440043e04460435043404430440043004200034043e043b0436043d04300420003204350440043d04430442044c0420003e0434043d04430420004104420440043e043a044304$$ENDHEX$$: select err_text = "$$HEX42$$1004320442043e043c043004420438044704350441043a0430044f042000330435043d04350440043004460438044f0420003e0442044704510442043e043204200037043004320435044004480435043d043004$$ENDHEX$$. $$HEX29$$20043504370443043b044c044204300442044b0420004004300431043e0442044b042000320420003f0440043e0442043e043a043e043b043504$$ENDHEX$$."
//$$HEX29$$1f043e0442043e043c0443042000460438043a043b0420003d0430043c0420003f043e043a04300420003d04350420003d044304360435043d04$$ENDHEX$$!
// Loop through all rows in the first result set.

//DO WHILE SQLCA.sqlcode = 0
//	// Fetch the next row from the first result set.    
//	FETCH usp_generate_report_auto INTO :ls_text_from_proc;
//LOOP
//
//if SQLCA.sqlcode = 0 then// Issue an error message since it failed.   
//	ls_err_text = ""
//else
//	ls_err_text = SQLCA.sqlerrtext 
//end if

// Issue an extra FETCH to get the Return Value and Output Parameters.    
//FETCH usp_generate_report_auto INTO :li_RC;

if SQLCA.sqlcode = 0 then// Issue an error message since it failed.   
	ls_err_text = ""
else
	ls_err_text = SQLCA.sqlerrtext 
end if

CLOSE usp_generate_report_auto;

sqlca.AutoCommit = FALSE
// Performs some long activity

SetPointer(oldpointer)
if ls_err_text = "" then// Issue an error message since it failed.   
	ls_text_from_proc = "$$HEX14$$1a043e043404200032043e0437043204400430044204300420002000$$ENDHEX$$= " + string(li_RC) + "~r~n$$HEX42$$1004320442043e043c043004420438044704350441043a0430044f042000330435043d04350440043004460438044f0420003e0442044704510442043e043204200037043004320435044004480435043d043004$$ENDHEX$$.~r~n$$HEX29$$20043504370443043b044c044204300442044b0420004004300431043e0442044b042000320420003f0440043e0442043e043a043e043b043504$$ENDHEX$$."
	MessageBox("Stored Procedure Finish!", ls_text_from_proc, Exclamation!) 
else
	MessageBox("Stored Procedure Error!", "$$HEX14$$1a043e043404200032043e0437043204400430044204300420002000$$ENDHEX$$= " + string(li_RC) + "~r~n$$HEX27$$1e044804380431043a043004200032044b043f043e043b043d0435043d0438044f0420003f0440043e04460435043404430440044b04$$ENDHEX$$! ~r~n" + ls_err_text, StopSign!) 
end if






end event

type cb_comm_auto from commandbutton within w_middleman_commission_b2b
integer x = 4498
integer y = 180
integer width = 951
integer height = 96
integer taborder = 220
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
string pointer = "HyperLink!"
string text = "$$HEX6$$1004330435043d0442044b04$$ENDHEX$$, $$HEX12$$3a043e043d04410443043b044c04420430043d0442044b04$$ENDHEX$$"
end type

event clicked;//DECLARE mis_update PROCEDURE FOR dbo.mis_update_file_name	@column = :column, @ag_id = :ln_ag_id ,@docpath=:docpath USING sqlca;

pointer oldpointer // Declares a pointer variable
int	li_RC, li_preview

li_preview = 0

DECLARE usp_commission_accept PROCEDURE FOR dbo.usp_commission_accept @preview = :li_preview USING sqlca;

li_RC = MessageBox ( "$$HEX29$$1004320442043e043c043004420438044704350441043a043804390420003f044004380451043c0420003a043e043c0438044104410438043904$$ENDHEX$$", "$$HEX47$$170430043f04430441043a0420003f0440043e044604350441044104300420003004320442043e043c043004420438044704350441043a043e0433043e0420003f044004380451043c04300420003a043e043c0438044104410438043904$$ENDHEX$$. $$HEX6$$1d04300447043d0451043c04$$ENDHEX$$?", Question!, OKCancel!, 2 )
if li_RC = 2 then return 0

oldpointer = SetPointer(HourGlass!)

sqlca.AutoCommit = TRUE
EXECUTE usp_commission_accept;
sqlca.AutoCommit = FALSE

if SQLCA.sqlcode = -1 then// Issue an error message since it failed.   
	MessageBox("Stored Procedure Error!", "$$HEX27$$1e044804380431043a043004200032044b043f043e043b043d0435043d0438044f0420003f0440043e04460435043404430440044b04$$ENDHEX$$! ~r~n" + SQLCA.sqlerrtext) 
else
	MessageBox("Stored Procedure Finish!", "$$HEX26$$2004300431043e044204300420003f0440043e04460435043404430440044b04200037043004320435044004480435043d043004$$ENDHEX$$! ") 
end if
// Performs some long activity
SetPointer(oldpointer)
end event

type p_11 from picture within w_middleman_commission_b2b
integer x = 4512
integer y = 2008
integer width = 73
integer height = 64
boolean enabled = false
boolean originalsize = true
string picturename = "Exit!"
boolean focusrectangle = false
end type

type p_10 from picture within w_middleman_commission_b2b
integer x = 4114
integer y = 2004
integer width = 73
integer height = 64
boolean enabled = false
boolean originalsize = true
string picturename = "Save!"
boolean focusrectangle = false
end type

type p_9 from picture within w_middleman_commission_b2b
integer x = 2619
integer y = 2008
integer width = 73
integer height = 64
boolean enabled = false
boolean originalsize = true
string picturename = "Custom038!"
boolean focusrectangle = false
end type

type p_8 from picture within w_middleman_commission_b2b
integer x = 1170
integer y = 2008
integer width = 73
integer height = 64
boolean enabled = false
boolean originalsize = true
string picturename = "GroupBox!"
boolean focusrectangle = false
end type

type p_7 from picture within w_middleman_commission_b2b
integer x = 791
integer y = 2008
integer width = 73
integer height = 64
boolean enabled = false
boolean originalsize = true
string picturename = "Custom009!"
boolean focusrectangle = false
end type

type p_6 from picture within w_middleman_commission_b2b
integer x = 425
integer y = 2008
integer width = 73
integer height = 64
boolean enabled = false
boolean originalsize = true
string picturename = "EditObject!"
boolean focusrectangle = false
end type

type p_5 from picture within w_middleman_commission_b2b
integer x = 50
integer y = 2008
integer width = 73
integer height = 64
boolean enabled = false
boolean originalsize = true
string picturename = "Custom043!"
boolean focusrectangle = false
end type

type p_4 from picture within w_middleman_commission_b2b
integer x = 3717
integer y = 876
integer width = 73
integer height = 64
boolean enabled = false
boolean originalsize = true
string picturename = "Custom008!"
boolean focusrectangle = false
end type

type p_3 from picture within w_middleman_commission_b2b
integer x = 3721
integer y = 760
integer width = 73
integer height = 64
boolean enabled = false
boolean originalsize = true
string picturename = "FullBuildTarget!"
boolean focusrectangle = false
end type

type p_2 from picture within w_middleman_commission_b2b
integer x = 3762
integer y = 168
integer width = 73
integer height = 64
boolean enabled = false
boolean originalsize = true
string picturename = "SelectAll!"
boolean focusrectangle = false
end type

type p_1 from picture within w_middleman_commission_b2b
integer x = 4105
integer y = 40
integer width = 73
integer height = 64
boolean enabled = false
boolean originalsize = true
string picturename = "Search!"
boolean focusrectangle = false
end type

type sle_mid_name from singlelineedit within w_middleman_commission_b2b
integer x = 3150
integer y = 256
integer width = 1239
integer height = 76
integer taborder = 100
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
string text = "%"
borderstyle borderstyle = stylelowered!
end type

type st_mid_name from statictext within w_middleman_commission_b2b
integer x = 2853
integer y = 268
integer width = 283
integer height = 52
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long backcolor = 67108864
string text = "$$HEX9$$1f043e0441044004350434043d0438043a04$$ENDHEX$$"
alignment alignment = right!
boolean focusrectangle = false
end type

type cb_import_act from u_cb within w_middleman_commission_b2b
integer x = 3694
integer y = 856
integer width = 690
integer height = 100
integer taborder = 110
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "      $$HEX18$$170430043304400443043704380442044c0420003804370420004404300439043b043004$$ENDHEX$$"
end type

event clicked;call super::clicked;dw_filter.event pfc_editrow()
end event

type cb_dep from u_cb within w_middleman_commission_b2b
integer x = 3703
integer y = 152
integer width = 690
integer height = 100
integer taborder = 40
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "      $$HEX13$$1f043e043404400430043704340435043b0435043d0438044f04$$ENDHEX$$"
end type

event clicked;call super::clicked;long 		ll_row, ll_count, ll_i
string 	ls_filter
datastore 	lds 


lds = create datastore
lds.dataobject = 'd_check_dep_for_sel'
dw_list.setredraw( false)


if trim(is_filter_agent)<>'' and trim(is_filter_null)<>'' then ls_filter = is_filter_agent +' and ' +is_filter_null else ls_filter = is_filter_agent  + is_filter_null

dw_list.setfilter(ls_filter)
dw_list.filter()

dw_list.setsort("if(Isnull(dep_full_name), '<$$HEX15$$3f044304410442043e043504200037043d043004470435043d0438043504$$ENDHEX$$>', dep_full_name) a" )
dw_list.sort()

if ls_filter<>'' then ls_filter = ls_filter +' and '

ls_filter = ls_filter +" (If(isNull(dep_full_name),'<$$HEX15$$3f044304410442043e043504200037043d043004470435043d0438043504$$ENDHEX$$>',dep_full_name) <> if(isNull(dep_full_name[-1]),'<$$HEX15$$3f044304410442043e043504200037043d043004470435043d0438043504$$ENDHEX$$>',dep_full_name[-1]) or GetRow () = 1 )" 
dw_list.SetFilter(ls_filter)
dw_list.filter()

ll_count = dw_list.rowcount()

if  ll_count > 0 then

	for ll_i =1 to ll_count
		ll_row = lds.insertrow(0)
		lds.object.dep_full_name[ll_row] = dw_list.object.dep_full_name[ll_i]
	next
	
	OpenWithParm(w_check_dep_for_sel, lds)
	
	if isValid(Message) then	is_filter_dep = trim(nvl(message.stringparm,''), true)

end if

ls_filter = of_dwlist_filter_define()
		
dw_list.SetFilter(ls_filter)
dw_list.filter()

dw_list.selectrow(0, false)

dw_list.setredraw(true)

end event

type cbx_full from checkbox within w_middleman_commission_b2b
integer x = 3241
integer width = 818
integer height = 96
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = "$$HEX28$$380441043a04300442044c0420003f043e0420003f043e043b043d043e043c044304200041043e0432043f043004340435043d0438044e04$$ENDHEX$$"
boolean checked = true
end type

type cbx_ignore_date from checkbox within w_middleman_commission_b2b
integer x = 2821
integer y = 864
integer width = 832
integer height = 64
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = " $$HEX29$$31043504370420003f0440043e043204350440043a04380420003404300442044b042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$"
boolean checked = true
end type

type cbx_ignore from checkbox within w_middleman_commission_b2b
integer x = 2821
integer y = 788
integer width = 731
integer height = 64
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = " $$HEX15$$31043504370420003f0440043e043204350440043a043804200030043304$$ENDHEX$$.$$HEX8$$34043e0433043e0432043e0440043004$$ENDHEX$$"
end type

type cb_report from u_cb within w_middleman_commission_b2b
integer x = 3694
integer y = 736
integer width = 690
integer height = 100
integer taborder = 50
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "    $$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$"
end type

event clicked;call super::clicked;return uf_report()		// SYBASE-17256  $$HEX1$$1204$$ENDHEX$$.$$HEX6$$270430043304300420002000$$ENDHEX$$30.06.2025   $$HEX63$$14043e04310430043204380442044c042000320430044004380430044204380432043d043e04410442044c0420003f044004380420004004430447043d043e0439042000330435043d0435044004300446043804380420003e0442044704350442043e04320420003f043e042000310440043e043a043504400430043c04$$ENDHEX$$




//	return uf_generate_report()  // $$HEX15$$370430043a043e043c043c0435043d044204380440043e04320430043b04$$ENDHEX$$, $$HEX1$$4204$$ENDHEX$$.$$HEX1$$3a04$$ENDHEX$$. $$HEX89$$3d0435043e04310445043e0434043c043e04200031044b043b043e0420003f044004350434043e044104420430043204380442044c04200032043e0437043c043e0436043d043e04410442044c042000330435043d0435044004300446043804380420003e0442044704350442043e043204200032042000460438043a043b04350420003f043e0420004004300437043d044b043c0420003304400443043f043f04380440043e0432043a0430043c042000$$ENDHEX$$SYBASE-17256  $$HEX1$$1204$$ENDHEX$$.$$HEX6$$270430043304300420002000$$ENDHEX$$30.06.2025 
//long		ll_row, ll_count, ll_res, ll_period_id, ll_first_row, ll_last_row, ll_r, ll_rowcount
//datetime	ld_date_from, ld_date_to, ld_paym_date, ld_report_date_from, ld_report_date_to
//string		ls_error, ls_evaluate, ls_value, ls_last_value, ls_name_exp, ls_name
//string		ls_com_type, ls_department_code
//datastore lds_com, lds_rep
//integer	li_com_pay_type_id
//decimal	ld_com_sum, ld_rep_sum, ld_com_id, ld_our_subj_id, ld_ag_id, ld_conper_id, ld_intermediary_id, ld_company_id
//decimal{0}	ld_rep_id, li_report_number, ld_mid_id, ld_agent_id, ld_sale_id
//boolean	lb_ignore, lb_insure_kind_single, lb_system_single, lb_mid_single, lb_company_single
//string		ls_insure_kind, ls_insure_kind_single, ls_system_single, ls_report_suffix
//string		ls_system, ls_rep_com_type, ls_rep_type, ls_rep_state,  ls_rep_system, ls_rep_currency
//string		ls_cash_flow_code, ls_basis_type_code
//integer	li_flag_official
//any 	la_rep_number, la_rep_group, la_rep_id
//long 	li_group
//string	ls_user_rep_number, ls_company_code, ls_rep_number
//long 	ll_oss_export
//integer	li_b2b
//any la_id
////Overraid
//choose case dw_list.dataobject 
//	case 'd_agent_commission_list'	
////$$HEX26$$1f0440043e043204350440044f0435043c04200034043e044104420443043f0420003d04300420003e0442044704350442044b04$$ENDHEX$$
//if gnv_app.ib_admin_role or gnv_app.ib_form_report then
//	//super::event clicked()
//else
//	MessageBox('$$HEX3$$100418042104$$ENDHEX$$2','$$HEX50$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d043004200040043504340430043a044204380440043e04320430043d043804350420003a043e043c0438044104410438043804$$ENDHEX$$')
//	return
//end if	
//case else
//	//super::event clicked()
//end choose
//if dw_list.inv_parmlinkage.of_getparmvalue("company_id", la_id) <> 1 then
//	MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX27$$1e044804380431043a04300420003e043f0440043504340435043b0435043d0438044f0420003a043e043c043f0430043d0438043804$$ENDHEX$$")
//	return 0
//end if
//ld_company_id = Dec(la_id)
//IF nvl(ld_company_id, 0)  = 0 then
//	MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX27$$1e044804380431043a04300420003e043f0440043504340435043b0435043d0438044f0420003a043e043c043f0430043d0438043804$$ENDHEX$$")
//	return 0
//end if
//
//if dw_list.ModifiedCount() > 0  or dw_list.DeletedCount() > 0 then
//	MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX20$$140430043d043d044b043504200031044b043b0438042000380437043c0435043d0435043d044b04$$ENDHEX$$.~r$$HEX27$$1d0435043e04310445043e04340438043c043e04200041043e044504400430043d04380442044c042000340430043d043d044b043504$$ENDHEX$$!")
//	return 0
//end if
//
//lb_ignore = cbx_ignore.checked
//
//if not (gnv_app.ib_admin_role   or gnv_app.ib_operator_role ) and gnv_app.ib_b2b_role then
//	li_b2b = 1
//else
//	SetNull(li_b2b)
//end if
//
//
//ll_row = dw_list.GetSelectedRow(0)
//if ll_row <= 0 then ll_row = dw_list.getrow()
//
//if ll_row <= 0 then return 0
//
//
//dw_list.inv_parmlinkage.of_setparmvalue("com_type", dw_list.GEtItemString(ll_row, "com_type"))
//dw_list.inv_parmlinkage.of_setparmvalue("rep_group", -1)
//dw_list.inv_parmlinkage.of_setparmvalue("rep_number", "")
//dw_list.inv_parmlinkage.of_setselectwindow("w_generate_report_accept", "w")
//
//ls_user_rep_number = ""
//dw_list.inv_parmlinkage.of_openselectwindow()
//
//if dw_list.inv_parmlinkage.of_getparmvalue("rep_group", la_rep_group) <> 1 then return 0
//li_group = nvl(Long(la_rep_group), -1)
//if li_group < 0 then return 0
//
//if li_group = 0 then	// $$HEX31$$34043e043104300432043b0435043d0438043504200032042000410443044904350441044204320443044e0449043804390420003e044204470435044204$$ENDHEX$$
//	if dw_list.inv_parmlinkage.of_getparmvalue("rep_id", la_rep_id) <> 1 then return 0
//	ld_rep_id = nvl(Dec(la_rep_id),  - 1)
//	if ld_rep_id <= 0 then
//		MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX15$$1e04420447043504420420003d043504200032044b043104400430043d04$$ENDHEX$$!")
//		return 0
//	end if
//	
//elseif li_group = 3 then
//	if dw_list.inv_parmlinkage.of_getparmvalue("rep_number", la_rep_number) <> 1 then return 0
//	ls_user_rep_number = nvl(string(la_rep_number), "")
//	
//end if
//
//ld_date_from = dw_filter.GetItemDatetime(1, "date_from")
//ld_date_to = dw_filter.GetItemDatetime(1, "date_to")
//
//lds_com = create datastore
//lds_com.DataObject =  dw_list.DataObject
//lds_com.SetTransObject(sqlca)
//
//												
//												
//ll_count = 0
//ll_res = 1
//SetPointer(HourGlass!)
//
//// $$HEX18$$1a043e043f0438044004430435043c042000370430043f04380441043804200032042000$$ENDHEX$$datastore
//DO WHILE (ll_row > 0)
//	if dw_list.RowsCopy(ll_row, ll_row, Primary!, lds_com, lds_com.rowcount() + 1, Primary!) <> 1 then
//		ls_error = "$$HEX48$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$"
//		GOTO ERROR_EXIT
//	end if
//	ll_row = dw_list.GetSelectedRow(ll_row)
//LOOP
//
//// $$HEX31$$1e044204310438044004300435043c04200042043e043b044c043a043e042000430442043204350440043604340435043d043d044b04350420001a041204$$ENDHEX$$
//lds_com.SetFilter("(state = 'A' or state = 'D') and IsNull(rep_id)")
//lds_com.Filter()
//ll_rowcount = lds_com.rowcount() 
//if ll_rowcount<= 0 then
//	ls_error = "$$HEX43$$1e04420441044304420441044204320443044e0442042000340430043d043d044b043504200034043b044f04200044043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043e043204$$ENDHEX$$"
//	GOTO ERROR_EXIT
//end if
////$$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 29.10.2008 $$HEX1$$3304$$ENDHEX$$. $$HEX27$$34043e043104300432043b0435043d04200041044204300442044304410420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$
//// $$HEX25$$1f043e0440044f0434043e043a04200041043e0440044204380440043e0432043a0438042000340430043d043d044b044504$$ENDHEX$$
//choose case li_group 
//	case 1		
////IF li_group = 1 then
//	lds_com.SetSort("our_subj_id A, #1 A, intermediary_id A, system A, insure_kind A, com_currency A, com_type A,ag_id A")
//	ls_evaluate = "string(our_subj_id) + ',' + string(intermediary_id) + ',' + if(system = 'MIS', 'MIS', if(system = 'AVT' and insure_kind = '$$HEX2$$13041e04$$ENDHEX$$', '$$HEX5$$1a04100421041a041e04$$ENDHEX$$', insure_kind)) + ',' + com_currency + ',' + system + ',' + com_type  + ',' + if(IsNull(ag_id), 'NULL', string(ag_id))"
//case 2 
//	lds_com.SetSort("our_subj_id A, #1 A, intermediary_id A, system A, insure_kind A, com_currency A, com_type A")
//	ls_evaluate = "string(our_subj_id) + ',' + string(intermediary_id) + ',' + com_currency + ',' + com_type "
//case 4
//	lds_com.SetSort("our_subj_id A, #1 A,intermediary_id A, system A, recep_name A, insure_kind A, com_currency A, com_type A, ag_id A")
//	ls_evaluate = "string(our_subj_id) + ',' + string(intermediary_id) + ',' + if(system = 'MIS', 'MIS', if(system = 'AVT' and insure_kind = '$$HEX2$$13041e04$$ENDHEX$$', '$$HEX5$$1a04100421041a041e04$$ENDHEX$$', insure_kind))+ ',' + if(IsNull(recep_name), 'NULL', string(recep_name)) + ',' + com_currency + ',' + system + ',' + com_type  + ',' + if(IsNull(ag_id), 'NULL', string(ag_id)) "
//case else
//	lds_com.SetSort("our_subj_id A, #1 A, intermediary_id A, system A, insure_kind A, com_currency A, com_type A")
//	ls_evaluate = "string(our_subj_id) + ',' + com_currency + ',' + com_type "
//end choose
//
////
////
////IF ls_com_type = 'A' then
////	lds_com.SetSort("#1 A, intermediary_id A, system A, insure_kind A, com_currency A, com_type A,period_id A,ag_id A")
////	ls_evaluate = "string(intermediary_id) + ',' + if(system = 'MIS', 'MIS', insure_kind) + ',' + com_currency + ',' + system + ',' + com_type  + ',' + if(IsNull(ag_id), 'NULL', string(ag_id))"
////else
////	lds_com.SetSort("#1 A, intermediary_id A, system A, insure_kind A, com_currency A, com_type A,period_id A")
////	ls_evaluate = "string(intermediary_id) + ',' + if(system = 'MIS', 'MIS', insure_kind)  + ',' + com_currency + ',' + system + ',' + com_type "
////end if
//lds_com.Sort()
//
//ls_name_exp = "#1 + ', ' + system"
//
//// $$HEX31$$14043e043104300432043b0435043d0438043504200032042000410443044904350441044204320443044e0449043804390420003e044204470435044204$$ENDHEX$$
//if li_group = 0 and ld_rep_id > 0 then
//	
//	// $$HEX30$$1f0440043e043204350440043a04300420004104420430044204430441043004200038042000420438043f04300420003e0442044704350442043004$$ENDHEX$$
//	lds_rep = CREATE datastore
//	lds_rep.DataObject = "d_ais_report_card"
//	lds_rep.SetTransObject(sqlca)
//	if lds_rep.Retrieve(ld_rep_id) <= 0 or sqlca.sqlcode <> 0 then
//		ls_error = "$$HEX27$$1e044804380431043a04300420004704420435043d0438044f042000340430043d043d044b04450420003e0442044704350442043004$$ENDHEX$$:~r" + sqlca.sqlerrtext
//		destroy lds_rep
//		GOTO ERROR_EXIT
//	end if
//	
//	ls_rep_com_type = lds_rep.GetItemString(1, "rep_com_type")
//	ls_rep_type = lds_rep.GetItemString(1, "rep_type")
//	ls_rep_state = lds_rep.GetItemString(1, "rep_state")
//	ls_rep_system  = lds_rep.GetItemString(1, "system")
//	ls_rep_currency = lds_rep.GetItemString(1, "currency")
//	li_flag_official = nvl(lds_rep.GetItemDecimal(1, "flag_official"), 0)
//	ld_report_date_from = lds_rep.GetItemDateTime(1, "date_from")
//	ld_report_date_to = lds_rep.GetItemDateTime(1, "date_to")
//	ld_our_subj_id = 	nvl(lds_rep.GetItemDecimal(1, "our_subj_id"), 1)
//	destroy lds_rep
//	
//	if ls_rep_state <> 'N'  then
//		ls_error = '$$HEX55$$20043004370440043504480435043d043e04200034043e043104300432043b044f0442044c042000370430043f04380441043804200042043e043b044c043a043e042000320420003e0442044704350442044b04200041043e0420004104420430044204430441043e043c042000$$ENDHEX$$"$$HEX5$$1d043e0432044b043904$$ENDHEX$$"'
//		GOTO ERROR_EXIT
//	end if	
//	
//	if ld_company_id > 0 and ld_our_subj_id <> ld_company_id and ls_rep_type <> 'B' then
//		ls_error = "$$HEX54$$1d04350432043e0437043c043e0436043d043e04200034043e043104300432043b044f0442044c042000370430043f043804410438042000320420003e04420447043504420420003f043e04200034044004430433043e04390420003a043e043c043f0430043d0438043804$$ENDHEX$$"
//		GOTO ERROR_EXIT
//	end if
//	
//	if ls_rep_com_type <> 'C'  then
//		ls_error = "$$HEX63$$1d04350432043e0437043c043e0436043d043e04200034043e043104300432043b044f0442044c042000370430043f043804410438042000320420003e04420447043504420420003f043e04200034043e043f043e043b043d043804420435043b044c043d043e04390420003c043e044204380432043004460438043804$$ENDHEX$$"
//		GOTO ERROR_EXIT
//	end if
//	
//	ll_count = 0
//	// $$HEX10$$14043e043104300432043b0435043d0438043504$$ENDHEX$$
//	FOR ll_row = 1 to lds_com.rowcount()
//		ld_com_sum = lds_com.GetItemDecimal(ll_row, "upd_com_sum")
//		ld_com_id = lds_com.GetItemDecimal(ll_row, "com_id")
//		ls_system = lds_com.GetItemString(ll_row, "system")
//		ld_paym_date = lds_com.GetItemDatetime(ll_row, "payment_date")
//		ld_company_id = lds_com.GetItemDecimal(ll_row, "our_subj_id") 
//		ls_name = lds_com.Describe('Evaluate("' + ls_name_exp + '", ' + string(ll_last_row) + ')') + "~r"
//		
//		if ld_our_subj_id <> ld_company_id then
//			if MessageBox("$$HEX18$$14043e043104300432043b0435043d04380435042000320420003e044204470435044204$$ENDHEX$$",  ls_name + "$$HEX41$$240438043b04380430043b0420001a041204200020003d043504200041043e0432043f0430043404300435044204200041042000440438043b04380430043b043e043c0420003e0442044704350442043004$$ENDHEX$$.~r" + & 
//								"$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?", Question!, YesNo!) <> 1 then
//				GOTO ERROR_EXIT
//			end if
//			//CONTINUE
//		end if
//		
//		if ls_rep_type <> lds_com.GetItemString(ll_row, "com_type") then
//			if MessageBox("$$HEX18$$14043e043104300432043b0435043d04380435042000320420003e044204470435044204$$ENDHEX$$",  ls_name + "$$HEX42$$220438043f0420003f043e0441044004350434043d0438043a04300420003d043504200041043e0432043f0430043404300435044204200041042000420438043f043e043c0420003e0442044704350442043004$$ENDHEX$$.~r" + & 
//								"$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?", Question!, YesNo!) <> 1 then
//				GOTO ERROR_EXIT
//			end if
////			CONTINUE
//		end if
//		
//		if ls_rep_currency <> lds_com.GetItemString(ll_row, "com_currency") then
//			if MessageBox("$$HEX18$$14043e043104300432043b0435043d04380435042000320420003e044204470435044204$$ENDHEX$$",  ls_name + "$$HEX51$$120430043b044e0442043004200032043e0437043d0430043304400430043604340435043d0438044f0420003d043504200041043e0432043f0430043404300435044204200041042000320430043b044e0442043e04390420003e0442044704350442043004$$ENDHEX$$.~r" + & 
//								"$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?", Question!, YesNo!) <> 1 then
//				GOTO ERROR_EXIT
//			end if
//			CONTINUE
//		end if
//		
//		if li_flag_official <> nvl(lds_com.GetItemDecimal(ll_row, "mode"), 0) and ls_rep_type <> 'S'  then
//			if MessageBox("$$HEX18$$14043e043104300432043b0435043d04380435042000320420003e044204470435044204$$ENDHEX$$",  ls_name + "$$HEX50$$21044204300442044304410420003f043e0441044004350434043d0438043a04300420003d043504200041043e0432043f0430043404300435044204200041043e0420004104420430044204430441043e043c0420003e04420447043504420430042000$$ENDHEX$$($$HEX4$$3e04440438044604$$ENDHEX$$./$$HEX6$$3d0435043e04440438044604$$ENDHEX$$.) .~r" + & 
//								"$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?", Question!, YesNo!) <> 1 then
//				GOTO ERROR_EXIT
//			end if
//			CONTINUE
//		end if
//		
//		update ais_commission set c.rep_id = :ld_rep_id 
//		FROM ais_commission c
//		WHERE c.com_id  = :ld_com_id
//		  and c.our_subj_id in ( :ld_our_subj_id, :ld_company_id)
//		  and c.com_currency = :ls_rep_currency
//		  and (c.com_type = 'S' or IsNull(c.flag_official, 0) = :li_flag_official)
//		  and c.rep_id is null and c.state in ('A', 'D')
//		using sqlca;
//		if sqlca.sqlcode <> 0  then
//			ls_error = ls_name + "$$HEX25$$1e044804380431043a043004200034043e043104300432043b0435043d0438044f042000320420003e044204470435044204$$ENDHEX$$:~r" + sqlca.sqlerrtext
//			GOTO ERROR_EXIT
//		end if
//		
//		if sqlca.sqlnrows > 0 then
//		
//			if not IsNull(ld_paym_date) and ld_paym_date < ld_report_date_from then ld_report_date_from = ld_paym_date
//			if not IsNull(ld_paym_date) and ld_paym_date > ld_report_date_to then ld_report_date_to = ld_paym_date
//			update ais_report 
//			set rep_sum = IsNull(rep_sum, 0) + IsNull(:ld_com_sum, 0),
//				 date_from = :ld_report_date_from,
//				 date_to = :ld_report_date_to,
//				 system = case when :ls_system <> system then '%' else system end,
//				 department_code = case when :ls_system <> system then NULL else department_code end,
//				 export_status = case when :ls_system = 'AVT' then 1 else export_status end
//			WHERE rep_id = :ld_rep_id 
//			using sqlca;
//			if sqlca.sqlcode <> 0  then
//				ls_error = ls_name + "$$HEX42$$1e044804380431043a043004200041043e044504400430043d0435043d0438044f0420003e044204470435044204300420003f0440043804200034043e043104300432043b0435043d043804380420001a041204$$ENDHEX$$:~r" + sqlca.sqlerrtext
//				GOTO ERROR_EXIT
//			end if
//			
//		end if
//		
//		sqlca.of_commit()
//		ll_count = ll_count + 1
//	NEXT
//	destroy lds_com
//	
//	MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX23$$14043e043104300432043b0435043d043e042000320420003e04420447043504420420004104420440043e043a04$$ENDHEX$$: " + string(ll_count))
//	if ll_count > 0 then dw_list.post event pfc_retrieve()
//
//	return 0
//end if
//
//// $$HEX29$$2104420440043e043a043004200034043b044f0420003304400443043f043f04380440043e0432043a0438042000340430043d043d044b044504$$ENDHEX$$
//ls_last_value = lds_com.Describe('Evaluate("' + ls_evaluate + '", 1)')
//
//ls_name_exp = "#1 + ', ' + system"
//
//ld_rep_sum = 0
//ld_report_date_from = datetime(today())
//ld_report_date_to =datetime(Date('1900-01-01'))
//
//ll_first_row = 1
//ll_last_row = 1
//ll_count = 0
//ll_row = 1
//
//ls_com_type = lds_com.GetItemString(1, "com_type")
//
//lb_insure_kind_single = TRUE
//lb_system_single = TRUE
//lb_mid_single = TRUE
//lb_company_single = TRUE
//ls_insure_kind_single = lds_com.GetItemString(1, "insure_kind")
//ls_system_single  = lds_com.GetItemString(1, "system")
//if ls_insure_kind_single = '$$HEX2$$13041e04$$ENDHEX$$' and ls_system_single = 'AVT' then ls_insure_kind_single = '$$HEX5$$1a04100421041a041e04$$ENDHEX$$'
//ld_mid_id = lds_com.GetItemDecimal(1, "intermediary_id")
//ld_company_id = lds_com.GetItemDecimal(1, "our_subj_id")
//
//
//// $$HEX23$$1e0441043d043e0432043d043e0439042000460438043a043b0420003e0431044004300431043e0442043a043804$$ENDHEX$$
//ll_first_row = 1
//DO WHILE(ll_first_row > 0 and ll_first_row <= ll_rowcount) 
//	
//	ll_last_row = ll_first_row
//	ls_last_value = lds_com.Describe('Evaluate("' + ls_evaluate + '", ' + string(ll_first_row) + ')')
//	
//	// $$HEX24$$1e043f0440043504340435043b044f0435043c0420003d04300431043e0440042000370430043f043804410435043904$$ENDHEX$$, $$HEX21$$320445043e0434044f044904380445042000320420003e04340438043d0420003e044204470435044204$$ENDHEX$$
//	DO WHILE TRUE
//		ls_value = lds_com.Describe('Evaluate("' + ls_evaluate + '", ' + string(ll_last_row) + ')')
//		if ls_value <> ls_last_value then
//			ll_last_row = ll_last_row - 1
//			EXIT
//		elseif ll_last_row = ll_rowcount then
//			EXIT
//		else
//			ll_last_row = ll_last_row + 1
//		end if
//	LOOP
//	
//	// $$HEX18$$140430043d043d044b043504200034043b044f0420003e04420447043504420430042000$$ENDHEX$$($$HEX5$$410443043c043c043004$$ENDHEX$$, $$HEX4$$3404300442044b04$$ENDHEX$$, $$HEX11$$410438044104420435043c044b042000380420004204$$ENDHEX$$.$$HEX1$$3404$$ENDHEX$$.)
//	ld_rep_sum = 0
//	ld_report_date_from = datetime(today())
//	ld_report_date_to =datetime(Date('1900-01-01'))
//		
//	lb_insure_kind_single = TRUE
//	lb_system_single =  TRUE
//	lb_mid_single =  TRUE
//	lb_company_single = TRUE
//	ls_insure_kind_single = lds_com.GetItemString(ll_first_row, "insure_kind")
//	ls_system_single  = lds_com.GetItemString(ll_first_row, "system")
//	if ls_insure_kind_single = '$$HEX2$$13041e04$$ENDHEX$$' and ls_system_single = 'AVT' then ls_insure_kind_single = '$$HEX5$$1a04100421041a041e04$$ENDHEX$$'
//	if  ls_system_single = 'MIS' then ls_insure_kind_single = 'MIS'
//	ld_mid_id = lds_com.GetItemDecimal(ll_first_row, "intermediary_id")
//	ld_company_id = lds_com.GetItemDecimal(ll_first_row, "our_subj_id")
//	ll_oss_export = 0
//
//	
//	FOR ll_row = ll_first_row to ll_last_row
//		
//		ld_paym_date = lds_com.GetItemDatetime(ll_row, "payment_date")
//		ld_com_sum = lds_com.GEtItemDecimal(ll_row, "upd_com_sum")
//		ls_insure_kind = lds_com.GetItemString(ll_row, "insure_kind")
//		if ls_insure_kind = '$$HEX2$$13041e04$$ENDHEX$$' and lds_com.GetItemString(ll_row, "system") = 'AVT' then ls_insure_kind = '$$HEX5$$1a04100421041a041e04$$ENDHEX$$'
//		if  lds_com.GetItemString(ll_row, "system")  = 'MIS' then ls_insure_kind = 'MIS'
//		
//		lb_insure_kind_single = (lb_insure_kind_single and (ls_insure_kind_single = ls_insure_kind))
//		lb_system_single =  (lb_system_single and (ls_system_single  = lds_com.GetItemString(ll_row, "system")))
//		lb_mid_single = (lb_mid_single and (ld_mid_id = lds_com.GetItemDecimal(ll_row, "intermediary_id")))
//		lb_company_single = (lb_company_single and (ld_company_id = lds_com.GetItemDecimal(ll_row, "our_subj_id")))
//		if 'AVT' = lds_com.GetItemString(ll_row, "system") then ll_oss_export = ll_oss_export + 1
//		
//		if not IsNull(ld_paym_date) and ld_paym_date < ld_report_date_from then ld_report_date_from = ld_paym_date
//		if not IsNull(ld_paym_date) and ld_paym_date > ld_report_date_to then ld_report_date_to = ld_paym_date
//		ld_rep_sum = ld_rep_sum + nvl(ld_com_sum, 0)
//		
//	NEXT
//	
//	// $$HEX28$$140430043d043d044b04350420003804370420003f043e0441043b04350434043d043504390420003a043e043c0438044104410438043804$$ENDHEX$$
//	ld_com_id = lds_com.GetItemDecimal(ll_last_row, "com_id")
//	ls_com_type = lds_com.GetItemString(ll_last_row, "com_type")
//	ld_conper_id = lds_com.GetItemDecimal(ll_last_row, "conper_id")
//	ld_intermediary_id= lds_com.GetItemDecimal(ll_last_row, "intermediary_id")
//	ld_company_id = lds_com.GetItemDecimal(ll_last_row, "our_subj_id")
//	ls_name = lds_com.Describe('Evaluate("' + ls_name_exp + '", ' + string(ll_last_row) + ')') + "~r"
//	IF ls_com_type = 'A' or ls_com_type = 'B' then
//		ld_ag_id = lds_com.GetItemDecimal(ll_last_row, "ag_id")
//	else
//		SETNULL(ld_ag_id)
//	end if
//	li_flag_official = nvl(lds_com.GetItemDecimal(ll_last_row, "mode"), 0)
//
//	// $$HEX51$$1804490435043c0420003d043504370430043a0440044b0442044b043904200020003f043504400438043e043404200037043004340430043d043d043e0433043e042000420438043f04300420003f043e0420003a043e043c043f0430043d04380438042000$$ENDHEX$$ld_company_id
//	ll_period_id = 0
//	select max(period_id) into :ll_period_id 
//	from period_journal
//	where period_type = :ls_com_type
//	  and period_state_id <> 5 and our_subj_id = :ld_company_id
//	using sqlca;
//	if sqlca.sqlcode <> 0 or nvl(ll_period_id, 0) <= 0 then
//		ls_error = ls_name + "$$HEX35$$1d04350420003d0430043904340435043d0420003e0442043a0440044b0442044b04390420004004300441044704350442043d044b04390420003f043504400438043e043404$$ENDHEX$$.~r" +sqlca.sqlerrtext
//		GOTO ERROR_EXIT
//	end if	
//	
//	// $$HEX43$$1e043f0440043504340435043b044f0435043c0420003e043a043e043d04470430043d04380435042000320420003d04300438043c0435043d043e04320430043d043804380420003e04420447043504420430042000$$ENDHEX$$( $$HEX49$$350441043b04380420003a043e043c0438044104410438043804200041043e043104400430043d044b0420003f043e0420003e0434043d043e043c044304200032043804340443042000410442044004300445043e04320430043d0438044f042000$$ENDHEX$$- lb_insure_kind_single = TRUE
//	ls_report_suffix = ''
//	IF li_group = 1 or lb_insure_kind_single then
//		SELECT ik.department_code, ik.report_suffix into :ls_department_code, :ls_report_suffix
//		FROM ais_insure_kind ik 
//		where ik.insure_kind = :ls_insure_kind_single
//		using sqlca;
//	elseif lb_system_single and ls_system_single = 'AVT' then
//		ls_department_code = 'LAV00000'
//	elseif lb_system_single and ls_system_single = 'MIS' then
//		ls_department_code = 'LMI00000'
//	else
//		ls_department_code = '%'
//	end if
//	ls_department_code  = nvl(ls_department_code , '%')
//	ls_report_suffix = nvl(ls_report_suffix, '')	
//	IF li_flag_official = 1 and ls_com_type <> 'S' then ls_report_suffix = ls_report_suffix + '1'
//		
//
//	// $$HEX24$$130435043d04350440043004460438044f0420003d043e043c0435044004300420003e04420447043504420430042000$$ENDHEX$$($$HEX11$$3f043e0420003a043e043c043f0430043d0438043804$$ENDHEX$$)
//	if ld_company_id = 1 then
//		select  max(case  when charindex("-", rep_number) > 1 and  charindex("-", rep_number) < charindex("/",rep_number)
//						then convert(int,substring(rep_number, 1, charindex("-", rep_number) - 1) )
//						  when charindex("/",rep_number) > 1 
//						then  convert(int,substring(rep_number, 1, charindex("/", rep_number) - 1) )
//						 else 0 end )  into :li_report_number
//		from ais_report where rep_type = :ls_com_type and rep_com_type = 'C' 
//			and our_subj_id = :ld_company_id 
//			and IsNull(department_code, '')  like :ls_department_code
//			and IsNull(flag_official, 0) = :li_flag_official
//			and rep_number like '[0-9]%/%' 
//			and create_date >= convert(datetime, convert(char(4), DatePart(yy, getdate())) + "-01-01")
//			and rep_number not like '029.%'
//		using sqlca;
//		if sqlca.sqlcode = 100 then
//			li_report_number = 0
//		elseif sqlca.sqlcode <> 0 then
//			ls_error = ls_name + "$$HEX30$$1e044804380431043a0430042000330435043d0435044004300446043804380420003d043e043c0435044004300420003e0442044704350442043004$$ENDHEX$$:~r" + sqlca.sqlerrtext
//			GOTO ERROR_EXIT
//		end if
//		li_report_number = nvl(li_report_number, 0) + 1
//	else
//		if lb_system_single = FALSE then ls_system_single = '%'
//		if lb_insure_kind_single = FALSE then ls_insure_kind_single = '%'
//		ls_rep_number = Space(32)
//		if sqlca.usp_get_report_number(ld_company_id, Datetime(Today(), Now()), ls_com_type, ls_system_single, ls_insure_kind_single, ls_rep_number) <> 0 then
//			ls_error = ls_name + "$$HEX30$$1e044804380431043a0430042000330435043d0435044004300446043804380420003d043e043c0435044004300420003e0442044704350442043004$$ENDHEX$$:~r" + sqlca.sqlerrtext
//			GOTO ERROR_EXIT
//		end if
//	end if
//	
//	li_com_pay_type_id = 1		// $$HEX24$$220438043f0420003e043f043b04300442044b0420003f043e04200043043c043e043b04470430043d0438044e042000$$ENDHEX$$- $$HEX12$$3d04300420003a043004400442043e0447043a0443042000$$ENDHEX$$($$HEX8$$3704300440043f043b04300442043004$$ENDHEX$$)
//	
//	// $$HEX19$$220438043f0420003e043f043b04300442044b04200034043b044f0420003e04440438044604$$ENDHEX$$. $$HEX6$$3004330435043d0442043004$$ENDHEX$$
////	if ls_com_type  = 'A' and nvl(lds_com.GetItemDecimal(ll_last_row, "flag_official"), 0)  = 0 then
//	if ls_com_type  = 'A'  then
//		
//		SetNull(li_com_pay_type_id)
//		if nvl(ld_ag_id, -1) > 0 then
//			select com_pay_type_id into :li_com_pay_type_id  
//			from ais_entity_basis ag where mis_ag_id = :ld_ag_id
//			using sqlca;
//		end if
//		
//		if nvl(li_com_pay_type_id, -1) < 0 then
//			select max(case when agent_type  = '$$HEX7$$4404380437043b04380446043e04$$ENDHEX$$' then 1 else 2 end) into :li_com_pay_type_id 
//			from ais_agent_load where id = :ld_intermediary_id
//			using sqlca;
//		end if
//				 
//	end if
//	
//	// $$HEX17$$14043b044f0420001a043e043d04410443043b044c04420430043d0442043e043204$$ENDHEX$$
//	ls_cash_flow_code = '220'
//	if ls_com_type  = 'B'  and nvl(ld_ag_id, -1) > 0 then
//		select bt.basis_type_code into :ls_basis_type_code
//		from ais_entity_basis ag, ais_cat_basis_type bt where ag.mis_ag_id = :ld_ag_id and ag.basis_type_id = bt.basis_type_id
//		using sqlca;
//		IF  nvl(ls_basis_type_code, 'N') = 'Y' then ls_cash_flow_code = '372'
//	end if
//
//	
//	if lb_system_single = FALSE then ls_system_single = '%'
//	if ls_department_code = '%' then SetNull(ls_department_code)
//	if lb_mid_single = FALSE then SetNull(ld_mid_id)
//	if ls_com_type = 'S' then
//		SetNull(ld_agent_id)
//		ld_sale_id = ld_mid_id
//	else
//		SetNull(ld_sale_id)
//		ld_agent_id = ld_mid_id
//	end if		
//	
//	// $$HEX26$$21043e04310441044204320435043d043d043e04200041043e043704340430043d043804350420003e0442044704350442043004$$ENDHEX$$
//	INSERT INTO ais_report  (  date_from, date_to,  rep_number, rep_type,
//										 agent_id, sale_id, ag_id, rep_com_type, department_code, cash_flow_code, currency,
//										 rep_sum, period_id, system, our_subj_id, com_pay_type_id, flag_official, export_status, b2b)
//	SELECT :ld_date_from, :ld_date_to,  
//			   case when (:ll_count = 0 and :ls_user_rep_number <> "" and :li_group = 3) then :ls_user_rep_number
//					when :ld_company_id <> 1 then :ls_rep_number 
//				 else convert(varchar(10), :li_report_number) + "/" +  substring(convert(varchar(4), DatePart(yy, getdate())), 3, 2) +
//						 case when c.system = 'AVT' then (case when :ls_com_type = 'B' then '_' 
//					 													when :ls_com_type = 'S' then '' else "." end) else '' end + 
//						:ls_report_suffix  end,
//					c.com_type,  :ld_agent_id,  :ld_sale_id,
//				:ld_ag_id, 'C', :ls_department_code, 
//				case when c.com_type in ('A', 'B')  and  c.flag_official = 3 then '372' else '220' end,  c.com_currency, :ld_rep_sum, 
//				  c.period_id, :ls_system_single, :ld_company_id, :li_com_pay_type_id, 
//				  c.flag_official, 
//			case when :ll_oss_export > 0 then 1 else 0 end, :li_b2b
//
//	FROM ais_commission c
//	where c.com_id = :ld_com_id 
//	using sqlca;
//	
//	if sqlca.sqlcode <> 0 then
//		ls_error = ls_name + "$$HEX22$$1e044804380431043a043004200041043e043704340430043d0438044f0420003e0442044704350442043004$$ENDHEX$$:~r" + sqlca.sqlerrtext
//		GOTO ERROR_EXIT
//	end if
//	
//	ld_rep_id = 0
//	sqlca.usp_get_identity(ld_rep_id)
//	if sqlca.sqlcode <> 0 or nvl(ld_rep_id, 0) <= 0  then
//		ls_error = ls_name + "$$HEX17$$1e044804380431043a0430042000330435043d043504400430044604380438042000$$ENDHEX$$ID $$HEX6$$3e0442044704350442043004$$ENDHEX$$:~r" + sqlca.sqlerrtext
//		GOTO ERROR_EXIT
//	end if
//	
//	FOR ll_row = ll_first_row to ll_last_row
//		ld_com_id = lds_com.GetItemDecimal(ll_row, "com_id")
//		UPDATE ais_commission	 SET rep_id = :ld_rep_id
//		WHERE com_id  = :ld_com_id and rep_id is null
//		using sqlca;
//		if sqlca.sqlcode <> 0  then
//			ls_error = ls_name + "$$HEX26$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043004$$ENDHEX$$:~r" + sqlca.sqlerrtext
//			GOTO ERROR_EXIT
//		end if
//	NEXT
//	
//	update ais_report set r.rep_sum = (select sum(c.upd_com_sum) from ais_commission c where c.rep_id = r.rep_id)
//	from ais_report r where r.rep_id = :ld_rep_id
//	using sqlca;
//	if sqlca.sqlcode <> 0  then
//		ls_error = ls_name + "$$HEX26$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043004$$ENDHEX$$:~r" + sqlca.sqlerrtext
//		GOTO ERROR_EXIT
//	end if
//	
//	sqlca.of_commit()
//	
//	ll_count = ll_count + 1
//	
//	ll_first_row = ll_last_row + 1
//	
//LOOP
//
//
//
//
//
//destroy lds_com
//
//MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX15$$21043e043704340430043d043e0420003e0442044704350442043e043204$$ENDHEX$$: " + string(ll_count))
//if ll_count > 0 then dw_list.post event pfc_retrieve()
//
//
//return 0
//
//ERROR_EXIT:
//	sqlca.of_rollback()
//	destroy lds_com
//	MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$",  "$$HEX6$$1e042804180411041a041004$$ENDHEX$$~r" + ls_error)
//	
//
//return 0												
end event

type ddlb_state from dropdownlistbox within w_middleman_commission_b2b
integer x = 1806
integer y = 2000
integer width = 750
integer height = 424
integer taborder = 200
integer textsize = -8
integer weight = 700
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
boolean sorted = false
boolean vscrollbar = true
integer limit = 1
string item[] = {"$$HEX5$$3d043e0432044b043904$$ENDHEX$$","$$HEX7$$3f04400438043d044f0442043e04$$ENDHEX$$","$$HEX9$$3e0442043a043b043e043d0435043d043e04$$ENDHEX$$","$$HEX8$$3e0442043b043e04360435043d043e04$$ENDHEX$$","$$HEX19$$1e0441043d043e04320430043d04380435042000380437043c0435043d0435043d0438043904$$ENDHEX$$"}
borderstyle borderstyle = stylelowered!
end type

type cb_state from u_cb within w_middleman_commission_b2b
integer x = 2592
integer y = 1988
integer width = 411
integer height = 100
integer taborder = 180
integer weight = 400
fontcharset fontcharset = russiancharset!
boolean enabled = false
string text = "      $$HEX10$$1f0440043e044104420430043204380442044c04$$ENDHEX$$"
end type

event clicked;call super::clicked;decimal	ld_com_sum_s, ld_com_sum_u, ld_com_sum_i, ld_count_storno  // $$HEX21$$210443043c043c044b0420003a043e043c04380441044104380439042000210422041e0420041d041e04$$ENDHEX$$, $$HEX21$$380437043c0435043d0451043d043d043e0439042000380420003804410445043e0434043d043e043904$$ENDHEX$$. $$HEX10$$1e043f0440043504340435043b044f0435043c04$$ENDHEX$$, $$HEX60$$3504410442044c0420003b04380420003f043e0420003a043e043c04380441044104380420003d0435042000210422041e0420041d041e04200041043e043e04420432043504420441044204320443044e04490430044f0420003a043e043c0438044104410438044f042000210422041e0420041d041e04$$ENDHEX$$
decimal	ld_i_rep_id		// ID $$HEX6$$3e0442044704510442043004$$ENDHEX$$, $$HEX32$$320420003a043e0442043e0440043e043c04200031044b043b04380420003804410445043e0434043d044b04350420003a043e043c0438044104410438043804$$ENDHEX$$
string		ls_state_name, ls_state, ls_error, ls_tmp, ls_update_foundation_old, ls_info
long		ll_row, ll_count, ll_result, ll_rc
int			li_state_reversat
window 	lw_state
any		la_result, la_update_foundation
string		ls_state_cur		//$$HEX23$$220435043a044304490438043904200041044204300442044304410420003a043e043c0438044104410438043804$$ENDHEX$$
string		ls_com_type		//$$HEX12$$220438043f0420003a043e043c0438044104410438043804$$ENDHEX$$. $$HEX38$$1f0440043e043204350440043a04300420003e0440043804330438043d0430043b04300420003d04430436043d043004200034043b044f0420003a043e043c04380441044104380439042000$$ENDHEX$$'A' - $$HEX6$$1004330435043d0442043004$$ENDHEX$$, 'B' - $$HEX7$$110440043e043a04350440043004$$ENDHEX$$, $$HEX30$$34043b044f0420003e044104420430043b044c043d044b04450420003e043d04300420003d0435042000420440043504310443043504420441044f04$$ENDHEX$$, $$HEX19$$420430043a0420003a0430043a0420003d043504200034043e0433043e0432043e0440043004$$ENDHEX$$.
long		ll_com_id, ll_correct_com_id		//ID $$HEX11$$3a043e043c0438044104410438043804200038042000$$ENDHEX$$ID $$HEX52$$34043b044f042000410432044f0437043a0438042000210422041e0420041d041e042000410420003804410445043e0434043d043e043904200038042000380437043c0435043d0451043d043d043e04390420003a043e043c0438044104410438044f043c043804$$ENDHEX$$
string		ls_update_foundation_new	//$$HEX60$$1a043e043c043c0435043d044204300440043804390420003a043e0433043404300420003504410442044c04200032043e043f0440043e0441044b0420003f043e042000380437043c0435043d0435043d0438044e042000410442043004420443044104300420003a043e043c0438044104410438043804$$ENDHEX$$.
long		ll_count_bad	//$$HEX23$$2104470438044204300435043c0420003f043b043e0445043804350420003a043e043c0438044104410438043804$$ENDHEX$$
boolean	lb_update		//$$HEX45$$1f044004380437043d0430043a0420003d0435043e04310445043e04340438043c043e04410442043804200037043004440438043a044104380440043e043204300442044c042000380437043c0435043d0435043d0438044f04$$ENDHEX$$.
integer  li_add_base=1

//Overraid
//$$HEX26$$1f0440043e043204350440044f0435043c04200034043e044104420443043f0420003d04300420003e0442044704350442044b04$$ENDHEX$$
//SYBASE-7595 2021-01-03 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX51$$1f043e04470435043c04430420003f0440043e043204350440043a04300420003f04400430043204200032044b043f043e043b043d044f043504420441044f04200042043e043b044c043a043e04200034043b044f0420001004330435043d0442043e043204$$ENDHEX$$?
choose case dw_list.dataobject 
	case 'd_agent_commission_list'	, 'd_all_commission_list'	
	if gnv_app.ib_admin_role or gnv_app.ib_form_report then
		//super::event clicked()
	else
		MessageBox('$$HEX3$$100418042104$$ENDHEX$$2','$$HEX50$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d043004200040043504340430043a044204380440043e04320430043d043804350420003a043e043c0438044104410438043804$$ENDHEX$$')
		return
	end if	
case else
	//super::event clicked()
end choose
//$$HEX36$$1f0440043e043204350440043a04300420003a043e043d04350447043d043e0433043e042000410442043004420443044104300420003a043e043c04380441044104380439042000$$ENDHEX$$($$HEX20$$32044b0431043804400430043504420441044f04200038043704200041043f04380441043a043004$$ENDHEX$$). 
ls_state_name = ddlb_state.Text

// SUPRT-9389 $$HEX12$$11043e04330430043a043e04320441043a04380439042000$$ENDHEX$$22.05.2024 $$HEX8$$34043b044f04200042043e0433043e04$$ENDHEX$$, $$HEX51$$470442043e0431044b0420003d0435043b044c0437044f04200031044b043b043e0420003f0440043e044104420430043204380442044c0420003f044304410442043e043904200041044204300442044304410420003a043e043c0438044104410438043804$$ENDHEX$$.
if IsNull(ls_state_name) or trim(ls_state_name) = '' then
	MessageBox('$$HEX6$$1e044804380431043a043004$$ENDHEX$$', '$$HEX25$$12044b04310435044004380442043504200037043d043004470435043d04380435042000320420003f043e043b0435042000$$ENDHEX$$"$$HEX6$$210442043004420443044104$$ENDHEX$$".', StopSign!)
	return 0
end if

//SYBASE-7595 2021-01-03 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX8$$170430043c0435043d0438043b042000$$ENDHEX$$IF $$HEX3$$3d0430042000$$ENDHEX$$CASE, $$HEX45$$34043e0431043004320438043b0420003e0431044004300431043e0442043a04430420003f0443043d043a044204300420001e0441043d043e04320430043d04380435042000380437043c0435043d0435043d04380439042000$$ENDHEX$$- $$HEX43$$470442043e0431044b0420003c0435043d044f0442044c0420004d0442043e0420003f043e043b04350420003104350437042000380437043c0435043d0435043d0438044f0420004104420430044204430441043004$$ENDHEX$$.

//if ls_state_name = "$$HEX5$$3d043e0432044b043904$$ENDHEX$$" then
//	ls_state = "N"
//elseif ls_state_name = "$$HEX7$$3f04400438043d044f0442043e04$$ENDHEX$$" then
//	ls_state = "A"
//elseif ls_state_name = "$$HEX9$$3e0442043a043b043e043d0435043d043e04$$ENDHEX$$" then
//	ls_state = "C"
//elseif ls_state_name = "$$HEX8$$4304340435044004360430043d043e04$$ENDHEX$$" then
//	ls_state = "D"
//elseif ls_state_name = "$$HEX8$$3e0442043b043e04360435043d043e04$$ENDHEX$$" then
//	ls_state = "W"
//else
//	MessageBox("$$HEX17$$180437043c0435043d0435043d043804350420004104420430044204430441043004$$ENDHEX$$", "$$HEX18$$1d0435043804370432043504410442043d044b0439042000410442043004420443044104$$ENDHEX$$")
//	return 0
//end if
choose case ls_state_name
	case "$$HEX5$$3d043e0432044b043904$$ENDHEX$$"
		ls_state = "N"
	case "$$HEX7$$3f04400438043d044f0442043e04$$ENDHEX$$"
		ls_state = "A"
	case "$$HEX9$$3e0442043a043b043e043d0435043d043e04$$ENDHEX$$"
		ls_state = "C"
	case "$$HEX8$$4304340435044004360430043d043e04$$ENDHEX$$"
		ls_state = "D"
	case "$$HEX8$$3e0442043b043e04360435043d043e04$$ENDHEX$$"
		ls_state = "W"
	case "$$HEX19$$1e0441043d043e04320430043d04380435042000380437043c0435043d0435043d0438043904$$ENDHEX$$"
		ls_state = "$$HEX19$$1e0441043d043e04320430043d04380435042000380437043c0435043d0435043d0438043904$$ENDHEX$$"
end choose
ll_row = dw_list.GetSelectedRow(0)
if ll_row <= 0 then ll_row = dw_list.getrow ()

if ll_row <= 0 then return 0

// SYBASE-18766 $$HEX38$$1a043e044004400435043a044204380440043e0432043a04300420003e0441043d043e04320430043d0438044f04200034043b044f042000380437043c0435043d0435043d04380439042000$$ENDHEX$$ABogachenkov 10.02.2026  -->>
if dw_list.GetSelectedRow (ll_row) > 0 then
	ls_tmp=''
else
	ls_tmp = nvl (dw_list.object.update_foundation[ll_row], '')
	if ls_tmp = '' then ls_tmp = '#1'	// $$HEX14$$470442043e0431044b0420003e0442043b0438044704380442044c04$$ENDHEX$$, $$HEX28$$470442043e0420003e043104400430043104300442044b043204300435043c0420003e0434043d04430420004104420440043e043a044304$$ENDHEX$$, $$HEX23$$3f0440043e04410442043e0420003e0441043d043e04320430043d043804350420003f044304410442043e043504$$ENDHEX$$
end if
dw_list.inv_parmlinkage.of_setparmvalue("base_name", ls_tmp)
// <<--
dw_list.inv_parmlinkage.of_setparmvalue("state_name", ls_state_name)
dw_list.inv_parmlinkage.of_setparmvalue("result", "")

OpenWithParm (lw_state, dw_list.inv_parmlinkage, "w_com_state_change_new")		// SYBASE-18766

if dw_list.inv_parmlinkage.of_getparmvalue ("result", la_result) = 1 then
	if string(la_result) <> "OK" then return 0
else
	return 0
end if

dw_list.inv_parmlinkage.of_getparmvalue ("base_name", la_update_foundation) 

// SYBASE-18766 $$HEX38$$1a043e044004400435043a044204380440043e0432043a04300420003e0441043d043e04320430043d0438044f04200034043b044f042000380437043c0435043d0435043d04380439042000$$ENDHEX$$ABogachenkov 10.02.2026
// add_base = 1 - $$HEX24$$34043e04310430043204380442044c0420003d043e0432043e04350420003e0441043d043e04320430043d0438043504$$ENDHEX$$, 0 - $$HEX21$$370430043c0435043d04380442044c042000410443044904350441044204320443044e04490435043504$$ENDHEX$$
if dw_list.inv_parmlinkage.of_getparmvalue ("add_base", la_result) = 1 then 
	li_add_base = integer (la_result)
end if

// SYBASE-19995  ABogachenkov 01.10.2026  $$HEX21$$1f043e04380441043a04200010041404200034043b044f0420003a043e043c0438044104410438043904$$ENDHEX$$, $$HEX17$$350441043b04380420003e0442044104430442044104420432044304350442042000$$ENDHEX$$-->>
// $$HEX74$$1f04350440043504340420003f044004380435043c043e043c0420003a043e043c0438044104410438043804390420003f0440043e0432043504400438043c0420003804450420003d04300420003e044204410443044204410442043204380435042000100414042000380420003f043e043f0440043e043104430435043c042000350433043e0420003d043004390442043804$$ENDHEX$$
// $$HEX17$$320420003e044204340435043b044c043d043e043c042000460438043a043b043504$$ENDHEX$$, $$HEX1$$4204$$ENDHEX$$.$$HEX1$$3a04$$ENDHEX$$. $$HEX10$$420440043504310443043504420441044f042000$$ENDHEX$$sqlca.autocommit = true
if ls_state = "A" then
	
	SetPointer (HourGlass!)
	sqlca.of_setAutocommit ()
	
	DO WHILE (ll_row > 0)
		
		if dw_list.GetItemString (ll_row, "state")  <> 'R' then
			// $$HEX9$$3a043e043c04380441044104380438042000$$ENDHEX$$'$$HEX8$$120420003e0442044704350442043504$$ENDHEX$$' $$HEX10$$3d0435042000420440043e043304300435043c04$$ENDHEX$$
		
			// ue_find_ag_id_one (ll_row, /*integer ai_update*/, /*boolean ab_wo_ag_only*/, /*ref string as_msg */)	
			//   ai_update - $$HEX16$$3f043004400430043c04350442044004200034043b044f04200025041f042000$$ENDHEX$$usp_refind_ag_id_commission:
			//           1 - $$HEX38$$3e043f0440043504340435043b04380442044c04200010041404200034043b044f0420003a043e043c04380441044104380438042000380420003e0431043d043e043204380442044c042000$$ENDHEX$$ag_id $$HEX17$$34043b044f0420003a043e043c043804410441043804380420003204200011041404$$ENDHEX$$
			//           0 - $$HEX20$$42043e043b044c043a043e0420003e043f0440043504340435043b04380442044c04200010041404$$ENDHEX$$
			//   ab_wo_ag_only = true - $$HEX13$$3e043f0440043504340435043b044f0442044c04200010041404$$ENDHEX$$, $$HEX27$$42043e043b044c043a043e042000350441043b04380420003e043d0420003d04350420003e043f0440043504340435043b0435043d04$$ENDHEX$$. 
			//                 $$HEX5$$150441043b0438042000$$ENDHEX$$ai_update = 1, $$HEX10$$42043e0420003204410435043304340430042000$$ENDHEX$$ab_wo_ag_only = true
			//   $$HEX9$$12043e043704400430044904300435044204$$ENDHEX$$:              
			//      1 - $$HEX9$$1004140420003d0430043904340435043d04$$ENDHEX$$, mis_ag_id $$HEX13$$320420003f043504400435043c0435043d043d043e0439042000$$ENDHEX$$ls_info
			//      0 - $$HEX9$$1d043504200037043004340430043d042000$$ENDHEX$$com_id, $$HEX18$$1d04350420003a043e043c0438044104410438044f0420003004330435043d0442043004$$ENDHEX$$/$$HEX8$$310440043e043a043504400430042000$$ENDHEX$$($$HEX9$$3d04350420003e044804380431043a043004$$ENDHEX$$)
			//     -1 - $$HEX12$$1004140420003d04350420003d0430043904340435043d04$$ENDHEX$$, $$HEX21$$3f0440043804470438043d0430042000320420003f043504400435043c0435043d043d043e0439042000$$ENDHEX$$ls_info
			//     -2 - com_id $$HEX14$$3d04350420003d0430043904340435043d0420003204200011041404$$ENDHEX$$
			//     -3 - $$HEX10$$1e044804380431043a0438042000110414042000$$ENDHEX$$(exec $$HEX4$$38043b0438042000$$ENDHEX$$Update ais_commission)
			
			ll_rc = parent.event ue_find_ag_id_one (ll_row, 1, true, ls_info)
			
			if ll_rc = -3 then
				MessageBox ('$$HEX9$$1e044804380431043a043004200011041404$$ENDHEX$$', ls_info, StopSign!)
				sqlca.of_restoreAutocommit ()
				return
			end if
		end if
		
		ll_row = dw_list.GetSelectedRow (ll_row)
	LOOP
	
	sqlca.of_restoreAutocommit ()
		
	ll_row = dw_list.GetSelectedRow (0)
end if
//   <<--

//if MessageBox("$$HEX17$$180437043c0435043d0435043d043804350420004104420430044204430441043004$$ENDHEX$$", '$$HEX45$$12044b0420003404350439044104420432043804420435043b044c043d043e04200045043e0442043804420435042000380437043c0435043d0435043d04380442044c04200041044204300442044304410420003d0430042000$$ENDHEX$$"' + Upper(ls_state_name) + '"', Question!, YesNo!) <> 1 then return 0

SetPointer(HourGlass!)
ll_count_bad = 0
ll_count = 0
lb_update = False
DO WHILE (ll_row > 0)
	
	// SYBASE-19995  ABogachenkov 30.09.2026  $$HEX15$$170430043a043e043c043c0435043d044204380440043e04320430043b04$$ENDHEX$$, $$HEX38$$3a0430043a0420003d043504200041043e043e04420432043504420441044204320443044e044904380439042000430441043b043e04320438044f043c042000370430043404300447043804$$ENDHEX$$. $$HEX18$$27043004410442044c0420003f043504400435043d043504410420003d04380436043504$$ENDHEX$$
	// SYBASE-12631   $$HEX12$$11043e04330430043a043e04320441043a04380439042000$$ENDHEX$$30.01.2024
	// $$HEX36$$21044204300442044304410420003a043e043c04380441044104380438042000320420001604430440043d0430043b0435042000180437043c0435043d0435043d04380439042000$$ENDHEX$$("$$HEX14$$21044204300442044304410420001a04120420003204200016041804$$ENDHEX$$")
	// $$HEX80$$1f044004380420003f0435044004350432043e043404350420003a043e043c04380441044104380438042000320420004104420430044204430441042000ab001f04400438043d044f0442043e04bb002000350441043b04380420004104420430044204430441042000380437042000410442043e043b043104460430042000ab0021044204300442044304410420001a04120420003204200016041804bb00$$ENDHEX$$:
	// 0 - $$HEX6$$3f044304410442043e042000$$ENDHEX$$(NULL) - $$HEX27$$3d043504200034043e043104300432043b044f0442044c0420003d043e0432044b04350420003f0440043e043204350440043a043804$$ENDHEX$$, $$HEX48$$4004300431043e04420430042000410420003a043e043c0438044104410438044f043c04380420003f0440043e043804410445043e0434043804420420003f043e042000420435043a04430449043504390420003b043e04330438043a043504$$ENDHEX$$
	// 1 - $$HEX55$$1004320442043e0432043a043b044e04470435043d043804350420001320200040043004370440043504480435043d043e0420003f0435044004350432043e043404380442044c0420003a043e043c0438044104410438044e042000320420004104420430044204430441042000$$ENDHEX$$"$$HEX7$$1f04400438043d044f0442043e04$$ENDHEX$$"
	//		$$HEX32$$150441043b04380420004004300437043c04350440042000380437043c0435043d0435043d043d043e04390420003a043e043c04380441044104380438042000$$ENDHEX$$= $$HEX29$$3f043e0420003c043e04340443043b044e04200037043d043004470435043d0438044e042000210422041e0420041d041e0420001a0412042000$$ENDHEX$$= $$HEX84$$37043d043004470435043d0438044e0420003804410445043e0434043d043e0433043e0420001a0412042000132020003a043e043c0438044104410438043804200032043a043b044e04470430044e04420441044f042000320420003e0442044704350442042000320420003a043e0442043e0440043e043c04200031044b043b04380420003804410445043e0434043d044b04350420003a043e043c0438044104410438043804$$ENDHEX$$
	//      	$$HEX87$$150441043b04380420004004300437043c04350440042000380437043c0435043d0435043d043d043e04390420003a043e043c04380441044104380438042000602220003f043e0420003c043e04340443043b044e04200037043d043004470435043d0438044e042000210422041e0420041d041e0420001a04120420006022200037043d043004470435043d0438044e0420003804410445043e0434043d043e0433043e0420001a0412042000$$ENDHEX$$- $$HEX33$$3a043e043c0438044104410438043804200032043a043b044e04470430044e04420441044f042000320420003d043e0432044b04390420003e044204470435044204$$ENDHEX$$
	// 		correct_data.data_type  I - $$HEX17$$3804410445043e0434043d0430044f0420003a043e043c0438044104410438044f04$$ENDHEX$$, U - $$HEX9$$380437043c0435043d0435043d0438044f04$$ENDHEX$$, S - $$HEX6$$410442043e0440043d043e04$$ENDHEX$$
	// 2 - $$HEX9$$1e0442043b043e04360435043d043e042000$$ENDHEX$$- $$HEX54$$34043e04310430043204380442044c042000370430043f0440043504420420003d04300420003f0435044004350432043e04340420003a043e043c04380441044104380438042000320420004104420430044204430441042000ab001f04400438043d044f0442043e04bb00$$ENDHEX$$, $$HEX27$$43042000420430043a043804450420003a043e043c0438044104410438043904200032042000410442043e043b043104460435042000$$ENDHEX$$"$$HEX19$$1e0441043d043e04320430043d04380435042000380437043c0435043d0435043d0438044f04$$ENDHEX$$" $$HEX21$$370430043f0438044104300442044c0420003a043e043c043c0435043d04420430044004380439042000$$ENDHEX$$"$$HEX23$$1a04120420003204200016041804200041044204300442044304410420001e0442043b043e04360435043d043e04$$ENDHEX$$"
//	if ls_state = 'A' then
//		ll_com_id = dw_list.GetItemNumber(ll_row, "com_id")					// $$HEX7$$270438044204300435043c042000$$ENDHEX$$ID $$HEX8$$3a043e043c0438044104410438043804$$ENDHEX$$
//		li_state_reversat = dw_list.GetItemNumber(ll_row, "state_reversat") // $$HEX14$$21044204300442044304410420001a04120420003204200016041804$$ENDHEX$$
//
//		if li_state_reversat = 1 then
//			ld_com_sum_s = 0
//			ld_com_sum_u = 0 
//			ld_com_sum_i = 0
//			
//			// $$HEX6$$210422041e0420041d041e04$$ENDHEX$$
//			select ac.com_sum, ac.correct_com_id
//			into :ld_com_sum_s, :ll_correct_com_id
//			from dbo.correct_data cd, dbo.ais_commission ac 
//			where cd.com_id = ac.com_id
//			and cd.data_type = 'S'
//			and ac.com_id = :ll_com_id
//			using sqlca;
//			
//			if nvl(ll_correct_com_id, 0) > 0 then
//				// $$HEX20$$150441043b04380420003a043e043c0438044104410438044f042000210422041e0420041d041e04$$ENDHEX$$, $$HEX32$$42043e0420003804490435043c042000410432044f04370430043d043d044b0435042000410420003d043504390420003a043e043c0438044104410438043804$$ENDHEX$$
//				// $$HEX19$$180437043c0435043d0451043d043d0430044f0420003a043e043c0438044104410438044f04$$ENDHEX$$
//				select sum(ac.com_sum)
//				into :ld_com_sum_u
//				from dbo.correct_data cd, dbo.ais_commission ac 
//				where cd.com_id = ac.com_id
//				and cd.data_type = 'U'
//				and ac.com_id = :ll_correct_com_id
//				using sqlca;
//				// $$HEX17$$1804410445043e0434043d0430044f0420003a043e043c0438044104410438044f04$$ENDHEX$$
//				select sum(ac.com_sum), cd.rep_id
//				into :ld_com_sum_i, :ld_i_rep_id
//				from dbo.correct_data cd, dbo.ais_commission ac 
//				where cd.com_id = ac.com_id
//				and cd.data_type = 'I'
//				and ac.com_id = :ll_correct_com_id
//				using sqlca;
//			else
//				// $$HEX23$$150441043b04380420003a043e043c0438044104410438044f0420001d0415042000210422041e0420041d041e04$$ENDHEX$$, $$HEX12$$42043e0420003f0440043e043204350440044f0435043c04$$ENDHEX$$, $$HEX39$$3504410442044c0420003b0438042000410432044f04370430043d043d0430044f042000410420003d043504390420003a043e043c0438044104410438044f042000210422041e0420041d041e04$$ENDHEX$$
//				select count(*)
//				into :ld_count_storno
//				from dbo.correct_data cd, dbo.ais_commission ac 
//				where cd.com_id = ac.com_id
//				and cd.data_type = 'S'
//				and ac.correct_com_id = :ll_com_id
//				using sqlca;
//				
//				if ld_count_storno > 0 then
//					// $$HEX62$$150441043b04380420003a043e043c0438044104410438044f0420001d0415042000210422041e0420041d041e042000380420003504410442044c042000410432044f04370430043d043d0430044f042000410420003d043504390420003a043e043c0438044104410438044f042000210422041e0420041d041e04$$ENDHEX$$, $$HEX95$$42043e0420003f043e043b0443044704300435043c042000340430043d043d044b04350420003f043e0420003a043e043c04380441044104380438042000210422041e0420041d041e042000380420003804490435043c0420003204410435042000410432044f04370430043d043d044b0435042000410420003d043504390420003804410445043e0434043d0443044e04200038042000380437043c0435043d0451043d043d0443044e0420003a043e043c0438044104410438043804$$ENDHEX$$
//					select ac.com_sum, ac.correct_com_id
//					into :ld_com_sum_s, :ll_correct_com_id
//					from dbo.correct_data cd, dbo.ais_commission ac 
//					where cd.com_id = ac.com_id
//					and cd.data_type = 'S'
//					and ac.correct_com_id = :ll_com_id
//					using sqlca;
//
//					// $$HEX19$$180437043c0435043d0451043d043d0430044f0420003a043e043c0438044104410438044f04$$ENDHEX$$
//					select sum(ac.com_sum)
//					into :ld_com_sum_u
//					from dbo.correct_data cd, dbo.ais_commission ac 
//					where cd.com_id = ac.com_id
//					and cd.data_type = 'U'
//					and ac.com_id = :ll_correct_com_id
//					using sqlca;
//					// $$HEX17$$1804410445043e0434043d0430044f0420003a043e043c0438044104410438044f04$$ENDHEX$$
//					select sum(ac.com_sum), cd.rep_id
//					into :ld_com_sum_i, :ld_i_rep_id
//					from dbo.correct_data cd, dbo.ais_commission ac 
//					where cd.com_id = ac.com_id
//					and cd.data_type = 'I'
//					and ac.com_id = :ll_correct_com_id
//					using sqlca;
//				end if				
//				
//				// $$HEX26$$10043d0430043b043804370438044004430435043c042000410443043c043c044b0420003a043e043c0438044104410438043904$$ENDHEX$$, $$HEX13$$350441043b04380420003e043d04380420003504410442044c04$$ENDHEX$$
//				//		$$HEX32$$150441043b04380420004004300437043c04350440042000380437043c0435043d0435043d043d043e04390420003a043e043c04380441044104380438042000$$ENDHEX$$= $$HEX29$$3f043e0420003c043e04340443043b044e04200037043d043004470435043d0438044e042000210422041e0420041d041e0420001a0412042000$$ENDHEX$$= $$HEX84$$37043d043004470435043d0438044e0420003804410445043e0434043d043e0433043e0420001a0412042000132020003a043e043c0438044104410438043804200032043a043b044e04470430044e04420441044f042000320420003e0442044704350442042000320420003a043e0442043e0440043e043c04200031044b043b04380420003804410445043e0434043d044b04350420003a043e043c0438044104410438043804$$ENDHEX$$
//				//      	$$HEX87$$150441043b04380420004004300437043c04350440042000380437043c0435043d0435043d043d043e04390420003a043e043c04380441044104380438042000602220003f043e0420003c043e04340443043b044e04200037043d043004470435043d0438044e042000210422041e0420041d041e0420001a04120420006022200037043d043004470435043d0438044e0420003804410445043e0434043d043e0433043e0420001a0412042000$$ENDHEX$$- $$HEX33$$3a043e043c0438044104410438043804200032043a043b044e04470430044e04420441044f042000320420003d043e0432044b04390420003e044204470435044204$$ENDHEX$$
//				// 		correct_data.data_type  I - $$HEX17$$3804410445043e0434043d0430044f0420003a043e043c0438044104410438044f04$$ENDHEX$$, U - $$HEX9$$380437043c0435043d0435043d0438044f04$$ENDHEX$$, S - $$HEX6$$410442043e0440043d043e04$$ENDHEX$$
//				if ld_com_sum_s > 0 then
//					if abs(ld_com_sum_u) = abs(ld_com_sum_s) and abs(ld_com_sum_s) = abs(ld_com_sum_i) then
//						//ld_i_rep_id - $$HEX10$$3f043504400435043c0435043d043d0430044f04$$ENDHEX$$, $$HEX19$$320420003a043e0442043e0440043e04390420004504400430043d043804420441044f042000$$ENDHEX$$ID $$HEX24$$3e044204470451044204300420003804410445043e0434043d043e04390420003a043e043c0438044104410438043804$$ENDHEX$$
//						update dbo.ais_commission set
//							rep_id = :ld_i_rep_id
//						where com_id in (:ll_com_id, :ll_correct_com_id)
//						using sqlca;	
//						
//						update dbo.correct_data set
//							rep_id = :ld_i_rep_id
//						where com_id in (:ll_com_id, :ll_correct_com_id)
//						using sqlca;	
//						
//					else
//						
//						
//						
//						
//						
//						
//					end if
//				end if
//			end if			
//		end if
//		
//		// 2 - $$HEX9$$1e0442043b043e04360435043d043e042000$$ENDHEX$$- $$HEX45$$34043e04310430043204380442044c042000370430043f0440043504420420003d04300420003f0435044004350432043e04340420003a043e043c04380441044104380438042000320420004104420430044204430441042000$$ENDHEX$$"$$HEX7$$1f04400438043d044f0442043e04$$ENDHEX$$", $$HEX27$$43042000420430043a043804450420003a043e043c0438044104410438043904200032042000410442043e043b043104460435042000$$ENDHEX$$"$$HEX19$$1e0441043d043e04320430043d04380435042000380437043c0435043d0435043d0438044f04$$ENDHEX$$" $$HEX21$$370430043f0438044104300442044c0420003a043e043c043c0435043d04420430044004380439042000$$ENDHEX$$"$$HEX23$$1a04120420003204200016041804200041044204300442044304410420001e0442043b043e04360435043d043e04$$ENDHEX$$"
//		if li_state_reversat = 2 then
//
//			update dbo.correct_data set
//				purpose = '$$HEX15$$1a0412042000320420001604180420004104420430044204430441042000$$ENDHEX$$"$$HEX8$$1e0442043b043e04360435043d043e04$$ENDHEX$$"'
//			where com_id in (:ll_com_id, :ll_correct_com_id)
//			using sqlca;	
//
//			ll_count_bad = ll_count_bad + 1
//			continue
//		end if
//	end if
//	// $$HEX10$$1e043a043e043d04470430043d04380435042000$$ENDHEX$$SYBASE-12631   $$HEX12$$11043e04330430043a043e04320441043a04380439042000$$ENDHEX$$30.01.2024

	// SYBASE-18766 $$HEX38$$1a043e044004400435043a044204380440043e0432043a04300420003e0441043d043e04320430043d0438044f04200034043b044f042000380437043c0435043d0435043d04380439042000$$ENDHEX$$ABogachenkov 11.02.2026
	ls_update_foundation_old = trim (nvl (dw_list.object.update_foundation[ll_row], ''))
	if ls_update_foundation_old <> '' and right (ls_update_foundation_old, 2) <> char(13) + char(10) then  &
		ls_update_foundation_old += char(13) + char(10)
	
	//SYBASE-7595
	if ls_state = "$$HEX19$$1e0441043d043e04320430043d04380435042000380437043c0435043d0435043d0438043904$$ENDHEX$$" then
		//$$HEX19$$1f0440043e04410442043e0420003c0435043d044f0435043c0420003f043e043b0435042000$$ENDHEX$$"$$HEX19$$1e0441043d043e04320430043d04380435042000380437043c0435043d0435043d0438043904$$ENDHEX$$", $$HEX17$$41044204300442044304410420003d0435042000420440043e043304300435043c04$$ENDHEX$$.	
		// SYBASE-18766 $$HEX38$$1a043e044004400435043a044204380440043e0432043a04300420003e0441043d043e04320430043d0438044f04200034043b044f042000380437043c0435043d0435043d04380439042000$$ENDHEX$$ABogachenkov 11.02.2026
		// li_add_base = 1 - $$HEX24$$34043e04310430043204380442044c0420003d043e0432043e04350420003e0441043d043e04320430043d0438043504$$ENDHEX$$, 0 - $$HEX21$$370430043c0435043d04380442044c042000410443044904350441044204320443044e04490435043504$$ENDHEX$$
		if li_add_base = 1 then
			//dw_list.object.update_foundation[ll_row] = ls_update_foundation_old + string (la_update_foundation)
			dw_list.object.update_foundation[ll_row] = parent.uf_set_update_foundation (ls_update_foundation_old, la_update_foundation, false)
		else
			dw_list.SetItem(ll_row, "update_foundation", la_update_foundation)
		end if
		dw_list.SetItem(ll_row, "update_user", sqlca.logid)
		ll_count = ll_count + 1
		lb_update = True	//$$HEX16$$21044204300442044304410420003d04350420003c0435043d044f0435043c04$$ENDHEX$$, $$HEX31$$3d043e0420003d043e0432044b04390420003a043e043c043c0435043d04420420003d04300434043e04200041043e044504400430043d04380442044c04$$ENDHEX$$.
		ll_row = dw_list.GetSelectedRow(ll_row)
		continue
	end if
	//$$HEX21$$1004200037043404350441044c0420003c0435043d044f0435043c042000410442043004420443044104$$ENDHEX$$
	ls_state_cur = dw_list.GetItemString(ll_row, "state")		//$$HEX30$$270438044204300435043c042000420435043a044304490438043904200041044204300442044304410420003a043e043c0438044104410438043804$$ENDHEX$$
	//if dw_list.GetItemString(ll_row, "state") <> ls_state then
	if ls_state_cur = ls_state then	 //$$HEX51$$150441043b0438042000320420003a043e043c04380441043804380420003804410445043e0434043d044b0439042000380420003a043e043d04350447043d044b0439042000410442043004420443044104200041043e0432043f043004340430044e044204$$ENDHEX$$, $$HEX26$$3c0435043d044f0442044c04200041044204300442044304410420003d0435042000420440043504310443043504420441044f04$$ENDHEX$$, $$HEX26$$3f0440043e04410442043e0420003f0440043e043f04430441043a04300435043c0420003a043e043c0438044104410438044e04$$ENDHEX$$.
		ll_count_bad = ll_count_bad + 1
		ll_row = dw_list.GetSelectedRow(ll_row)
		continue
	end if
	//$$HEX23$$170430043f0440043504420438043c04200041043c0435043d044304200041044204300442044304410430042000$$ENDHEX$$'$$HEX8$$120420003e0442044704350442043504$$ENDHEX$$'. $$HEX57$$1f0440043e0434043e043b04360435043d043804350420003e043f0435044004300446043804380420003e0437043d043004470430043504420420003f0435044004350445043e04340420003d043004200041043b043504340443044e04490443044e0420004104420440043e043a044304$$ENDHEX$$.
	if dw_list.GetItemString(ll_row, "state")  = 'R' then
		ll_result = MessageBox("$$HEX13$$21043c0435043d04300420004104420430044204430441043004$$ENDHEX$$", dw_list.GetItemString(ll_row, 1) + ": $$HEX7$$2104420430044204430441042000$$ENDHEX$$'$$HEX8$$120420003e0442044704350442043504$$ENDHEX$$' $$HEX21$$3d04350420003c043e04360435044204200031044b0442044c042000380437043c0435043d0435043d04$$ENDHEX$$.  $$HEX26$$1c043e0436043d043e04200040043004410444043e0440043c04380440043e043204300442044c0420003e044204470451044204$$ENDHEX$$." & 
							+ "~r~n$$HEX60$$1f0435044004350439044204380420003d043004200041043b043504340443044e04490443044e0420004104420440043e043a0443042000380420001f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d043804350420003e043f04350440043004460438043804$$ENDHEX$$?", & 
							Question!, YesNo!)
		if ll_result = 1 then
			ll_count_bad = ll_count_bad + 1
			ll_row = dw_list.GetSelectedRow(ll_row)
			continue
		else
			ll_count_bad = ll_count_bad + 1
			exit
		end if
	end if
	if uf_change_status_enabled(ls_state, ll_row) <> 1 then	//$$HEX49$$1f0440043e043204350440043a04300420003f0440043004320420003d0430042000380437043c0435043d04380435042000410442043004420443044104300420003a043e043c043804410441043804390420001004330435043d0442043e043204$$ENDHEX$$, $$HEX51$$3d0435043a043e0442043e0440044b04350420003e043f0435044004300446043804380420003c043e043304430442042000340435043b04300442044c04200042043e043b044c043a043e0420003f043e043b044c0437043e0432043004420435043b043804$$ENDHEX$$: 'EHKTOIR', 'KORYAYU'
		ll_count_bad = ll_count_bad + 1
		ll_row = dw_list.GetSelectedRow(ll_row)
		continue
	end if
	// SYBASE-19995  ABogachenkov 30.09.2026  $$HEX25$$180441043f044004300432043b0435043d043804350420003a043e043c043804410441043804390420003104350437042000$$ENDHEX$$AG_ID 
	// $$HEX19$$21044e043404300420003f043504400435043d0435044104200047043004410442044c042000$$ENDHEX$$SYBASE-12631 $$HEX27$$380437042000370430043a043e043c043c0435043d044204380440043e04320430043d043d043e0433043e04200032044b0448043504$$ENDHEX$$
	li_state_reversat = nvl (dw_list.GetItemNumber (ll_row, "state_reversat"), 0)   // $$HEX14$$21044204300442044304410420001a04120420003204200016041804$$ENDHEX$$
	if ls_state = 'A' and li_state_reversat = 2 then
		// 2 = $$HEX9$$1e0442043b043e04360435043d043e042000$$ENDHEX$$- $$HEX45$$34043e04310430043204380442044c042000370430043f0440043504420420003d04300420003f0435044004350432043e04340420003a043e043c04380441044104380438042000320420004104420430044204430441042000$$ENDHEX$$"$$HEX7$$1f04400438043d044f0442043e04$$ENDHEX$$", 
		//   $$HEX27$$43042000420430043a043804450420003a043e043c0438044104410438043904200032042000410442043e043b043104460435042000$$ENDHEX$$"$$HEX19$$1e0441043d043e04320430043d04380435042000380437043c0435043d0435043d0438044f04$$ENDHEX$$" $$HEX21$$370430043f0438044104300442044c0420003a043e043c043c0435043d04420430044004380439042000$$ENDHEX$$"$$HEX23$$1a04120420003204200016041804200041044204300442044304410420001e0442043b043e04360435043d043e04$$ENDHEX$$"
		
		dw_list.object.update_foundation[ll_row] = left ('$$HEX15$$1a0412042000320420001604180420004104420430044204430441042000$$ENDHEX$$"$$HEX8$$1e0442043b043e04360435043d043e04$$ENDHEX$$" '+ char(13) + char(10) + ls_update_foundation_old, 255)
		dw_list.SetItemStatus (ll_row, "update_foundation", Primary!, NotModified!)		// $$HEX22$$3e0431043d043e0432043b044f0442044c042000320420001104140420003d04350420003d04300434043e04$$ENDHEX$$
		
		ll_count_bad = ll_count_bad + 1
		ll_row = dw_list.GetSelectedRow (ll_row)
		continue
	end if
	
	//SYBASE-7595 $$HEX6$$1f0443043d043a0442042000$$ENDHEX$$3. 
	//$$HEX48$$150441043b043804200041044204300442044304410420003a043e043c043804410441043804380420003c0435043d044f043504420441044f042000410420001d043e0432044b04390420003d04300420001f04400438043d044f0442043e04$$ENDHEX$$, 
	if ls_state_cur = 'N' and ls_state = 'A' then
		ll_com_id = dw_list.GetItemNumber(ll_row, "com_id")			//$$HEX7$$270438044204300435043c042000$$ENDHEX$$ID $$HEX8$$3a043e043c0438044104410438043804$$ENDHEX$$
		ls_com_type = dw_list.GetItemString(ll_row, "com_type")		//$$HEX19$$270438044204300435043c042000420438043f0420003a043e043c0438044104410438043804$$ENDHEX$$

		// SYBASE-14327 $$HEX45$$14043e044004300431043e0442043a04300420003f0440043e043204350440043a04380420003e0420004104340430043d043d044b04450420003e0440043804330438043d0430043b0430044504200014042104200020002000$$ENDHEX$$03.07.2024   ABogachenkov   -->>
		// 
		// $$HEX4$$31044b043b043e04$$ENDHEX$$:
		//$$HEX89$$42043e04200034043b044f0420003a043e043c043804410441043804390420001004330435043d0442043004200038042000110440043e043a04350440043004200032043a043b044e044704300435043c0420003f0440043e043204350440043a04430420003e0440043804330438043d0430043b043004200034043e0433043e0432043e044004300420003f043e0441044004350434043d0438043a043004200038042000350433043e04200014042104$$ENDHEX$$.
//		select distinct update_foundation_new = 
//			case 
//				when ac.entity_id is Null then "<$$HEX22$$1d04350420003e043f0440043504340435043b0451043d0420001f043e0441044004350434043d0438043a04$$ENDHEX$$.>"
//				when aed.flag_not_used = 'Y' then "<$$HEX20$$1f043e0441044004350434043d0438043a0420003d04350430043a044204380432043d044b043904$$ENDHEX$$.>" 
//				else 
//				  case  
//						when ac.com_type not in ('A', 'B') then "<$$HEX21$$1f04400438043d044f044204300420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$.>"	//"<$$HEX20$$1f0440043e043204350440044f0442044c0420001004140420003d04350420003d04300434043e04$$ENDHEX$$.>"
//						when eb.mis_ag_id is Null then "<$$HEX17$$120420003a043e043c043804410441043804380420003d0435044204200010041404$$ENDHEX$$.>"
//						when eb.state = '0' then "<$$HEX17$$1004140420003d04350420003004320442043e044004380437043e04320430043d04$$ENDHEX$$.>"
//						when eb.state = '3' then "<$$HEX32$$14043e0433043e0432043e0440042000410420003f043e0441044004350434043d0438043a043e043c04200040043004410442043e04400433043d0443044204$$ENDHEX$$.>"
//						when eb.state = '4' then "<$$HEX34$$14043e0433043e0432043e0440042000410420003f043e0441044004350434043d0438043a043e043c0420003d0435042000340435043904410442043204430435044204$$ENDHEX$$.>"
//						when eb.state = '1' and eb.in_original = 2 then "<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>"
//						when eb.state = '1' and ebds.in_original = 2 then "<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>"
//						when eb.state = '2' and eb.in_original = 2 then "<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>"
//						when eb.state = '2' and ebds.in_original = 2 then "<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>"
//						when eb.state = '1' then "<$$HEX21$$1f04400438043d044f044204300420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$.>"
//						when eb.state = '2' then "<$$HEX21$$1f04400438043d044f044204300420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$.>"
//						else "<$$HEX20$$21044204300442044304410420001004140420003d04350438043704320435044104420435043d04$$ENDHEX$$.>"
//				  end  
//			end
//		INTO :ls_update_foundation_new
//		FROM dbo.ais_commission ac
//		LEFT JOIN dbo.ais_entity_data aed ON aed.entity_id = ac.entity_id and aed.date_to is Null
//		LEFT JOIN dbo.ais_entity_basis eb ON eb.mis_ag_id = ac.ag_id
//		LEFT JOIN dbo.ais_entity_basis ebds on ebds.master_ag_id = eb.ag_id and ebds.state = '1' and ebds.in_original = 2
//		WHERE ac.com_id = :ll_com_id
//		using sqlca;
		
		// $$HEX28$$420435043f04350440044c04200043044704380442044b043204300435043c0420003d04350420003b044e0431043e043504200014042104$$ENDHEX$$, $$HEX27$$3004200041043e043e04420432043504420441044204320443044e044904350435042000430441043b043e04320438044f043c042000$$ENDHEX$$(SYBASE-14327):
		//
		// 1. $$HEX53$$340430044204300420003f043b0430044204350436043004200034043b044f0420003a043e043c043804410441043804380420003f043e043f0430043404300435044204200032042000410440043e043a04200034043504390441044204320438044f04200014042104$$ENDHEX$$,
		// 2. $$HEX12$$42043e043b044c043a043e04200014042104200041042000$$ENDHEX$$basis_type_id = 73 - $$HEX49$$14043e043f043e043b043d043804420435043b044c043d043e043504200041043e0433043b043004480435043d043804350420003d0430042000380437043c0435043d0435043d04380435042000420430044004380444043e04320420001a041204$$ENDHEX$$
		// 3. $$HEX16$$3f0440043e04340443043a0442042000320420003f043e043b04380441043504$$ENDHEX$$, $$HEX49$$3f043e0420003a043e0442043e0440043e043c04430420003f043e044104420443043f0438043b0420003f043b043004420435043604200041043e0432043f04300434043004350442042000410420003f0440043e04340443043a0442043e043c04$$ENDHEX$$, $$HEX29$$43043a043004370430043d043d044b043c04200032042000220430044004380444043004450420001a041204200034043b044f04200014042104$$ENDHEX$$
		
//		select distinct update_foundation_new = 
//			case 
//				when ac.entity_id is Null then "<$$HEX22$$1d04350420003e043f0440043504340435043b0451043d0420001f043e0441044004350434043d0438043a04$$ENDHEX$$.>"
//				when aed.flag_not_used = 'Y' then "<$$HEX20$$1f043e0441044004350434043d0438043a0420003d04350430043a044204380432043d044b043904$$ENDHEX$$.>" 
//				else 
//				  case  
//						when ac.com_type not in ('A', 'B') then "<$$HEX21$$1f04400438043d044f044204300420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$.>"
//						when eb.mis_ag_id is Null then "<$$HEX17$$120420003a043e043c043804410441043804380420003d0435044204200010041404$$ENDHEX$$.>"
//						when eb.state = '0' then "<$$HEX17$$1004140420003d04350420003004320442043e044004380437043e04320430043d04$$ENDHEX$$.>"
//						when eb.state = '3' then "<$$HEX32$$14043e0433043e0432043e0440042000410420003f043e0441044004350434043d0438043a043e043c04200040043004410442043e04400433043d0443044204$$ENDHEX$$.>"
//						when eb.state = '4' then "<$$HEX34$$14043e0433043e0432043e0440042000410420003f043e0441044004350434043d0438043a043e043c0420003d0435042000340435043904410442043204430435044204$$ENDHEX$$.>"
//						when eb.state in ('1','2') and eb.in_original = 2 then "<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>"
//						when eb.state in ('1','2') and ebds.in_original = 2 then "<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>"
//						when eb.state in ('1','2') then "<$$HEX21$$1f04400438043d044f044204300420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$.>"
//						else "<$$HEX20$$21044204300442044304410420001004140420003d04350438043704320435044104420435043d04$$ENDHEX$$.>"
//				  end  
//			end
//		  into :ls_update_foundation_new
//		  from dbo.ais_commission ac
//			left join dbo.ais_entity_data aed ON aed.entity_id = ac.entity_id and aed.date_to is Null
//			left join dbo.ais_entity_basis eb ON eb.mis_ag_id = ac.ag_id
//			left join dbo.ais_entity_basis ebds on ebds.master_ag_id = eb.ag_id and ebds.state = '1' and ebds.in_original = 2 
//			                and ac.paym_date between ebds.date_from and ebds.date_to and ebds.basis_type_id = 73
//                         and exists (select 1 from dbo.ais_entity_basis_tariff trf 
//								              where trf.ag_id = ebds.ag_id 
//												    and trf.product_id = dbo.fn_get_product_id_from_policy (ac.system,  ac.os_policy_id, ac.ais_policy_id ))
//		 where ac.com_id = :ll_com_id ;

		// $$HEX34$$1e0444043e0440043c0438043c04200041043a04400438043f044204200032044b044804350420003204200032043804340435042000440443043d043a04460438043804$$ENDHEX$$, $$HEX1$$4204$$ENDHEX$$.$$HEX1$$3a04$$ENDHEX$$. $$HEX28$$380441043f043e043b044c04370443043504420441044f0420003d043504200042043e043b044c043a043e04200037043404350441044c04$$ENDHEX$$:
		
		select dbo.fn_ais_check_original_ag4comm (:ll_com_id) into :ls_update_foundation_new from (select 'One' as 'X') T ;
		// <<--
		
		if sqlca.sqlcode <> 0 then
			//$$HEX25$$1e044804380431043a043004200032044b043f043e043b043d0435043d0438044f042000370430043f0440043e0441043004$$ENDHEX$$, $$HEX16$$3d0430042000320441044f043a0438043904200041043b044304470430043904$$ENDHEX$$.
			MessageBox ("$$HEX17$$180437043c0435043d0435043d043804350420004104420430044204430441043004$$ENDHEX$$", "$$HEX36$$1e044804380431043a04300420003f043e043b044304470435043d0438044f042000340430043d043d044b04450420003f043e0420003a043e043c04380441044104380438042000$$ENDHEX$$com_id = " + string (ll_com_id) + &
			            ": ~nfn_ais_check_original_ag4comm ~n" + sqlca.sqlerrtext)	
			ll_count_bad = ll_count_bad + 1
			
		else	//$$HEX10$$120441045104200045043e0440043e0448043e04$$ENDHEX$$, $$HEX19$$3f0440043e0434043e043b043604300435043c04200040043004370433043e0432043e044004$$ENDHEX$$.
			//$$HEX36$$1f0440043e0432043504400438043c04200040043504370443043b044c0442043004420420003a043e043d04420440043e043b044f0420003a043e043c0438044104410438043804$$ENDHEX$$
			if ls_update_foundation_new = "<$$HEX21$$1f04400438043d044f044204300420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$.>" then //$$HEX10$$120441045104200045043e0440043e0448043e04$$ENDHEX$$, $$HEX19$$3f0440043e0434043e043b043604300435043c04200040043004370433043e0432043e044004$$ENDHEX$$.
				// SYBASE-18766 $$HEX38$$1a043e044004400435043a044204380440043e0432043a04300420003e0441043d043e04320430043d0438044f04200034043b044f042000380437043c0435043d0435043d04380439042000$$ENDHEX$$ABogachenkov 11.02.2026
				// li_add_base = 1 - $$HEX24$$34043e04310430043204380442044c0420003d043e0432043e04350420003e0441043d043e04320430043d0438043504$$ENDHEX$$, 0 - $$HEX21$$370430043c0435043d04380442044c042000410443044904350441044204320443044e04490435043504$$ENDHEX$$
				if li_add_base = 1 then
					//ls_update_foundation_new = ls_update_foundation_old + string (la_update_foundation)
					ls_update_foundation_new = parent.uf_set_update_foundation (ls_update_foundation_old, la_update_foundation, false)
				else
					ls_update_foundation_new = la_update_foundation
				end if
				dw_list.SetItem (ll_row, "state", ls_state)
				ll_count = ll_count + 1
				
			else	//$$HEX3$$270442043e04$$ENDHEX$$-$$HEX34$$42043e0420003d04350420003d044004300432043804420441044f0420003c043d0435042000320420004d0442043e04390420003a043e043c0438044104410438043804$$ENDHEX$$, $$HEX21$$41044204300442044304410420003f043e043a04300420003d04350420003c0435043d044f0435043c04$$ENDHEX$$.
				//$$HEX25$$1f0440043e0432043504400438043c04200041043e04410442043e044f043d0438043504200044043b043004330430042000$$ENDHEX$$"$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$"
				if ls_update_foundation_new = "<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>" or ls_update_foundation_new = "<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>" then
					if cbx_ignore_original.checked then 	//$$HEX17$$1f044204380447043a04300420003f043e0441044204300432043b0435043d043004$$ENDHEX$$, $$HEX18$$380433043d043e04400438044004430435043c0420003e044804380431043a0438042000$$ENDHEX$$"<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>" $$HEX2$$38042000$$ENDHEX$$"<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>"
																		//$$HEX7$$32043c043504410442043e042000$$ENDHEX$$"<$$HEX9$$1e0440043804330438043d0430043b042000$$ENDHEX$$XX $$HEX7$$3d04350420004104340430043d04$$ENDHEX$$.>" $$HEX6$$3f043804480435043c042000$$ENDHEX$$<$$HEX10$$1a04120420003f04400438043d044f0442043004$$ENDHEX$$, $$HEX12$$3d043e0420003e0440043804330438043d0430043b042000$$ENDHEX$$XX $$HEX7$$3d04350420004104340430043d04$$ENDHEX$$.>
						ls_update_foundation_new = "<$$HEX10$$1a04120420003f04400438043d044f0442043004$$ENDHEX$$, $$HEX3$$3d043e042000$$ENDHEX$$" + Replace (ls_update_foundation_new, 1, 2, "$$HEX1$$3e04$$ENDHEX$$")
						dw_list.SetItem (ll_row, "state", ls_state)
						ll_count = ll_count + 1
					else
						ll_count_bad = ll_count_bad + 1
						lb_update = True	//$$HEX16$$21044204300442044304410420003d04350420003c0435043d044f0435043c04$$ENDHEX$$, $$HEX31$$3d043e0420003d043e0432044b04390420003a043e043c043c0435043d04420420003d04300434043e04200041043e044504400430043d04380442044c04$$ENDHEX$$.
					end if
					
				else	//$$HEX39$$14043b044f0420003404400443043304380445042000320430044004380430043d0442043e04320420003e0441044204300432043b044f0435043c0420003a0430043a04200031044b043b043e04$$ENDHEX$$. $$HEX39$$180433043d043e04400438043c0420004d044204380420003e044804380431043a0438042000380420003f04400438043d0438043c04300435043c0420003a043e043c0438044104410438044e04$$ENDHEX$$.
					ll_count = ll_count + 1
					//$$HEX20$$18043b04380420003d04350420003c0435043d044f0435043c042000410442043004420443044104$$ENDHEX$$
					//ll_count_bad = ll_count_bad + 1
					dw_list.SetItem (ll_row, "state", ls_state)
					
					lb_update = True	//$$HEX26$$14043004360435042000350441043b043804200021044204300442044304410420003d04350420003c0435043d044f0435043c04$$ENDHEX$$, $$HEX31$$3d043e0420003d043e0432044b04390420003a043e043c043c0435043d04420420003d04300434043e04200041043e044504400430043d04380442044c04$$ENDHEX$$.
				end if
				// SYBASE-18766 $$HEX38$$1a043e044004400435043a044204380440043e0432043a04300420003e0441043d043e04320430043d0438044f04200034043b044f042000380437043c0435043d0435043d04380439042000$$ENDHEX$$ABogachenkov 11.02.2026
				// $$HEX6$$34043b0438043d0430042000$$ENDHEX$$update_foundation $$HEX20$$3d043504200034043e043b0436043d04300420003f044004350432044b044804300442044c042000$$ENDHEX$$255 $$HEX8$$410438043c0432043e043b043e043204$$ENDHEX$$
				ls_update_foundation_new = left (Trim (ls_update_foundation_new + " " + la_update_foundation), 255)
				if li_add_base = 1 then
					ls_update_foundation_new = parent.uf_set_update_foundation (ls_update_foundation_old, ls_update_foundation_new, true)
				end if
			end if
		end if
	else 
		//$$HEX51$$150441043b043804200041044204300442044304410420003a043e043c043804410441043804380420003c0435043d044f043504420441044f0420003d0435042000410420001d043e0432044b04390420003d04300420001f04400438043d044f0442043e04$$ENDHEX$$, $$HEX41$$3d0438043a0430043a0438044504200034043e043f043e043b043d043804420435043b044c043d044b04450420003f0440043e043204350440043e043a0420003d0435042000340435043b04300435043c04$$ENDHEX$$.
		// SYBASE-18766 $$HEX38$$1a043e044004400435043a044204380440043e0432043a04300420003e0441043d043e04320430043d0438044f04200034043b044f042000380437043c0435043d0435043d04380439042000$$ENDHEX$$ABogachenkov 11.02.2026
		if li_add_base = 1 then
			//ls_update_foundation_new = ls_update_foundation_old + string (la_update_foundation)
			ls_update_foundation_new = parent.uf_set_update_foundation (ls_update_foundation_old, la_update_foundation, false)
		else
			ls_update_foundation_new = la_update_foundation
		end if
		dw_list.SetItem (ll_row, "state", ls_state)
		ll_count = ll_count + 1
	end if
	
	//$$HEX31$$21044204300442044304410420003c044b042000430436043504200033043404350420003d04300434043e0420003f043e043c0435043d044f043b043804$$ENDHEX$$, $$HEX34$$420435043f04350440044c042000370430043f043804480435043c0420003a043e043c043c0435043d04420430044004380439042000320420003f043e043b0435042000$$ENDHEX$$update_foundation
	dw_list.SetItem (ll_row, "update_foundation", ls_update_foundation_new)
	dw_list.SetItem (ll_row, "update_user", sqlca.logid)
	ll_row = dw_list.GetSelectedRow (ll_row)
LOOP

if ll_count > 0 or lb_update then 
	if dw_list.Event pfc_update (true, false) = 1 then
		sqlca.of_commit ()
		dw_list.ResetUpdate ()
		if ls_state = "$$HEX19$$1e0441043d043e04320430043d04380435042000380437043c0435043d0435043d0438043904$$ENDHEX$$" then
			MessageBox ("$$HEX15$$180437043c0435043d0435043d043804350420003f043e043b044f042000$$ENDHEX$$'$$HEX19$$1e0441043d043e04320430043d04380435042000380437043c0435043d0435043d0438043904$$ENDHEX$$'", "$$HEX9$$180437043c0435043d0435043d043e042000$$ENDHEX$$, $$HEX5$$4104420440043e043a04$$ENDHEX$$: " + string(ll_count) + "~r~n$$HEX11$$1d0435042000380437043c0435043d0435043d043e04$$ENDHEX$$, $$HEX5$$4104420440043e043a04$$ENDHEX$$: " + string(ll_count_bad))	
		else
			MessageBox ("$$HEX26$$180437043c0435043d0435043d04380435042000410442043004420443044104300420003a043e043c0438044104410438043904$$ENDHEX$$", "$$HEX14$$180437043c0435043d0435043d042000410442043004420443044104$$ENDHEX$$, $$HEX5$$4104420440043e043a04$$ENDHEX$$: " + string(ll_count) + "~r~n$$HEX17$$1d0435042000380437043c0435043d0435043d042000410442043004420443044104$$ENDHEX$$, $$HEX5$$4104420440043e043a04$$ENDHEX$$: " + string(ll_count_bad))	
		end if
	else
		ls_error = sqlca.sqlerrtext
		sqlca.of_RollBack ()

		MessageBox ("$$HEX17$$180437043c0435043d0435043d043804350420004104420430044204430441043004$$ENDHEX$$", "$$HEX24$$1e044804380431043a0430042000380437043c0435043d0435043d0438044f0420004104420430044204430441043004$$ENDHEX$$:~r" + ls_error)	
	end if

end if

return 0
end event

type st_state from statictext within w_middleman_commission_b2b
integer x = 1623
integer y = 2012
integer width = 183
integer height = 52
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = "$$HEX6$$210442043004420443044104$$ENDHEX$$"
boolean focusrectangle = false
end type

type cb_close from u_cb_cancel within w_middleman_commission_b2b
integer x = 4489
integer y = 1988
integer width = 379
integer height = 100
integer taborder = 120
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "     $$HEX7$$170430043a0440044b0442044c04$$ENDHEX$$"
end type

type cb_filter from u_cb_applyfilter within w_middleman_commission_b2b
integer x = 4055
integer y = 20
integer width = 370
integer height = 100
integer taborder = 10
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "     $$HEX5$$1d043004390442043804$$ENDHEX$$"
boolean default = true
boolean ib_closeparentwindow = false
end type

event constructor;call super::constructor;idw_parent = dw_filter
end event

event clicked;// ************************************************
//Modified: 	28.12.2021	by: Gronskiy
//     What: SYBASE-9039 $$HEX74$$21043e043704340430043d0438043504200041043f044004300432043e0447043d0438043a0430042000ab0010043404400435044104300420003f043e043404400430043704340435043b0435043d0438043904200034043b044f04200041043e044504400430043d0435043d0438044f04200030043a0442043e04320420003204200044043e0440043c043004420435042000$$ENDHEX$$PDF $$HEX49$$38043b04380420002d043a04410435043b044c04bb00200034043b044f0420003f043e0441044004350434043d0438043a043e04320420004104200040043e043b044c044e042000110440043e043a04350440042000320420001004180421042000$$ENDHEX$$
// ************************************************
long		ll_intermediary_id
long		ll_row
boolean	lb_protected, lb_TempDelete = False
string		ls_protected, ls_dataobject
string 	ls_filter_agent, ls_com_type, ls_mid_name, ls_modify, ls_filetr_cb, ls_agent_type, ls_w, ls_sql, ls_generation_point=''
integer	li_com_type
datawindowchild ldw_period, ldw_dep

dw_filter.AcceptText()

ls_com_type = dw_filter.GetItemString(1, "com_type")		//$$HEX14$$220438043f0420003f043e0441044004350434043d0438043a043004$$ENDHEX$$
//$$HEX14$$1f043e043b044f04200032042000440438043b044c04420440043504$$ENDHEX$$: $$HEX15$$220438043f0420003f043e0441044004350434043d0438043a0430042000$$ENDHEX$$("com_type"); $$HEX10$$220438043f0420001004330435043d0442043004$$ENDHEX$$/$$HEX8$$110440043e043a043504400430042000$$ENDHEX$$("agent_type")

//$$HEX55$$21043e043e044204320435044204410442043204380435042000310443043a04320420003804200047043804410435043b04200032042000420438043f04350420003f043e0441044004350434043d0438043a04300420003f043e0420004204300431043b043804460435042000$$ENDHEX$$ais_cat_entity_type
//					"com_type"			
//entity_type_id	entity_type_code	entity_type_name
//1					A						$$HEX5$$1004330435043d044204$$ENDHEX$$
//2					B						$$HEX6$$110440043e043a0435044004$$ENDHEX$$
//3					S						$$HEX8$$1f0440043e0434043004320435044604$$ENDHEX$$
//4					E						$$HEX9$$21043e0442044004430434043d0438043a04$$ENDHEX$$
		
//choose case ls_com_type	
//	case "A"
//		li_com_type = 1	//$$HEX5$$1004330435043d044204$$ENDHEX$$
//	case "B"
//		li_com_type = 2	//$$HEX6$$110440043e043a0435044004$$ENDHEX$$
//	case "S"
//		li_com_type = 3	//$$HEX8$$1f0440043e0434043004320435044604$$ENDHEX$$
//	case "E"
//		li_com_type = 4	//$$HEX9$$21043e0442044004430434043d0438043a04$$ENDHEX$$
//	case "%"
//		li_com_type = -1	//$$HEX3$$120441043504$$ENDHEX$$
//end choose

ls_agent_type = dw_filter.GetItemString(1, "agent_type")	//$$HEX10$$220438043f0420003004330435043d0442043004$$ENDHEX$$: $$HEX2$$24041b04$$ENDHEX$$, $$HEX2$$18041f04$$ENDHEX$$, $$HEX3$$2e041b042000$$ENDHEX$$
dw_list.of_write_layout()
dw_filter.object.insurant[1] = get_find_value(nvl(dw_filter.object.insurant[1],''),cbx_full.checked)
dw_filter.AcceptText()
if dw_filter.getItemNumber( 1, "one_list" ) = 0 then
	//if dw_filter.GetItemString(1, "com_type") = "A" then
	if ls_com_type = "A" then
		ll_intermediary_id = dw_filter.GetItemDecimal(1, "agent_id")
		ls_dataobject = "d_agent_commission_list"
		cbx_null.checked = TRUE
	//elseif dw_filter.GetItemString(1, "com_type") = "S" then
	elseif ls_com_type = "S" then
		ll_intermediary_id = dw_filter.GetItemDecimal(1, "sale_id")
		ls_dataobject = "d_sale_commission_list"
		cbx_null.checked = FALSE
	//elseif dw_filter.GetItemString(1, "com_type") = "B" then
	elseif ls_com_type = "B" then
		ll_intermediary_id = dw_filter.GetItemDecimal(1, "broker_id")
		ls_dataobject = "d_broker_commission_list"
		cbx_null.checked = TRUE
	//elseif dw_filter.GetItemString(1, "com_type") = "E" then
	elseif ls_com_type = "E" then
		ll_intermediary_id = dw_filter.GetItemDecimal(1, "sale_id")
		ls_dataobject = "d_employee_commission_list"
		cbx_null.checked = FALSE
	else
		SetNull(ll_intermediary_id)
		ls_dataobject = ""
		cbx_null.checked = TRUE
		
		//ll_intermediary_id = dw_filter.GetItemDecimal(1, "agent_id")
		//ls_dataobject = "d_all_commission_list"
		MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!", "$$HEX48$$14043b044f04200032044104350445042000420438043f043e04320420003f043e0441044004350434043d0438043a043e04320420003d04300434043e04200032043a043b044e044704380442044c0420003f044204380447043a0443042000$$ENDHEX$$'$$HEX11$$1e04340438043d04200041043f04380441043e043a04$$ENDHEX$$'.")
		return 1
	end if
else
		//$$HEX15$$150441043b04380420003f044204380447043a04300420003d0430042000$$ENDHEX$$cbx_full $$HEX14$$3d043504200043044104420430043d043e0432043b0435043d043004$$ENDHEX$$, $$HEX11$$380441043f043e043b044c043704430435043c042000$$ENDHEX$$"d_all_commission_list" $$HEX26$$34043b044f04200032044104350445042000420438043f043e04320420003f043e0441044004350434043d0438043a043e043204$$ENDHEX$$.
		//$$HEX12$$150441043b0438042000320420003f043e043b0435042000$$ENDHEX$$"$$HEX14$$220438043f0420003f043e0441044004350434043d0438043a043004$$ENDHEX$$" (ls_com_type) $$HEX32$$43043a043004370430043d0420003a043e043d043a044004350442043d044b0439042000420438043f0420003f043e0441044004350434043d0438043a043004$$ENDHEX$$, ll_intermediary_id $$HEX28$$31044304340435043c042000470438044204300442044c0420003804370420003d04430436043d043e0433043e0420003f043e043b044f04$$ENDHEX$$.
		choose case ls_com_type
			case "A"
				ll_intermediary_id = dw_filter.GetItemDecimal(1, "agent_id")
			case "B"
				ll_intermediary_id = dw_filter.GetItemDecimal(1, "broker_id")
			case "S"
				ll_intermediary_id = dw_filter.GetItemDecimal(1, "sale_id")
			case "E"
				ll_intermediary_id = dw_filter.GetItemDecimal(1, "sale_id")
			case else		//$$HEX19$$1204410435042000420438043f044b0420003f043e0441044004350434043d0438043a043004$$ENDHEX$$
				SetNull(ll_intermediary_id)
		end choose
		ls_dataobject = "d_all_commission_list"
		cbx_null.checked = TRUE
end if
/////////////////////////////////////////////////////
//AIS-160
/////////////////////////////////////////////////////
if ls_com_type = 'A' or ls_com_type = 'B' then 
	if nvl(dw_filter.object.agent_type[1],'') <>'' then
		ls_filter_agent = " if(isNull(agent_type), '', agent_type) = '" + nvl(dw_filter.object.agent_type[1], '') + "'"
	else
		ls_filter_agent = ''
	end if	
else
	if is_filter_agent <> '' then
		dw_filter.object.agent_type[1] = ''
		ls_filter_agent = ''
	end if
end if	
//if ls_filter_agent <> is_filter_agent then
//dw_list.setfilter( ls_filter_agent + is_filter_null )
//dw_list.filter( )
is_filter_agent  = ls_filter_agent
//end if
///////////////////////////////////////////////////////////
is_filter_dep = ''

//$$HEX58$$3e043f0440043504340435043b0435043d043804350420003f043e043b043d043e04390420004104420440043e043a0438042000440438043b044c0442044004300420004104200043044704510442043e043c042000320441043504450420003f043004400430043c043504420440043e043204$$ENDHEX$$
//of_dwlist_filter_define()

if dw_list.DataObject <> ls_dataobject then
	dw_list.DataObject = ls_dataobject
	dw_list.SetTransObject(sqlca)
	dw_list.of_read_layout()
	cbx_all_base.checked=false		// SYBASE-18766 ABogachenkov 11.02.2026
	
	if gnv_app.ib_cb_audit then
		//ls_modify ="update_foundation.visible='0' agr_agreement.visible='0'  percent_max.visible='0'"
				ls_modify ="update_foundation.visible='0' agr_agreement.visible='0'  percent_max.visible='0' state.visible='0' rep_number.visible='0' rep_state.visible='0' rep_date.visible='0' policy_new.visible='0' report_name.visible='0' reestr_date.visible='0' pp_sum.visible='0' pp_currency.visible='0' update_user.visible='0' link_user.visible='0' link_datetime.visible='0'  com_id.visible='0' paym_info.visible='0' purpose.visible='0' comp_multidrive.visible='0' comment.visible='0' correct.visible='0' bill_status.visible='0'"
		
		if dw_list.dataobject = "d_agent_commission_list" or  dw_list.dataobject = "d_all_commission_list" then
			ls_modify +=" compute_b2b.visible='0'"
		end if	
		dw_list.modify(ls_modify)
		 ls_filetr_cb = is_filter_agent +" (state in ('N','A','R')) "
		 dw_list.setfilter(ls_filetr_cb)
		 //SYBASE-17830 2025-09-25 SerdyAn 
		dw_list.Object.recep_name.Visible = 0
		dw_list.Object.dep_full_name.Visible = 0
		dw_list.Object.state_reversat.Visible = 0
	end if	
end if


dw_filter.SetItem(1, "intermediary_id" , ll_intermediary_id)
IF nvl(ll_intermediary_id, 0) > 0 THEN
	dw_filter.SetItem(1, "mid_name" , '%')
ELSE
	ls_mid_name = TRIM(sle_mid_name.Text)
	if nvl(ls_mid_name, '') = '' THEN ls_mid_name = '%'
	dw_filter.SetItem(1, "mid_name" ,ls_mid_name)
END IF	

lb_protected = TRUE 			// $$HEX25$$370430043f0440043504420420003d04300420003b044e0431044b0435042000380437043c0435043d0435043d0438044f04$$ENDHEX$$
ls_protected = "1"

//------------------------------------------------------------------------------------
// SYBASE-3175 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 26.11.2015 $$HEX12$$23043604350420003d04350420003d04430436043d043e04$$ENDHEX$$
//------------------------------------------------------------------------------------
//IF nvl(dw_filter.GetItemDecimal(1, "company_id"), -1) <> -1 THEN
//	if dw_filter.GetChild("period_id", ldw_period) = 1 then
//		ll_row = ldw_period.GetRow()
//		if ll_row > 0 then
//			if ldw_period.GEtItemDecimal(ll_row, "period_state_id") <>5 then		// $$HEX18$$41044204300442044304410420003e0442043b043804470435043d0420003e0442042000$$ENDHEX$$"$$HEX6$$170430043a0440044b044204$$ENDHEX$$"
//				lb_protected = FALSE
//				ls_protected = "0"
//			end if
//		else
//			MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX22$$1d043504420420004004300441044704350442043d044b04450420003f043504400438043e0434043e043204$$ENDHEX$$")
//			return 0
//		end if
//	end if
//ELSE
//	lb_protected = FALSE 			// $$HEX25$$370430043f0440043504420420003d04300420003b044e0431044b0435042000380437043c0435043d0435043d0438044f04$$ENDHEX$$
//	ls_protected = "0"
//	
//END IF
lb_protected = FALSE 			// $$HEX25$$370430043f0440043504420420003d04300420003b044e0431044b0435042000380437043c0435043d0435043d0438044f04$$ENDHEX$$
ls_protected = "0"
//------------------------------------------------------------------------------------


// $$HEX59$$170430043f0440043504420420003d043004200040043504340430043a044204380440043e04320430043d0438043504200034043b044f042000320441043504450420003a0440043e043c0435042000300434043c0438043d0430042000380420003e043f0435044004300442043e0440043e043204$$ENDHEX$$
if gnv_app.is_role = 'sale' or gnv_app.is_role = 'agent'  or gnv_app.is_role = 'sale_manager' or gnv_app.is_role = 'agent_manager'  then
	lb_protected = TRUE
	ls_protected = "1"
end if

if lb_protected then
	dw_list.Modify("upd_com_percent.Protect=1" )
	dw_list.Modify("state.Protect=1" )
	dw_list.Modify("update_foundation.Protect=1" )
end if

cb_state.enabled = (NOT lb_protected) and (gnv_app.ib_admin_role   or gnv_app.ib_operator_role or gnv_app.ib_b2b_role)
cb_save.enabled = (NOT lb_protected) and (gnv_app.ib_admin_role   or gnv_app.ib_operator_role or gnv_app.ib_b2b_role)
cb_delete.enabled = (NOT lb_protected) and (gnv_app.ib_admin_role   or gnv_app.ib_operator_role )
cb_report.enabled = (NOT lb_protected) and (gnv_app.ib_admin_role   or gnv_app.ib_operator_role or gnv_app.ib_b2b_role)

dw_filter.inv_parmlinkage.of_setparmvalue( 'is_our_subj_all', is_id_filial)
dw_filter.inv_parmlinkage.of_setparmvalue("department_list",is_id_department)		// SYBASE-4709 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 15-03-2018 $$HEX33$$1c043d043e043604350441044204320435043d043d044b043904200032044b0431043e04400420003f043e043404400430043704340435043b0435043d0438043904$$ENDHEX$$
dw_filter.inv_parmlinkage.of_setparmvalue( "agent_type", ls_agent_type)
cbx_null.post event clicked()

//<!-- SYBASE-9039
// $$HEX27$$150441043b043804200032044b043104400430043d04300420003e043f04460438044f042000440438043b044c044204400430042000$$ENDHEX$$"$$HEX3$$21043f044004$$ENDHEX$$.$$HEX8$$110440043e043a04350440043e043204$$ENDHEX$$", $$HEX24$$42043e04200032044b0437044b043204300435043c043e04390420003f0440043e044604350434044304400435042000$$ENDHEX$$usp_broker_commission_ex,
// $$HEX28$$41043e043704340430043d04380435043c0420003204400435043c0435043d043d043e04390420004204300431043b04380446044b042000$$ENDHEX$$#tmp_from_broker_ref, $$HEX53$$3f04350440043504340430043504420441044f04200043043a043004370430043d0438043504200032044b04320435044104420438042000340430043d043d044b043904200042043e043b044c043a043e0420003f043e042000310440043e043a043504400430043c04$$ENDHEX$$, $$HEX30$$320445043e0434044f0449043804450420003204200041043f044004300432043e0447043d0438043a042000310440043e043a04350440043e043204$$ENDHEX$$.
st_DateTest.visible = False
sqlca.autocommit = true
if 			dw_list.dataobject = 'd_broker_commission_list' 							 &
	and	of_get_describe_evaluate( dw_filter, 'from_broker_ref', 'Visible', 1 ) = '1'	 &
	and	nvl( long(dw_filter.object.from_broker_ref[1]), 0 ) = 1 then
		lb_TempDelete = True
		dw_filter.accepttext( )
		ls_generation_point = nvl( String(dw_filter.object.generation_point[1]), '' )
		ls_sql = 'create table #tmp_from_broker_ref(c int null, datecurrent datetime null )'
		execute immediate :ls_sql;
		
		If sqlca.sqlcode <> 0 Then
			MessageBox('$$HEX6$$1e044804380431043a043004$$ENDHEX$$', sqlca.sqlerrtext)
			return
		End If 	
		// SYBASE-17256  $$HEX1$$1204$$ENDHEX$$.$$HEX6$$270430043304300420002000$$ENDHEX$$2025-06-30 	$$HEX44$$270442043e0431044b0420003f044004350434043e044104420430043204380442044c04200032043e0437043c043e0436043d043e04410442044c0420004204350441044204380440043e04320430043d0438044f042000$$ENDHEX$$- $$HEX33$$340430044204430420004204350441044204380440043e04320430043d0438044f04200031043504400451043c0420003804370420004404300439043b0430042000$$ENDHEX$$golden.ini	
		// $$HEX11$$4204350441044204380440043e043204490438043a04$$ENDHEX$$, $$HEX29$$370430043f0438044104300432042000320420004404300439043b0420004204400435043104430435043c0443044e0420003404300442044304$$ENDHEX$$, $$HEX43$$3c043e0436043504420420003f0440043e04320435044004380442044c0420004004300431043e044204430420003f0440043e043304400430043c043c044b042000320420004d044204430420003404300442044304$$ENDHEX$$.
		ls_w =ProfileString ( 'golden.ini', 'broker_commission_list', 'DateCurrent', '' ) 
		if ls_w <> '' then 
			if IsDate( ls_w ) then
				st_DateTest.visible = True
				st_DateTest.text = ls_w + ' - $$HEX17$$340430044204300420004204350441044204380440043e04320430043d0438044f04$$ENDHEX$$'
				ls_sql = 'insert into  #tmp_from_broker_ref ( datecurrent ) Values (~'' + String( Date( ls_w), 'yyyy-mm-dd' ) + '~')'
				execute immediate :ls_sql;
				If sqlca.sqlcode <> 0 Then
					MessageBox('$$HEX6$$1e044804380431043a043004$$ENDHEX$$', sqlca.sqlerrtext)
					return
				End If 
			End if 
		End if
	End if
//-->
super::event clicked()

if lb_TempDelete Then 
		// SYBASE-17256  $$HEX1$$1204$$ENDHEX$$.$$HEX6$$270430043304300420002000$$ENDHEX$$2025-06-30 	$$HEX33$$150441043b0438042000200032042000440438043b044c044204400435042000200034043b044f042000420438043f0430042000310440043e043a04350440043004$$ENDHEX$$, $$HEX11$$31044b043b04200032044b043104400430043d042000$$ENDHEX$$"$$HEX3$$21043f044004$$ENDHEX$$.$$HEX8$$110440043e043a04350440043e043204$$ENDHEX$$"
		// $$HEX2$$42043e04$$ENDHEX$$, $$HEX6$$3f043e0441043b0435042000$$ENDHEX$$retrieve $$HEX48$$3d0430043a043b04300434044b043204300435043c042000440438043b044c0442044004200041043e0433043b04300441043d043e04200032044b043104400430043d043d043e043c044304200037043d043004470435043d0438044e042000$$ENDHEX$$"$$HEX6$$210440043e043a0420004404$$ENDHEX$$-$$HEX1$$4f04$$ENDHEX$$.$$HEX3$$3e0442044704$$ENDHEX$$." ( $$HEX29$$410440043e043a04200044043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043d043e044104420438042000$$ENDHEX$$)
		dw_list.Post event ue_filter_change( 'generation_point', ls_generation_point )
		ls_sql ='drop table #tmp_from_broker_ref'
		execute immediate :ls_sql;	
End if

sqlca.autocommit = false

if dw_list.DataObject = "d_sale_commission_list" or  dw_list.DataObject = "d_employee_commission_list" then	
	if dw_list.GetChild("ais_dep_id", ldw_dep) = 1 then
		ldw_dep.SetTransObject(sqlca)
		sqlca.AutoCommit = TRUE
		ll_row = ldw_dep.Retrieve(-1)
		sqlca.AutoCommit = FALSE
	end if
	//uf_populate_dddw(dw_list, "ais_dep_id", "DEP")
end if

parent.event ue_change_for_cb() //SYBASE-19051 $$HEX15$$1f0440043e043204350440043a0430042000260411042000200424042000$$ENDHEX$$2026 04.2026 20260317 Gronskiy

return 0
	
	
end event

type cb_save from u_cb_save within w_middleman_commission_b2b
integer x = 4091
integer y = 1988
integer width = 379
integer height = 100
integer taborder = 60
integer weight = 400
fontcharset fontcharset = russiancharset!
boolean enabled = false
string text = "      $$HEX9$$21043e044504400430043d04380442044c04$$ENDHEX$$"
boolean ib_closeparentwindow = false
end type

event constructor;call super::constructor;idw_parent = dw_list
end event

event clicked;//Overraid
choose case dw_list.dataobject 
	case 'd_agent_commission_list'	
//$$HEX26$$1f0440043e043204350440044f0435043c04200034043e044104420443043f0420003d04300420003e0442044704350442044b04$$ENDHEX$$
if gnv_app.ib_admin_role or gnv_app.ib_form_report then
	super::event clicked()
else
	MessageBox('$$HEX3$$100418042104$$ENDHEX$$2','$$HEX50$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d043004200040043504340430043a044204380440043e04320430043d043804350420003a043e043c0438044104410438043804$$ENDHEX$$')
end if	
case else
	super::event clicked()
end choose
end event

type cb_excel from u_cb within w_middleman_commission_b2b
integer x = 23
integer y = 1988
integer width = 357
integer height = 100
integer taborder = 20
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "      $$HEX6$$120420004404300439043b04$$ENDHEX$$"
end type

event clicked;call super::clicked;string ls_error
n_cst_golden lnv_golden
integer	li_res


IF dw_list.RowCount() < 1 THEN
	messagebox( "$$HEX12$$12044b0432043e0434042000320420004404300439043b04$$ENDHEX$$", "$$HEX19$$140430043d043d044b04350420003e04420441044304420441044204320443044e0442042000$$ENDHEX$$!!!!!" )
	RETURN
END IF

lnv_golden = CREATE n_cst_golden

li_res = lnv_golden.of_connect_excel( ls_error)

if li_res  = 1 then 
	li_res = lnv_golden.of_middleman_com_xls(dw_list, ls_error) 
end if

if li_res <> 1 then MessageBox("$$HEX12$$12044b0432043e0434042000320420004404300439043b04$$ENDHEX$$", ls_error)

destroy lnv_golden

end event

type cb_add from u_cb_add within w_middleman_commission_b2b
boolean visible = false
integer x = 4841
integer y = 2000
integer width = 334
integer height = 112
integer taborder = 130
integer weight = 400
fontcharset fontcharset = russiancharset!
boolean enabled = false
end type

event constructor;call super::constructor;idw_parent = dw_list
end event

type cb_delete from u_cb_delete within w_middleman_commission_b2b
integer x = 773
integer y = 1988
integer width = 357
integer height = 100
integer taborder = 140
integer weight = 400
fontcharset fontcharset = russiancharset!
boolean enabled = false
string text = "    $$HEX7$$2304340430043b04380442044c04$$ENDHEX$$"
end type

event constructor;call super::constructor;idw_parent = dw_list
end event

event clicked;long	ll_row

ll_row = dw_list.GetSelectedRow(0)
if ll_row <= 0 then ll_row = dw_list.GetRow()

if ll_row <= 0 then return 0

DO WHILE (ll_row > 0)
	if NOT IsNull(dw_list.GetItemDecimal(ll_row, "rep_id"))  then
		MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX21$$1d0435043b044c0437044f0420004304340430043b044f0442044c042000370430043f04380441043804$$ENDHEX$$, $$HEX19$$32043a043b044e04470435043d043d044b0435042000320420003e0442044704350442044b04$$ENDHEX$$!")
		return 0
	end if
	ll_row = dw_list.GetSelectedRow(ll_row)
LOOP


return super::event clicked()
end event

type dw_list from u_dw within w_middleman_commission_b2b
event ue_rmb_action ( integer ai_rmb_action )
event ue_filter_change ( string sclmn_name,  any avalue )
integer y = 992
integer width = 5486
integer height = 992
integer taborder = 70
string dataobject = "d_all_commission_list"
boolean hscrollbar = true
boolean ib_save_layout = true
end type

event ue_rmb_action;Int								li_count
Long							ll_row, ll_com_id, ll_period_id, ll_current_period_id, ll_r, ll_count
String							ls_com_type, ls_error

DataStore					lds_com
n_cst_renins_security 	lnv_renins_security


ll_row = this.GetSelectedRow(0)
if ll_row <= 0 then ll_row = this.GetRow() 
if ll_row <= 0 then return 

if ai_rmb_action = 1 then // $$HEX28$$1f04350440043504320435044104420438042000320420003e0442043a0440044b0442044b04390420003f043504400438043e0434042000$$ENDHEX$$

	ll_com_id = this.GEtItemDecimal(ll_row, "com_id")
	ll_period_id = nvl(this.GEtItemDecimal(ll_row, "period_id"), 0)
	ls_com_type = this.GetItemString(ll_row, "com_type")
	
	select max(pp.period_id) into :ll_current_period_id
	from  period_journal pp, ais_commission c
	where  pp.period_state_id = 1
	  and pp.period_type = :ls_com_type
	  and c.com_id = :ll_com_id
	  and pp.our_subj_id = c.our_subj_id 
	 using sqlca;
	 
	if sqlca.sqlcode <> 0 then
		MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX32$$1e044804380431043a04300420003f0435044004350432043e0434043004200032042000420435043a04430449043804390420003f043504400438043e043404$$ENDHEX$$:~r" + sqlca.sqlerrtext)
		return
	elseif nvl(ll_current_period_id, 0) <= 0 then
		MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX25$$1d04350420003d0430043904340435043d0420003e0442043a0440044b0442044b04390420003f043504400438043e043404$$ENDHEX$$" )
		return 
	end if
	
	ll_count = 0
	DO WHILE (ll_row > 0)
		
		if  IsNull(this.GEtItemDecimal(ll_row, "rep_id") ) then
			ll_com_id = this.GEtItemDecimal(ll_row, "com_id")
			ll_period_id = nvl(this.GEtItemDecimal(ll_row, "period_id"), 0)
			ls_com_type = this.GetItemString(ll_row, "com_type")
			
			select max(pp.period_id) into :ll_current_period_id
			from  period_journal pp, ais_commission c
			where  pp.period_state_id = 1
			  and pp.period_type = :ls_com_type
			  and c.com_id = :ll_com_id
			  and pp.our_subj_id = c.our_subj_id 
			 using sqlca;
			 
			if sqlca.sqlcode <> 0 then
				IF MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX32$$1e044804380431043a04300420003f0435044004350432043e0434043004200032042000420435043a04430449043804390420003f043504400438043e043404$$ENDHEX$$:~r" + sqlca.sqlerrtext + & 
									 "~r~r$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?", Question!, YesNo!) <> 1 THEN
					EXIT
				ELSE
					SetNull(ll_current_period_id)
				END IF
			elseif nvl(ll_current_period_id, 0) <= 0 then
				IF MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX25$$1d04350420003d0430043904340435043d0420003e0442043a0440044b0442044b04390420003f043504400438043e043404$$ENDHEX$$~r~r$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?", Question!, YesNo!) <> 1 THEN
					EXIT
				ELSE
					SetNull(ll_current_period_id)
				END IF			
			end if

			IF nvl(ll_current_period_id, -1) > 0 and ll_current_period_id <> ll_period_id then
				ll_count = ll_count + 1
				this.SetItem(ll_row, "period_id", ll_current_period_id)
			end if
		END IF
		ll_row = this.GetSelectedRow(ll_row)
		
	LOOP
	
	IF ll_count > 0 THEN
		if this.event pfc_update(TRUE, FALSE) <> 1 then
			ls_error = sqlca.sqlerrtext
			sqlca.of_rollback()
			MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX32$$1e044804380431043a04300420003f0435044004350432043e0434043004200032042000420435043a04430449043804390420003f043504400438043e043404$$ENDHEX$$:~r" + ls_error)
		else
			sqlca.of_commit()
		end if
	END IF
		
	
elseif ai_rmb_action = 2 then // $$HEX28$$210438043d04450440043e043d0438043704380440043e043204300442044c0420003f043e0441044004350434043d0438043a043e043204$$ENDHEX$$
	//$$HEX10$$1c0438044504300439043b043e04320420001004$$ENDHEX$$.$$HEX1$$2104$$ENDHEX$$. 11.08.2011 $$HEX2$$41043c04$$ENDHEX$$. $$HEX7$$3704300434043004470443042000$$ENDHEX$$SYBASE-333
	li_count = 0
	li_count = lnv_renins_security.check_access( 'SET_JOIN_SYNC_ENTITY',  ls_error)
	If ( li_count <= 0 ) Then
		MessageBox( '$$HEX6$$1e044804380431043a043004$$ENDHEX$$', '$$HEX43$$2304200012043004410420003d043504420420003f04400430043204200034043b044f04200034043e044104420443043f04300420003a042000340430043d043d043e043c04430420003f0443043d043a0442044304$$ENDHEX$$.~r~n' + ls_error)
		Return
	End If
	
	lds_com = CREATE datastore
	lds_com.DataObject = "d_ds_selected_com"
	
	DO WHILE (ll_row > 0)
		if nvl(this.GetItemDecimal(ll_row, "intermediary_id"), 0) <= 0 then
			ll_r = lds_com.InsertRow(0)
			lds_com.SetItem(ll_r, "com_id", dw_list.GEtItemDecimal(ll_row, "com_id"))
			lds_com.SetItem(ll_r, "num_agreement", dw_list.GEtItemString(ll_row, "num_agreement"))
		end if
		ll_row = this.GetSelectedRow(ll_row)
	LOOP
	
	if lds_com.rowcount() = 0 then
		MessageBox("$$HEX25$$210438043d04450440043e043d04380437043004460438044f0420003f043e0441044004350434043d0438043a043e043204$$ENDHEX$$", "$$HEX31$$12044104350420003f043e0441044004350434043d0438043a0438042000410438043d04450440043e043d0438043704380440043e04320430043d044b04$$ENDHEX$$")
	else
		dw_list.inv_parmlinkage.of_setselectwindow("w_middleman_sync", "w")
		dw_list.inv_parmlinkage.of_setparmvalue("ds_com", lds_com)
		
		dw_list.inv_parmlinkage.of_openselectwindow()
	end if

	destroy lds_com
end if
end event

event ue_filter_change(string sclmn_name, any avalue);String sValue, ls_filter, ls_FilterAdd

		ls_filter = of_dwlist_filter_define()
		choose case sclmn_name
			case 'generation_point'
				if this.dataobject = "d_broker_commission_list" then
					sValue = aValue
					choose case sValue
						case '$$HEX3$$120441043504$$ENDHEX$$'
							ls_FilterAdd = ''
						case '$$HEX3$$1d0435044204$$ENDHEX$$'
							ls_FilterAdd = 'generation_point = "$$HEX3$$1d0435044204$$ENDHEX$$"'
						case else
							ls_FilterAdd = 'generation_point = "' + sValue +'"'
					end choose
					if ls_FilterAdd <> '' then
							if trim(ls_filter ) <> '' then ls_filter += ' and '
							ls_filter += ls_FilterAdd
					End if
				Else
					return
				End if
			case Else
				return
		end choose
		this.setfilter(ls_filter)			
		this.filter()

		

end event

event constructor;call super::constructor;
of_setparmlinkage( true )
of_setrowmanager( true )
inv_parmlinkage.of_setlinkagetype( "list" )
this.of_SetSort(TRUE)
inv_sort.of_SetColumnHeader(TRUE)

this.of_SetRowSelect(TRUE)
inv_rowselect.of_SetStyle(2)


this.of_SetRowmanager(TRUE)

// Retrieve arguments

this.inv_parmlinkage.of_setparm("dep_id", -1,"retrieve")
this.inv_parmlinkage.of_setparm("report_type",1,"retrieve")
this.inv_parmlinkage.of_setparm("intermediary_id",-1,"retrieve")
//this.inv_parmlinkage.of_setparm("recep_name","%","retrieve")
this.inv_parmlinkage.of_setparm("recep_id","-1","retrieve")
this.inv_parmlinkage.of_setparm("insure_kind", "%","retrieve")
this.inv_parmlinkage.of_setparm("dep_all",0,"retrieve")
this.inv_parmlinkage.of_setparm("period_id",-1,"retrieve")
this.inv_parmlinkage.of_setparm("bad_report_type","%","retrieve")
this.inv_parmlinkage.of_setparm("system","%","retrieve")
this.inv_parmlinkage.of_setparm("policy_number","%","retrieve")
this.inv_parmlinkage.of_setparm("date_from",datetime(date('1900-01-01')),"retrieve")
this.inv_parmlinkage.of_setparm("date_to",datetime(today()),"retrieve")
this.inv_parmlinkage.of_setparm("state","%","retrieve")
this.inv_parmlinkage.of_setparm("company_id",gd_our_subj_id,"retrieve")
this.inv_parmlinkage.of_setparm("exclude_system", 0,"retrieve")
this.inv_parmlinkage.of_setparm("flag_official", 0,"retrieve")
this.inv_parmlinkage.of_setparm("insurant", '%',"retrieve")
this.inv_parmlinkage.of_setparm("b2b", '%',"retrieve")
this.inv_parmlinkage.of_setparm("rep_date_from",datetime(date('1900-01-01')),"retrieve")
this.inv_parmlinkage.of_setparm("rep_date_to",datetime(today()),"retrieve")
this.inv_parmlinkage.of_setparm("bill_status", '%',"retrieve")
this.inv_parmlinkage.of_setparm("com_id",-1,"dw,find")
//$$HEX16$$14043e0431043004320438043c0420003f043004400430043c04350442044004$$ENDHEX$$
this.inv_parmlinkage.of_setparm("is_our_subj_all", is_id_filial,"retrieve")
this.inv_parmlinkage.of_setparm("dep_ex",0,"retrieve")
this.inv_parmlinkage.of_setparm("rep_number", '%',"retrieve")
this.inv_parmlinkage.of_setparm("mid_name", '%',"retrieve")
this.inv_parmlinkage.of_setparm("agr_policy_number","%","retrieve")
this.inv_parmlinkage.of_setparm("all_files",0,"return")

// SYBASE-2766 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$, 11.03.2015. $$HEX40$$1e043f04420438043c04380437043004460438044f0420003f0440043e0446043504410441043e043204200044043e0440043c043804400432043e0430043d0438044f04200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$
// $$HEX53$$12043e0437043c043e0436043d043e04410442044c04200041043e04310438044004300442044c0420003a043e043c043804410441043804380420003f043e0420003e043f044004350434043b0435043d043d044b043c0420003f043b04300442043504360430043c04$$ENDHEX$$
this.inv_parmlinkage.of_setparm("payment_id",-1,"retrieve")
this.inv_parmlinkage.of_setparm("coll_id",-1,"retrieve")
//-----------
 //Sybase-3076 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 09.10.2015 $$HEX1$$3304$$ENDHEX$$
//$$HEX69$$14043e043104300432043b0435043d043e04200034043b044f04200032044b0431043e044004300420003f043e0441044004350434043d0438043a043e04320420003f043e0420003d0430043b043804470438044e04200038043d0434043804320438043404430430043b044c043d043e043904200044043e0440043c044b04200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$
this.inv_parmlinkage.of_setparm("id_act_template",-3,"retrieve")

// SYBASE-3175 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 27.11.2015 $$HEX26$$21043f043e0441043e04310420003d0430044704380441043b0435043d0438044f0420001a0412042000380420003a043e043b04$$ENDHEX$$-$$HEX10$$32043e042000370430043f043804410435043904$$ENDHEX$$
this.inv_parmlinkage.of_setparm("com_pay_type_id",-1,"retrieve")
this.inv_parmlinkage.of_setparm("return_row_count",0,"retrieve")

// SYBASE-4709 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 15-03-2018 $$HEX33$$1c043d043e043604350441044204320435043d043d044b043904200032044b0431043e04400420003f043e043404400430043704340435043b0435043d0438043904$$ENDHEX$$
this.inv_parmlinkage.of_setparm("department_list",is_id_department,"retrieve")

// SYBASE-5137 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2019-02-12 $$HEX17$$21044204300442044304410420003f043e0441044004350434043d0438043a043004$$ENDHEX$$
this.inv_parmlinkage.of_setparm("flag_not_used", '%',"retrieve")
//this.inv_parmlinkage.of_setparm("from_broker_ref", 0, "retrieve")

this.inv_parmlinkage.of_setparm("com_type", "%", "retrieve")		

//this.inv_parmlinkage.of_setparm("agent_id", -1, "")
//this.inv_parmlinkage.of_setparm("broker_id", -1, "")
//this.inv_parmlinkage.of_setparm("sale_id", -1, "")

// SYBASE-5543 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2019-06-05  $$HEX10$$1504340438043d044b043904200030043a044204$$ENDHEX$$-$$HEX12$$3e044204470435044204200034043b044f04200024041b04$$ENDHEX$$
//$$HEX32$$1e043f04460438044e0420003f043004400430043c04350442044004300420003e0441044204300432043b044f0435043c0420003f044304410442043e043904$$ENDHEX$$, $$HEX31$$3404300431044b0420003d043504200047043804420430043b0430043b043e0441044c04200037043d043004470435043d04380435042000380437042000$$ENDHEX$$dw_list $$HEX22$$3f0440043804200032044b0431043e044004350420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$.
this.inv_parmlinkage.of_setparm("agent_type", "", "")		
// SYBASE-7123 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2020-12-08  $$HEX41$$14043e043104300432043b044f0435043c0420003a04400438044204350440043804390420003d04300420003d0435043d0443043b04350432044b04350420003a043e043c04380441044104380438042000$$ENDHEX$$($$HEX20$$3d0443043b04350432044b04450420003d043e0432044b044504200031043e043b04350435042000$$ENDHEX$$70 000).
this.inv_parmlinkage.of_setparm("com_not_null", 0, "retrieve")




this.inv_parmlinkage.of_setdetailwindow("w_middleman_commission_card","w")


inv_rowmanager.of_setupdateondelete(true)
inv_rowmanager.of_setconfirmondelete(true)
inv_parmlinkage.of_setretrieveforreselect(TRUE)

end event

event doubleclicked;call super::doubleclicked;//// Check arguments
//if IsNull(xpos) or IsNull(ypos) or IsNull(row) or IsNull(dwo) then return
//
//if IsValid (inv_Sort) then inv_Sort.Event pfc_clicked ( xpos, ypos, row, dwo ) 
end event

event itemchanged;call super::itemchanged;decimal{2} ld_com_percent, ld_sum_rur

if row <= 0 then return 0

if dwo.name = "state" then
	if this.GetItemString(row, "state") = 'R' then
		MessageBox("$$HEX17$$180437043c0435043d0435043d043804350420004104420430044204430441043004$$ENDHEX$$", "$$HEX7$$2104420430044204430441042000$$ENDHEX$$'$$HEX8$$120420003e0442044704350442043504$$ENDHEX$$' $$HEX21$$3d04350420003c043e04360435044204200031044b0442044c042000380437043c0435043d0435043d04$$ENDHEX$$")
		return 2
	end if
	if uf_change_status_enabled(data, row) <> 1 then 
		MessageBox("$$HEX17$$180437043c0435043d0435043d043804350420004104420430044204430441043004$$ENDHEX$$", "$$HEX20$$1d04350420003d0430043904340435043d0420003004330435043d04420441043a04380439042000$$ENDHEX$$($$HEX10$$310440043e043a043504400441043a0438043904$$ENDHEX$$) $$HEX37$$34043e0433043e0432043e044004200038043b043804200034043e0433043e0432043e04400420003d043504200032044104420443043f0438043b04200032042000410438043b044304$$ENDHEX$$" )
		return 2
	end if
end if

if dwo.name = "upd_com_percent"  or dwo.name = 'state' then
	this.SetItem(row, "update_user", sqlca.logid)
end if

if dwo.name = "upd_com_percent" then
	if IsNumber(data) then
		ld_com_percent = round(Dec(data), 4)
		ld_sum_rur = nvl(this.GetItemDecimal(row, "pp_sum_rur"), 0)
		this.SetItem(row, "upd_com_sum", round(ld_com_percent * ld_sum_rur * 0.01 , 2))
	end if
end if


end event

event retrievestart;call super::retrievestart;sqlca.AutoCommit = TRUE
//MessageBox('',is_id_filial)
end event

event retrieveend;call super::retrieveend;sqlca.AutoCommit = FALSE
if dw_list.dataobject = "d_agent_commission_list" or dw_list.dataobject = "d_all_commission_list" then
	if gnv_app.ib_cb_audit then
		this.object.mode.visible = false
	end if	
end if
//return 1
end event

event clicked;call super::clicked;////////////////////////////////////////////////////////////////////////////////
////	Event:			clicked
////	Description:		DataWindow clicked
////////////////////////////////////////////////////////////////////////////////
////	Rev. History		Version
////						5.0		Initial version
//// 						6.0 	Added Linkage service notification
//// 						6.0 	Introduced non zero return value
//// 						7.0		Do not bypass processing on linkage failure.  
//// 						7.0		Linkage service should not fire events when querymode is enabled
////////////////////////////////////////////////////////////////////////////////
////	Copyright $$HEX2$$a9002000$$ENDHEX$$1996-2000 Sybase, Inc. and its subsidiaries.  All rights reserved.  Any distribution of the 
//// PowerBuilder Foundation Classes (PFC) source code by other than Sybase, Inc. and its subsidiaries is prohibited.
////////////////////////////////////////////////////////////////////////////////
//integer li_rc
//boolean lb_disablelinkage
//
//// Check arguments
//if IsNull(xpos) or IsNull(ypos) or IsNull(row) or IsNull(dwo) then return
//
//// Is Querymode enabled?
//if IsValid(inv_QueryMode) then lb_disablelinkage = inv_QueryMode.of_GetEnabled()
//
//
//if IsValid (inv_RowSelect) then inv_RowSelect.Event pfc_clicked ( xpos, ypos, row, dwo )
//
////if IsValid (inv_Sort) then inv_Sort.Event pfc_clicked ( xpos, ypos, row, dwo ) 
//
//
//if row > 0 then this.SetRow(row)
end event

event pfc_selectall;return this.SelectRow(0, TRUE)
end event

event pfc_prermbmenu;call super::pfc_prermbmenu;long li_Item
if  gnv_app.ib_cb_audit then
	FOR li_item = 1 to UpperBound(am_dw.m_table.Item)
		am_dw.m_table.Item[li_item].enabled = FALSE
		
	NEXT 
	am_dw.m_table.m_useraction1.visible = false
	am_dw.m_table.m_save_as_excel.enabled = True
	//am_dw.m_table.m_save_as_excel.visible = false
else
am_dw.m_table.m_selectall.enabled = TRUE
am_dw.m_table.m_addrow.enabled = false
am_dw.m_table.m_delete.enabled = false

IF (gnv_app.ib_admin_role   or gnv_app.ib_operator_role) THEN
	am_dw.m_table.m_useraction1.Text = "$$HEX27$$1f04350440043504320435044104420438042000320420003e0442043a0440044b0442044b04390420003f043504400438043e043404$$ENDHEX$$"
	am_dw.m_table.m_useraction1.visible = TRUE
	am_dw.m_table.m_useraction1.enabled = FALSE
	
	am_dw.m_table.m_useraction2.Text = "$$HEX28$$210438043d04450440043e043d0438043704380440043e043204300442044c0420003f043e0441044004350434043d0438043a043e043204$$ENDHEX$$"
	am_dw.m_table.m_useraction2.visible = TRUE
	am_dw.m_table.m_useraction2.enabled = TRUE
END IF
end if
end event

event dberror;// SYBASE-14307 $$HEX47$$14043e04310430043204380442044c0420003e043304400430043d043804470435043d043804350420003d043004200032043e0437043c043e0436043d044b04390420003404380430043f04300437043e043d0420003404300442042000$$ENDHEX$$($$HEX9$$3d043504200031043e043b04350435042000$$ENDHEX$$3-$$HEX5$$450420003b0435044204$$ENDHEX$$) ABogachenkov 28.05.2024

string  ls_message
integer ipos

if sqldbcode = 99999 then
	// $$HEX34$$3e043f0440043504340435043b0435043d043d0430044f0420003f043e043b044c0437043e0432043004420435043b0435043c0420003e044804380431043a0430042000$$ENDHEX$$raiserror (uf_check_date_range)
	ls_message = sqlerrtext
	ipos = pos (lower (ls_message), 'select error:')
	if ipos > 0 then ls_message = trim (mid (ls_message, ipos + len('select error:')))
	
	messageBox ('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', ls_message, Exclamation!)
	return 1
else
	//$$HEX24$$18043d0430044704350420003e0441044204300432043b044f0435043c0420003a0430043a04200031044b043b043e04$$ENDHEX$$
	return super::Event dberror (sqldbcode, sqlerrtext, sqlsyntax, buffer, row)
end if

end event

type cb_select_all from u_cb within w_middleman_commission_b2b
integer x = 1143
integer y = 1988
integer width = 448
integer height = 100
integer taborder = 80
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "     $$HEX12$$12044b04340435043b04380442044c042000320441043504$$ENDHEX$$"
end type

event clicked;call super::clicked;dw_list.SelectRow(0, TRUE)
end event

type cbx_null from checkbox within w_middleman_commission_b2b
integer x = 3397
integer y = 2008
integer width = 576
integer height = 64
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = "$$HEX19$$42043e043b044c043a043e0420003d0435043d0443043b04350432044b04350420001a041204$$ENDHEX$$"
boolean checked = true
end type

event clicked;string 	ls_filter



is_filter_null = ''

if this.Checked = true then is_filter_null = " ( if(IsNull(com_percent),0,com_percent)<> 0) "

ls_filter = of_dwlist_filter_define()

dw_list.setfilter( ls_filter )	
	
dw_list.Filter()
dw_list.Sort()

of_show_rowcount ()	// SYBASE-17167  ABogachenkov  03.06.2025 $$HEX58$$34043b044f0420003a043e044004400435043a0442043d043e0433043e0420003f043e043a0430043704300420003a043e043b0438044704350441044204320430042000370430043f04380441043504390420003f043e0441043b0435042000440438043b044c04420440043004460438043804$$ENDHEX$$

end event

type gb_1 from groupbox within w_middleman_commission_b2b
integer x = 2793
integer y = 104
integer width = 1641
integer height = 360
integer taborder = 90
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 8388608
long backcolor = 67108864
string text = "$$HEX21$$14043e043f043e043b043d043804420435043b044c043d044b0439042000440438043b044c0442044004$$ENDHEX$$:"
end type

type gb_2 from groupbox within w_middleman_commission_b2b
integer x = 2793
integer y = 696
integer width = 1618
integer height = 280
integer taborder = 150
integer textsize = -8
integer weight = 700
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 8388608
long backcolor = 67108864
string text = "$$HEX6$$1e0442044704350442044b04$$ENDHEX$$"
end type

type cb_edit from u_cb_edit within w_middleman_commission_b2b
integer x = 407
integer y = 1988
integer width = 357
integer height = 100
integer taborder = 160
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "     $$HEX6$$1f044004300432043a043004$$ENDHEX$$"
end type

event constructor;call super::constructor;idw_parent = dw_list
end event

event clicked;//Overraid
choose case dw_list.dataobject 
	case 'd_agent_commission_list'	
//$$HEX26$$1f0440043e043204350440044f0435043c04200034043e044104420443043f0420003d04300420003e0442044704350442044b04$$ENDHEX$$
if gnv_app.ib_admin_role or gnv_app.ib_form_report then
	super::event clicked()
else
	MessageBox('$$HEX3$$100418042104$$ENDHEX$$2','$$HEX50$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d043004200040043504340430043a044204380440043e04320430043d043804350420003a043e043c0438044104410438043804$$ENDHEX$$')
end if	
case else
	super::event clicked()
end choose
	
end event

type gb_3 from groupbox within w_middleman_commission_b2b
integer x = 4462
integer width = 1024
integer height = 976
integer taborder = 210
integer textsize = -10
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 134217857
long backcolor = 67108864
end type

type dw_insure_kind from u_dw within w_middleman_commission_b2b
boolean visible = false
integer x = 571
integer y = 776
integer width = 1431
integer height = 396
integer taborder = 170
string dataobject = "dddw_insure_kind"
end type

event clicked;call super::clicked;integer 	li_i, li_checked


choose case lower(dwo.name)
	case  'ichecked'
		li_checked = 0
		if  dw_insure_kind.GetItemDecimal(row, "ichecked") = 0 then li_checked = 1

		if pos(dw_insure_kind.GetItemString(row, "insure_kind"), "%") > 0 then
			for li_i = 1 to dw_insure_kind.RowCount()
				dw_insure_kind.setitem(li_i, "ichecked", li_checked)					
			next
		else
			dw_insure_kind.setitem(row, "ichecked", li_checked)				
		end if
				
end choose
end event

event constructor;call super::constructor;of_setparmlinkage( true )
this.of_SetRowSelect(TRUE)
inv_rowselect.of_SetStyle(2)

end event

event ue_display;call super::ue_display;integer 	li_row


dw_insure_kind.object.DataWindow.Footer.Height = 82
dw_insure_kind.object.ichecked.Visible = true

dw_insure_kind.SetSort("insure_kind a")
dw_insure_kind.Sort()

//$$HEX39$$3d043004470430043b044c043d0430044f04200043044104420430043d043e0432043a04300420003f044004380437043d0430043a043004200032042000440438043b044c044204400435042000$$ENDHEX$$"$$HEX3$$320441043504$$ENDHEX$$"
li_row = dw_insure_kind.Find("insure_kind = '%'", 1, dw_insure_kind.RowCount())
dw_insure_kind.object.ichecked[li_row] = 1

of_set_insure_kind()

return 1
end event

event buttonclicked;call super::buttonclicked;
if dwo.name = "b_ok" then 	of_set_insure_kind()
dw_insure_kind.Visible = false
end event

event losefocus;call super::losefocus;
dw_insure_kind.Visible = false
end event

type dw_reception_area from u_dw within w_middleman_commission_b2b
boolean visible = false
integer x = 1627
integer y = 776
integer width = 1984
integer height = 768
integer taborder = 190
string dataobject = "dddw_reception_area_mis"
end type

event constructor;call super::constructor;of_setparmlinkage( true )
this.of_SetRowSelect(TRUE)
inv_rowselect.of_SetStyle(2)
end event

event buttonclicked;call super::buttonclicked;
if dwo.name = "b_ok" then 	of_set_reception_area()
dw_reception_area.Visible = false
end event

event clicked;call super::clicked;integer 	li_i, li_checked


choose case lower(dwo.name)
	case  'rchecked'
		li_checked = 0
		if  dw_reception_area.GetItemDecimal(row, "rchecked") = 0 then li_checked = 1

		if dw_reception_area.GetItemDecimal(row, "recep_id") = -1 then
			for li_i = 1 to dw_reception_area.RowCount()
				dw_reception_area.setitem(li_i, "rchecked", li_checked)					
			next
		else
			dw_reception_area.setitem(row, "rchecked", li_checked)				
		end if
				
end choose
end event

event ue_display;call super::ue_display;integer 	li_row


dw_reception_area.object.DataWindow.Footer.Height = 82
dw_reception_area.object.rchecked.Visible = true

dw_reception_area.SetSort("recep_id a")
dw_reception_area.Sort()

//$$HEX39$$3d043004470430043b044c043d0430044f04200043044104420430043d043e0432043a04300420003f044004380437043d0430043a043004200032042000440438043b044c044204400435042000$$ENDHEX$$"$$HEX3$$320441043504$$ENDHEX$$"
li_row = dw_reception_area.Find("recep_id = -1", 1, dw_reception_area.RowCount())
dw_reception_area.object.rchecked[li_row] = 1

of_set_reception_area()

return 1
end event

event losefocus;call super::losefocus;
dw_reception_area.Visible = false
end event

type dw_filter from u_dw within w_middleman_commission_b2b
event ue_filter_period ( )
event ue_change_company ( decimal ad_company_id )
integer x = 14
integer y = 12
integer width = 4439
integer height = 1016
integer taborder = 30
string dataobject = "d_mid_com_filter_new_20201222"
boolean vscrollbar = false
boolean border = false
boolean livescroll = false
boolean ib_isupdateable = false
end type

event ue_filter_period();datawindowchild ldw_period
string				 ls_com_type
long				 ll_period_id

if this.getrow() <= 0 then return 
SetNull(ll_period_id)
ls_com_type = this.GetItemString(1, "com_type")
if ls_com_type = 'E' then ls_com_type = 'S'


IF ls_com_type = 'S' THEN
	st_mid_name.DisabledLook = TRUE
	st_mid_name.Enabled = FALSE
	sle_mid_name.Enabled = FALSE
ELSE
	st_mid_name.DisabledLook = FALSE
	st_mid_name.Enabled = TRUE
	sle_mid_name.Enabled = TRUE
END IF
	
if this.GetChild("period_id", ldw_period) = 1 then
	ldw_period.SetFilter("period_type = '" + ls_com_type + "' or  period_type = '%'")
	ldw_period.Filter()
	ldw_period.Sort()
	if ldw_period.rowcount() > 0 then 	ll_period_id =  ldw_period.GetItemDecimal(1, "period_id")
end if

if not gnv_app.ib_b2b_role  then
	if this.GetItemDecimal(1, "company_id") = 1 and ls_com_type = 'A' then
		this.SetItem(1, "b2b", "NO")
	else
		this.SetItem(1, "b2b", "%")
	end if
end if

	
this.SetItem(1, "period_id", ll_period_id)
this.SetItem(1, "period_id", -1)    /* SYBASE-3175 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 26.11.2015 */

end event

event ue_change_company(decimal ad_company_id);datawindowchild  	 ldw_period, ldw_dep, ldw_agent, ldw_broker, ldw_sale
string ls_com_type
	
ls_com_type = this.GetItemString(1, "com_type")
if ls_com_type = 'E' then ls_com_type = 'S'
	
//-----------------------------------------------------------------------------
//  SYBASE-3175 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 26.11.2015. $$HEX14$$170430043a043e043c043c0435043d0442043004400435043d043e04$$ENDHEX$$
//-----------------------------------------------------------------------------
//  if this.GetChild("period_id", ldw_period) = 1 then
//	ldw_period.SetTransObject(sqlca)
//	ldw_period.Retrieve(ad_company_id)
//	
//	ldw_period.SetFilter("period_type = '" + ls_com_type + "' or  period_type = '%'")
//	ldw_period.Filter()
//	ldw_period.Sort()
//	if ldw_period.rowcount() > 0 then 	this.SetItem(1, "period_id",  ldw_period.GetItemDecimal(1, "period_id"))
//
//end if
//-----------------------------------------------------------------------------

if this.GetChild("dep_id", ldw_dep) = 1 then
	ldw_dep.SetTransObject(sqlca)
	sqlca.AutoCommit = TRUE
	ldw_dep.Retrieve(ad_company_id)
	sqlca.AutoCommit = FALSE
end if

if this.GetChild("agent_id", ldw_agent) = 1 then
	ldw_agent.SetTransObject(sqlca)
	ldw_agent.Retrieve(ad_company_id)
end if

if this.GetChild("broker_id", ldw_broker) = 1 then
	ldw_broker.SetTransObject(sqlca)
	ldw_broker.Retrieve(ad_company_id)
end if

if this.GetChild("sale_id", ldw_sale) = 1 then
	ldw_sale.SetTransObject(sqlca)
	ldw_sale.Retrieve(ad_company_id)
end if

IF not (gnv_app.ib_admin_role   or gnv_app.ib_operator_role ) and gnv_app.ib_b2b_role then
	
	this.SetItem(1, "b2b", "YES")
	this.SetItem(1, "system", "AVT")
	this.Modify("com_type.Protect=1 exclude_system.Protect=1 b2b.Protect=1 system.protect=1 flag_official.Protect=1")
	cbx_ignore.enabled = FALSE
	cbx_ignore_date.enabled = FALSE
	
elseif ad_company_id = 1 then
		
	this.SetItem(1, "b2b", "NO")
	
end if
	

end event

event constructor;call super::constructor;of_setparmlinkage( true )
inv_parmlinkage.of_setlinkagetype( "filter" )

this.inv_parmlinkage.of_setparm("dep_id", -1,"dw")
this.inv_parmlinkage.of_setparm("intermediary_id",-1,"dw")
this.inv_parmlinkage.of_setparm("report_type",1,"dw")
//this.inv_parmlinkage.of_setparm("recep_name","%","dw")
this.inv_parmlinkage.of_setparm("recep_id","-1","dw")
this.inv_parmlinkage.of_setparm("insure_kind_key", "%","dw")
this.inv_parmlinkage.of_setparm("dep_all",0,"dw")
//this.inv_parmlinkage.of_setparm("com_type","A","dw")
this.inv_parmlinkage.of_setparm("com_type","%","dw")
this.inv_parmlinkage.of_setparm("system","%","dw")
this.inv_parmlinkage.of_setparm("period_id", -1,"dw")
this.inv_parmlinkage.of_setparm("bad_report_type","%","dw")
this.inv_parmlinkage.of_setparm("policy_number","%","dw")
this.inv_parmlinkage.of_setparm("date_from",datetime(date('1900-01-01')),"dw")
this.inv_parmlinkage.of_setparm("date_to",datetime(today()),"dw")
this.inv_parmlinkage.of_setparm("state","%","dw")
this.inv_parmlinkage.of_setparm("exclude_system", 0,"dw")
this.inv_parmlinkage.of_setparm("flag_official", 0,"dw")
this.inv_parmlinkage.of_setparm("insurant", '%',"dw")
this.inv_parmlinkage.of_setparm("b2b", '%',"dw")
this.inv_parmlinkage.of_setparm("rep_date_from",datetime(date('1900-01-01')),"dw")
this.inv_parmlinkage.of_setparm("rep_date_to",datetime(today()),"dw")
this.inv_parmlinkage.of_setparm("bill_status", '%',"dw")
this.inv_parmlinkage.of_setparm("company_id", -1,"dw")
//$$HEX16$$14043e0431043004320438043c0420003f043004400430043c04350442044004$$ENDHEX$$
this.inv_parmlinkage.of_setparm("is_our_subj_all", is_id_filial,"retrieve")
this.inv_parmlinkage.of_setparm("dep_ex", 0,"dw")
this.inv_parmlinkage.of_setparm("rep_number", '%',"dw")

this.inv_parmlinkage.of_setparm("agent_id",-1,"dw")
this.inv_parmlinkage.of_setparm("broker_id",-1,"dw")
this.inv_parmlinkage.of_setparm("sale_id",-1,"dw")

this.inv_parmlinkage.of_setparm("mid_name", '%',"dw")
this.inv_parmlinkage.of_setparm("agr_policy_number","%","dw")

// SYBASE-2766 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$, 11.03.2015. $$HEX40$$1e043f04420438043c04380437043004460438044f0420003f0440043e0446043504410441043e043204200044043e0440043c043804400432043e0430043d0438044f04200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$
// $$HEX53$$12043e0437043c043e0436043d043e04410442044c04200041043e04310438044004300442044c0420003a043e043c043804410441043804380420003f043e0420003e043f044004350434043b0435043d043d044b043c0420003f043b04300442043504360430043c04$$ENDHEX$$
this.inv_parmlinkage.of_setparm("payment_id",-1,"dw")
this.inv_parmlinkage.of_setparm("coll_id",-1,"dw")

//-----------
 //Sybase-3076 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 09.10.2015 $$HEX1$$3304$$ENDHEX$$
//$$HEX69$$14043e043104300432043b0435043d043e04200034043b044f04200032044b0431043e044004300420003f043e0441044004350434043d0438043a043e04320420003f043e0420003d0430043b043804470438044e04200038043d0434043804320438043404430430043b044c043d043e043904200044043e0440043c044b04200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$
this.inv_parmlinkage.of_setparm("id_act_template",-3,"dw")

// SYBASE-3175 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 27.11.2015 $$HEX26$$21043f043e0441043e04310420003d0430044704380441043b0435043d0438044f0420001a0412042000380420003a043e043b04$$ENDHEX$$-$$HEX10$$32043e042000370430043f043804410435043904$$ENDHEX$$
this.inv_parmlinkage.of_setparm("com_pay_type_id",-1,"dw")
this.inv_parmlinkage.of_setparm("return_row_count",0,"dw")

// SYBASE-4709 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 15-03-2018 $$HEX33$$1c043d043e043604350441044204320435043d043d044b043904200032044b0431043e04400420003f043e043404400430043704340435043b0435043d0438043904$$ENDHEX$$
this.inv_parmlinkage.of_setparm("department_list",is_id_department,"")

// SYBASE-5137 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2019-02-12 $$HEX17$$21044204300442044304410420003f043e0441044004350434043d0438043a043004$$ENDHEX$$
this.inv_parmlinkage.of_setparm("flag_not_used", '%',"dw")
//this.inv_parmlinkage.of_setparm("from_broker_ref", 0, "dw")

// SYBASE-5543 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2019-06-05  $$HEX10$$1504340438043d044b043904200030043a044204$$ENDHEX$$-$$HEX12$$3e044204470435044204200034043b044f04200024041b04$$ENDHEX$$
this.inv_parmlinkage.of_setparm("agent_type", "", "dw")
// SYBASE-7123 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2020-12-08  $$HEX41$$14043e043104300432043b044f0435043c0420003a04400438044204350440043804390420003d04300420003d0435043d0443043b04350432044b04350420003a043e043c04380441044104380438042000$$ENDHEX$$($$HEX20$$3d0443043b04350432044b04450420003d043e0432044b044504200031043e043b04350435042000$$ENDHEX$$70 000).
this.inv_parmlinkage.of_setparm("com_not_null", 0, "dw")




this.inv_parmlinkage.of_setlinkage("dep_id","dep_id","return")
this.inv_parmlinkage.of_setlinkage("intermediary_id", "intermediary_id", "return")
this.inv_parmlinkage.of_setlinkage("report_type", "report_type", "return")
this.inv_parmlinkage.of_setlinkage("dep_all", "dep_all", "return")
//this.inv_parmlinkage.of_setlinkage("recep_name", "recep_name", "return")
this.inv_parmlinkage.of_setlinkage("recep_id", "recep_id", "return")
this.inv_parmlinkage.of_setlinkage("insure_kind", "insure_kind_key", "return")
this.inv_parmlinkage.of_setlinkage("com_type", "com_type", "return")
this.inv_parmlinkage.of_setlinkage("system", "system", "return")
this.inv_parmlinkage.of_setlinkage("period_id","period_id","return")
this.inv_parmlinkage.of_setlinkage("bad_report_type","bad_report_type","return")
this.inv_parmlinkage.of_setlinkage("policy_number","policy_number","return")
this.inv_parmlinkage.of_setlinkage("date_from","date_from","return")
this.inv_parmlinkage.of_setlinkage("date_to","date_to","return")
this.inv_parmlinkage.of_setlinkage("state","state","return")
this.inv_parmlinkage.of_setlinkage("exclude_system","exclude_system","return")
this.inv_parmlinkage.of_setlinkage("flag_official","flag_official","return")
this.inv_parmlinkage.of_setlinkage("insurant","insurant","return")
this.inv_parmlinkage.of_setlinkage("b2b","b2b","return")

this.inv_parmlinkage.of_setlinkage("rep_date_from","rep_date_from","return")
this.inv_parmlinkage.of_setlinkage("rep_date_to","rep_date_to","return")
this.inv_parmlinkage.of_setlinkage("bill_status","bill_status","return")
this.inv_parmlinkage.of_setlinkage("company_id","company_id","return")
this.inv_parmlinkage.of_setlinkage("is_our_subj_all","is_our_subj_all","return")
this.inv_parmlinkage.of_setlinkage("dep_ex", "dep_ex", "return")
this.inv_parmlinkage.of_setlinkage("rep_number", "rep_number", "return")

this.inv_parmlinkage.of_setlinkage("mid_name", "mid_name", "return")
this.inv_parmlinkage.of_setlinkage("agr_policy_number","agr_policy_number","return")


// SYBASE-2766 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$, 11.03.2015. $$HEX40$$1e043f04420438043c04380437043004460438044f0420003f0440043e0446043504410441043e043204200044043e0440043c043804400432043e0430043d0438044f04200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$
this.inv_parmlinkage.of_setlinkage("payment_id","payment_id","return")
this.inv_parmlinkage.of_setlinkage("coll_id","coll_id","return")
//-----------
 //Sybase-3076 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 09.10.2015 $$HEX1$$3304$$ENDHEX$$
//$$HEX69$$14043e043104300432043b0435043d043e04200034043b044f04200032044b0431043e044004300420003f043e0441044004350434043d0438043a043e04320420003f043e0420003d0430043b043804470438044e04200038043d0434043804320438043404430430043b044c043d043e043904200044043e0440043c044b04200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$
this.inv_parmlinkage.of_setlinkage("id_act_template","id_act_template","return")

// SYBASE-3175 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 27.11.2015 $$HEX26$$21043f043e0441043e04310420003d0430044704380441043b0435043d0438044f0420001a0412042000380420003a043e043b04$$ENDHEX$$-$$HEX10$$32043e042000370430043f043804410435043904$$ENDHEX$$
this.inv_parmlinkage.of_setlinkage("com_pay_type_id","com_pay_type_id","return")
this.inv_parmlinkage.of_setlinkage("return_row_count","return_row_count","return")

// SYBASE-4709 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 15-03-2018 $$HEX33$$1c043d043e043604350441044204320435043d043d044b043904200032044b0431043e04400420003f043e043404400430043704340435043b0435043d0438043904$$ENDHEX$$
this.inv_parmlinkage.of_setlinkage("department_list","department_list","return")

// SYBASE-5137 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2019-02-12 $$HEX17$$21044204300442044304410420003f043e0441044004350434043d0438043a043004$$ENDHEX$$
this.inv_parmlinkage.of_setlinkage("flag_not_used", "flag_not_used","return")
//this.inv_parmlinkage.of_setlinkage("from_broker_ref", "from_broker_ref", "return")

// SYBASE-5543 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2019-06-05  $$HEX10$$1504340438043d044b043904200030043a044204$$ENDHEX$$-$$HEX12$$3e044204470435044204200034043b044f04200024041b04$$ENDHEX$$
this.inv_parmlinkage.of_setlinkage("agent_type", "agent_type","return")
// SYBASE-7123 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2020-12-08  $$HEX41$$14043e043104300432043b044f0435043c0420003a04400438044204350440043804390420003d04300420003d0435043d0443043b04350432044b04350420003a043e043c04380441044104380438042000$$ENDHEX$$($$HEX20$$3d0443043b04350432044b04450420003d043e0432044b044504200031043e043b04350435042000$$ENDHEX$$70 000).
this.inv_parmlinkage.of_setlinkage("com_not_null", "com_not_null", "return")



//this.inv_parmlinkage.of_setlinkage("agent_id","agent_id","")
//this.inv_parmlinkage.of_setlinkage("broker_id","broker_id","")
//this.inv_parmlinkage.of_setlinkage("sale_id","sale_id","")


this.inv_parmlinkage.of_setdetailwindow("w_import_report","w")



end event

event ue_display;call super::ue_display;long ll_res
datawindowchild  	 ldw_temp, ldwc

if ( isvalid( inv_parmlinkage )) then 
	this.inv_parmlinkage.inv_masterlinkage = dw_list.inv_parmlinkage
	this.inv_parmlinkage.of_setretrieveparmfrommaster( );
	this.inv_parmlinkage.of_setsetparmfrommaster( );
end if 

ll_res = this.event pfc_retrieve( );

if ll_res > 0 then
	
	this.SetItem(1, "date_from", Datetime(Date(string(Year(Today()), "0000") + "-01-01")))
	this.SetItem(1, "date_to", Datetime(Today()))
	
	if gnv_app.ib_cb_audit then
		this.SetItem(1, "rep_date_from", Datetime(Date(2000,1,1)))
	else	
		this.SetItem(1, "rep_date_from", Datetime(Date(string(Year(Today()), "0000") + "-01-01")))
	end if
	this.SetItem(1, "rep_date_to", Datetime(Today()))
	this.SetItem(1, "company_id", gd_our_subj_id)
	
	//this.SetRow
	
	//this.SetItem(1, "insure_kind", "($$HEX3$$320441043504$$ENDHEX$$)")
	
//	this.event ue_change_company(gd_our_subj_id)

	of_setlist_agent_type(this.object.com_type[1])
	of_set_wdateto_enable(this.object.com_type[1])

	if gnv_app.ib_cb_audit then
		//	"$$HEX6$$3004330435043d0442040900$$ENDHEX$$A/$$HEX9$$3f0440043e04340430043204350446040900$$ENDHEX$$S/$$HEX7$$310440043e043a04350440040900$$ENDHEX$$B/$$HEX10$$41043e0442044004430434043d0438043a040900$$ENDHEX$$E/"
		//dw_filter.Modify('com_type.Values="$$HEX6$$3004330435043d0442040900$$ENDHEX$$A/$$HEX9$$3f0440043e04340430043204350446040900$$ENDHEX$$S/$$HEX7$$310440043e043a04350440040900$$ENDHEX$$B/"')
		this.Modify('com_type.Values="$$HEX6$$3004330435043d0442040900$$ENDHEX$$A/$$HEX7$$310440043e043a04350440040900$$ENDHEX$$B/"')
		this.Modify('flag_official.Values="$$HEX22$$3e04440438044604380430043b044c043d044b04390420003f043e0441044004350434043d0438043a040900$$ENDHEX$$0/"')
		this.object.flag_official.visible =false
		this.object.t_11.visible =false
		this.object.one_list.visible = false
		//this.object.gb_1.visible = false				// SYBASE-17167  ABogachenkov  03.06.2025  $$HEX18$$3f043e043a04300437042000320441043504450420003f043e043b04380441043e043204$$ENDHEX$$
		this.object.t_act_template.visible = false	// <<--
		this.object.id_act_template.visible = false
		
		//this.object.gb_work_out.visible = false		// SYBASE-17167  ABogachenkov  03.06.2025  $$HEX19$$3f043e043a04300437042000320441043504450420003f043e043b04380441043e0432042000$$ENDHEX$$
		this.object.t_work_out.visible = false			// <<--
		this.object.work_date_to.visible = false
		this.object.work_date_dn.visible = false
		
	end if	
	
	//$$HEX23$$340435043b04300435043c04200032043804340438043c043e04390420003a043e043b043e043d043a0443042000$$ENDHEX$$checked $$HEX20$$4304200032044b043f043004340430044e044904350433043e04200041043f04380441043a043004$$ENDHEX$$
//	this.GetChild('insure_kind', ldw_temp)
//	ldw_temp.Modify("ichecked.Visible = true")

		
end if

return ll_res


end event

event itemchanged;call super::itemchanged;integer		li_i, li_checked
long 			ll_dep_id
string 		ls_find
long 			ll_find,i,ll_count
decimal{0} 	ldec_id
string 		ls_filter_agent, ls_filter

datawindowchild 	ldwc



if row < 1 then return

choose case lower(dwo.name)
	case "com_type" 
		this.post event ue_filter_period()

		of_setlist_agent_type(data) 
		of_set_wdateto_enable(	data)
		
		of_set_filter_wdateto(string(dw_filter.object.work_date_dn[1]))
		if gnv_app.ib_cb_audit then
			dw_list.Object.recep_name.Visible = 0
			dw_list.Object.state_reversat.Visible = 0
		end if

/////////////////////////////////////////////////////
//AIS-160
/////////////////////////////////////////////////////
	case 'agent_type'
		if dw_list.dataobject = "d_agent_commission_list" or dw_list.dataobject = "d_broker_commission_list" or dw_list.dataobject = "d_all_commission_list" then
			choose case nvl(data,'')
				case ''
					ls_filter_agent =''
				case else
					ls_filter_agent = " if(isNull(agent_type), '', agent_type)= '" + data + "'"
			end choose	
			is_filter_agent  = ls_filter_agent
			if ls_filter_agent <>'' and is_filter_null<>'' then ls_filter_agent+= ' and '
			ls_Filter = ls_filter_agent + is_filter_null
			if trim(ls_filter)<>'' and trim(is_filter_dep) <>'' then ls_filter +=' and '
			// SYBASE-17167  ABogachenkov  03.06.2025  $$HEX15$$3f043e043a043004370420003f043e043b04380441043e04320420002000$$ENDHEX$$-->>
			//dw_list.setfilter(ls_filter + is_filter_dep )	
			ls_Filter = ls_filter + is_filter_dep
			if trim (ls_filter) <> '' and trim (is_policy_filter) <> '' then ls_filter += ' and '
			dw_list.setfilter (ls_filter + is_policy_filter)	
			//  <<--
			dw_list.filter( )
		end if

/////////////////////////////////////////////////////

	case "company_id" 
		if long(nvl(data,'0')) <>-2  and nvl(this.object.company_id[row],0)=-2 then
	
			this.getchild( 'company_id', ldwc)
			ls_find = 'subj_id = -2'
			ll_find = ldwc.find( ls_find, 1, ldwc.rowcount( ) )
			if ll_find > 0 then
				ldwc.deleterow( ll_find)
				 if data<>'-1' then  
					is_id_filial = trim(data) 
				else 
					is_id_filial = ''
					ll_count = ldwc.rowcount( )
					for i = 1 to ll_count
						ldec_id = nvl(ldwc.getitemdecimal( i, 'subj_id' ),0)
						//if ldec_id > 0 then
						is_id_filial +=string(ldec_id)
						if i<>ll_count then is_id_filial +=','
					next	
				end if	
			end if
		else
			is_id_filial = trim(data) 
		end if	

		if IsNumber(data) then 	
			SetNull(ll_dep_id)
			this.SetItem(row, "dep_id", ll_dep_id)
			// this.SetItem(row, "period_id", ll_dep_id)
			this.SetItem(row, "agent_id", ll_dep_id)
			this.SetItem(row, "broker_id", ll_dep_id)
			this.SetItem(row, "sale_id", ll_dep_id)
			this.SetItem(row, "intermediary_id", ll_dep_id)
			this.post event ue_change_company(Dec(data))
		end if

	//	 SYBASE-4709 $$HEX11$$13043e043b043e043204300447043504320430042000$$ENDHEX$$15.03.2018
	case "dep_id" 
		if long(nvl(data,'0')) <>-2  and nvl(this.object.dep_id[row],0)=-2 then
	
			this.getchild( 'dep_id', ldwc)
			ls_find = 'ais_dep_id = -2'
			ll_find = ldwc.find( ls_find, 1, ldwc.rowcount( ) )
			if ll_find > 0 then
				ldwc.deleterow( ll_find)
				is_id_department = trim(data) 
			end if
		else
			is_id_department = trim(data) 
		end if	


	case "work_date_dn" 
		of_set_filter_wdateto(data)
		
		ls_filter = of_dwlist_filter_define()
		if dw_list.RowCount() > 0 or dw_list.FilteredCount() > 0  then
			dw_list.setfilter(ls_filter)			
			dw_list.filter()
		end if
		
	case "state" 
		ls_filter = of_dwlist_filter_define()
		if data <> '%' then
			if trim(ls_filter ) <> '' then 
				ls_filter += ' and state = "' + data + '"'
			else
				ls_filter += 'state = "' + data + '"'
			end if
			dw_list.setfilter(ls_filter)			
			dw_list.filter()
		end if
	case "from_broker_ref" 
		// SYBASE-17256  $$HEX1$$1204$$ENDHEX$$.$$HEX6$$270430043304300420002000$$ENDHEX$$2025-06-30 	$$HEX33$$150441043b0438042000200032042000440438043b044c044204400435042000200034043b044f042000420438043f0430042000310440043e043a04350440043004$$ENDHEX$$, $$HEX11$$31044b043b04200032044b043104400430043d042000$$ENDHEX$$"$$HEX3$$21043f044004$$ENDHEX$$.$$HEX8$$110440043e043a04350440043e043204$$ENDHEX$$"
		// $$HEX4$$42043e0420002000$$ENDHEX$$"$$HEX6$$210440043e043a0420004404$$ENDHEX$$-$$HEX1$$4f04$$ENDHEX$$.$$HEX3$$3e0442044704$$ENDHEX$$." ( $$HEX29$$410440043e043a04200044043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043d043e044104420438042000$$ENDHEX$$) $$HEX38$$43044104420430043d04300432043b0438043204300435043c0420003f043504400432043e043d043004470430043b044c043d043e043504200037043d043004470435043d04380435042000$$ENDHEX$$- "$$HEX3$$120441043504$$ENDHEX$$"
		this.SetItem(row, "generation_point", '$$HEX3$$120441043504$$ENDHEX$$')	
	case "generation_point" 
		// SYBASE-17256  $$HEX1$$1204$$ENDHEX$$.$$HEX6$$270430043304300420002000$$ENDHEX$$2025-06-30 	$$HEX33$$150441043b0438042000200032042000440438043b044c044204400435042000200034043b044f042000420438043f0430042000310440043e043a04350440043004$$ENDHEX$$, $$HEX11$$31044b043b04200032044b043104400430043d042000$$ENDHEX$$"$$HEX3$$21043f044004$$ENDHEX$$.$$HEX8$$110440043e043a04350440043e043204$$ENDHEX$$"
		// $$HEX6$$42043e0420003d0430042000$$ENDHEX$$dw_list $$HEX48$$3d0430043a043b04300434044b043204300435043c042000440438043b044c0442044004200041043e0433043b04300441043d043e04200032044b043104400430043d043d043e043c044304200037043d043004470435043d0438044e042000$$ENDHEX$$"$$HEX6$$210440043e043a0420004404$$ENDHEX$$-$$HEX1$$4f04$$ENDHEX$$.$$HEX3$$3e0442044704$$ENDHEX$$." ( $$HEX29$$410440043e043a04200044043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043d043e044104420438042000$$ENDHEX$$)
		dw_list.event ue_filter_change( 'generation_point', data )
end choose

return
end event

event buttonclicked;call super::buttonclicked;long	ll_mid_id
any 	la_mid_id, la_value
string	ls_com_type
datawindowchild 	ldwc
long ll_row_child


if row <= 0 then return 0

if left(lower(dwo.name),2) <> 'b_' then return 0

ls_com_type =  this.GetItemString(row, "com_type")

choose case lower(dwo.name)
	case 'b_delete' 
		SetNull(ll_mid_id)
		this.SetItem(row, "intermediary_id", ll_mid_id)
	
		if ls_com_type = 'A' then
			this.SetItem(row, "agent_id", ll_mid_id)
		elseif ls_com_type = 'B' then
			this.SetItem(row, "broker_id", ll_mid_id)
		else
			this.SetItem(row, "sale_id", ll_mid_id)
		end if
		
	
	case 'b_select' 
		if (gnv_app.ib_admin_role   or gnv_app.ib_operator_role ) then
			inv_parmlinkage.of_setselectwindow( "w_select_entity", "w" )
			inv_parmlinkage.of_setparmvalue("return_external_id",-1)
			//2020-12-18 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX8$$170430043c0435043d0438043b042000$$ENDHEX$$IF $$HEX3$$3d0430042000$$ENDHEX$$CASE
			/*
			if ls_com_type = 'A' then
				inv_parmlinkage.of_setparmvalue("return_entity_type_id", 1)
			elseif ls_com_type = 'B' then
				inv_parmlinkage.of_setparmvalue("return_entity_type_id", 2)
			else
				inv_parmlinkage.of_setparmvalue("return_entity_type_id", 3)
			end if
			*/
			choose case ls_com_type
				case 'A'
					inv_parmlinkage.of_setparmvalue("return_entity_type_id", 1)
				case 'B'
					inv_parmlinkage.of_setparmvalue("return_entity_type_id", 2)
				case 'S'
					inv_parmlinkage.of_setparmvalue("return_entity_type_id", 3)
				case 'E'
					inv_parmlinkage.of_setparmvalue("return_entity_type_id", 4)
				case else //'%'
					inv_parmlinkage.of_setparmvalue("return_entity_type_id", 1)
			end choose

			//	inv_parmlinkage.of_setparmvalue("company_id", gd_our_subj_id) -- $$HEX14$$420435043f04350440044c0420003d04350420003d04300434043e04$$ENDHEX$$, $$HEX19$$420430043a043e04390420003f043004400430043c0435044204400420003504410442044c04$$ENDHEX$$
			inv_parmlinkage.of_setparmvalue("return_entity_id", "entity_id")
			
			inv_parmlinkage.of_setparmvalue("return_type","middleman")
			inv_parmlinkage.of_openselectwindow()
			if inv_parmlinkage.of_getparmvalue("return_entity_id",la_mid_id) = 1 then
				ll_mid_id = long(la_mid_id)
			end if
			if inv_parmlinkage.of_getparmvalue("return_external_id",la_mid_id) = 1 then
				ll_mid_id = long(la_mid_id)
				
				if nvl(ll_mid_id, -1) = -1 then return
				
				this.SetItem(row, "intermediary_id", ll_mid_id)
				/*
				if ls_com_type = 'A' then
					this.SetItem(row, "agent_id", ll_mid_id)
				elseif ls_com_type = 'B' then
					this.SetItem(row, "broker_id", ll_mid_id)
				else
					this.SetItem(row, "sale_id", ll_mid_id)
				end if
				*/
				choose case ls_com_type
					case 'A'
						this.SetItem(row, "agent_id", ll_mid_id)
					case 'B'
						this.SetItem(row, "broker_id", ll_mid_id)
					case 'S'
						this.SetItem(row, "sale_id", ll_mid_id)
					case 'E'
						this.SetItem(row, "sale_id", ll_mid_id)
					case else //'%'
						this.SetItem(row, "agent_id", ll_mid_id)
				end choose
			end if
		end if	
	
	case 'b_dep_delete' 
		this.SetItem(row, "dep_id", -1)
		is_id_department = ''
	
	case  'b_dep_select' 
//		inv_parmlinkage.of_setselectwindow( "w_select_department", "w" )
//		inv_parmlinkage.of_setparmvalue("ais_dep_id",-1)
//		inv_parmlinkage.of_openselectwindow()
//		if inv_parmlinkage.of_getparmvalue("ais_dep_id",la_mid_id) = 1 then
//			ll_mid_id = long(la_mid_id)
//			if nvl(ll_mid_id, -1) = -1 then return
//			this.SetItem(row, "dep_id", ll_mid_id)
//		end if
		inv_parmlinkage.of_setselectwindow( "w_select_department_multi", "w" )
		inv_parmlinkage.of_setparmvalue("ais_dep_id",-1)
		inv_parmlinkage.of_setparmvalue("is_id_filial",is_id_filial)
		inv_parmlinkage.of_setparmvalue("department_list",is_id_department)
		inv_parmlinkage.of_openselectwindow()

		if inv_parmlinkage.of_getparmvalue("department_list",la_value) = 1 then
			
			if NVL(is_id_department, '')  <> NVL( string(la_value), '') then 

				is_id_department = string(la_value)
				this.getchild( 'dep_id', ldwc) 
				ll_row_child =  ldwc.Find('ais_dep_id = -2', 1, ldwc.rowcount())  
				if is_id_department<>'' and pos(is_id_department,',')> 0 then
					if ll_row_child <= 0 then
						ll_row_child = ldwc.insertrow( 0)
						ldwc.setitem( ll_row_child, 'visible_name', '<$$HEX23$$3d04350441043a043e043b044c043a043e0420003f043e043404400430043704340435043b0435043d0438043904$$ENDHEX$$>') 
						ldwc.setitem( ll_row_child, 'ais_dep_id', -2) 
					end if
					this.object.dep_id[row] = -2
				else
					if this.object.company_id[row] <> dec(is_id_filial) and dec(is_id_filial) > 0 then this.post event ue_change_company(dec(is_id_filial))
					this.object.dep_id[row] = dec(is_id_department)
					if ll_row_child > 0 then ldwc.DeleteRow(ll_row_child)
				end if			
			end if
		end if
				
	case 'b_sel_company'
		//$$HEX28$$1c043d043e043604350441044204320435043d043d044b043904200032044b0431043e04400420003a043e043c043f0430043d0438043904$$ENDHEX$$
		//$$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 04.02.2009 $$HEX1$$3304$$ENDHEX$$.
		OpenWithParm(w_sel_division, is_id_filial) //$$HEX32$$1e0442043a0440044b043204300435043c042000410420003f043004400430043c0435044204400430043c0438042000440438043b04380430043b043e043204$$ENDHEX$$
		if IsValid(Message) then
			if trim(nvl(Message.stringparm,'')) <> '' then
				is_id_filial = trim(nvl(Message.stringparm,''))
				this.getchild( 'company_id', ldwc) 
				ll_row_child =  ldwc.Find('subj_id = -2', 1, ldwc.rowcount())  
				if is_id_filial<>'' and pos(is_id_filial,',')> 0 then
					if ll_row_child <= 0 then
						//this.object.company_id.DDDW.AllowEdit='Yes'
						ll_row_child = ldwc.insertrow( 0)
						ldwc.setitem( ll_row_child, 'corp_full_name', '<$$HEX18$$3d04350441043a043e043b044c043a043e042000440438043b04380430043b043e043204$$ENDHEX$$>')    
						ldwc.setitem( ll_row_child, 'city_name', '<$$HEX18$$3d04350441043a043e043b044c043a043e042000440438043b04380430043b043e043204$$ENDHEX$$>') // SYBASE-3175 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 26.11.2015
						ldwc.setitem( ll_row_child, 'subj_id', -2) 
					end if
					this.object.company_id[row] = -2
				else
					if this.object.company_id[row] <> dec(is_id_filial) and dec(is_id_filial) > 0 then this.post event ue_change_company(dec(is_id_filial))
					this.object.company_id[row] = dec(is_id_filial)
					if ll_row_child > 0 then ldwc.DeleteRow(ll_row_child)
				end if	
			end if
		end if	
end choose
end event

event clicked;call super::clicked;
if dwo.name = "insure_kind" and dw_insure_kind.Visible = false then dw_insure_kind.Visible = true

if dwo.name = "recep_name" and dw_reception_area.Visible = false then dw_reception_area.Visible = true

end event

event pfc_prermbmenu;call super::pfc_prermbmenu;long li_Item
if  gnv_app.ib_cb_audit then
	FOR li_item = 1 to UpperBound(am_dw.m_table.Item)
		am_dw.m_table.Item[li_item].enabled = FALSE
		
	NEXT 
	am_dw.m_table.m_useraction1.visible = false
	am_dw.m_table.m_save_as_excel.visible = false
end if
end event

type st_datetest from statictext within w_middleman_commission_b2b
boolean visible = false
integer x = 4713
integer y = 2008
integer width = 777
integer height = 80
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 134217857
long backcolor = 67108864
boolean focusrectangle = false
end type

event constructor;// SYBASE-17256 2025-06-26  $$HEX1$$1204$$ENDHEX$$.$$HEX112$$27043004330430042000200014043e043104300432043b0435043d043e0420003f044004380420004204350441044204380440043e04320430043d0438043804200034043b044f0420003e0442043e04310440043004360435043d0438044f0420003404300442044b0420003d04300420003a043e0442043e04400430044f0420003f04350440043504340430043504420441044f0420004704350440043504370420003204400435043c0435043d043d0443044e0420004204300431043b043804460443042000320420003f0440043e044604350434044304400443042000$$ENDHEX$$usp_broker_commission_ex
// $$HEX39$$140430044204300420004204350441044204380440043e04320430043d0438044f0420003104350440043504420441044f0420003804370420003f043004400430043c0435044204400430042000$$ENDHEX$$DateCurrent  $$HEX8$$410435043a0446043804380420002000$$ENDHEX$$broker_commission_list  $$HEX7$$4404300439043b04300420002000$$ENDHEX$$golden.ini
end event

