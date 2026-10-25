HA$PBExportHeader$u_report_list.sru
forward
global type u_report_list from u_tabpg
end type
type p_9 from picture within u_report_list
end type
type cb_show_agr from u_cb within u_report_list
end type
type cb_doc_load from u_cb within u_report_list
end type
type p_8 from picture within u_report_list
end type
type cb_repid_load from u_cb within u_report_list
end type
type cbx_pdf from checkbox within u_report_list
end type
type cbx_xls from checkbox within u_report_list
end type
type cb_log from commandbutton within u_report_list
end type
type cbx_full_log from checkbox within u_report_list
end type
type gb_dvou from groupbox within u_report_list
end type
type p_7 from picture within u_report_list
end type
type p_6 from picture within u_report_list
end type
type p_5 from picture within u_report_list
end type
type p_4 from picture within u_report_list
end type
type p_3 from picture within u_report_list
end type
type p_2 from picture within u_report_list
end type
type rb_72 from radiobutton within u_report_list
end type
type rb_30 from radiobutton within u_report_list
end type
type st_action from statictext within u_report_list
end type
type cb_dep from u_cb within u_report_list
end type
type cb_email from u_cb within u_report_list
end type
type cb_req from u_cb_edit within u_report_list
end type
type cb_view from u_cb_edit within u_report_list
end type
type dw_list from u_dw within u_report_list
end type
type cb_return from u_cb_return within u_report_list
end type
type cb_action from u_cb within u_report_list
end type
type cbx_dvou from checkbox within u_report_list
end type
type st_copy from statictext within u_report_list
end type
type em_copy from editmask within u_report_list
end type
type cbx_group from checkbox within u_report_list
end type
type cb_filter from u_cb_applyfilter within u_report_list
end type
type p_1 from picture within u_report_list
end type
type dw_filter from u_dw within u_report_list
end type
type cbx_new_report from checkbox within u_report_list
end type
type cbx_test from checkbox within u_report_list
end type
type st_test from statictext within u_report_list
end type
type rb_old from radiobutton within u_report_list
end type
type ddlb_action from dropdownlistbox within u_report_list
end type
type cbx_exp_oss from checkbox within u_report_list
end type
type cbx_debug from checkbox within u_report_list
end type
end forward

global type u_report_list from u_tabpg
integer width = 4997
integer height = 1988
event ue_set_select_mode ( boolean ab_mode )
event ue_activate pbm_activate
event ue_get_generated_reports ( datastore ads )
event ue_retrieve_dddw ( )
event ue_load_id_list_clear99 ( )
event ue_change_for_cb ( )
p_9 p_9
cb_show_agr cb_show_agr
cb_doc_load cb_doc_load
p_8 p_8
cb_repid_load cb_repid_load
cbx_pdf cbx_pdf
cbx_xls cbx_xls
cb_log cb_log
cbx_full_log cbx_full_log
gb_dvou gb_dvou
p_7 p_7
p_6 p_6
p_5 p_5
p_4 p_4
p_3 p_3
p_2 p_2
rb_72 rb_72
rb_30 rb_30
st_action st_action
cb_dep cb_dep
cb_email cb_email
cb_req cb_req
cb_view cb_view
dw_list dw_list
cb_return cb_return
cb_action cb_action
cbx_dvou cbx_dvou
st_copy st_copy
em_copy em_copy
cbx_group cbx_group
cb_filter cb_filter
p_1 p_1
dw_filter dw_filter
cbx_new_report cbx_new_report
cbx_test cbx_test
st_test st_test
rb_old rb_old
ddlb_action ddlb_action
cbx_exp_oss cbx_exp_oss
cbx_debug cbx_debug
end type
global u_report_list u_report_list

type prototypes
FUNCTION long ShellExecute (uint  ihwnd,string  lpszOp,string  lpszFile,string  lpszParams, string  lpszDir,int  wShowCmd )   LIBRARY "Shell32.dll" ALIAS FOR "ShellExecuteW" 
end prototypes

type variables
boolean 		ib_open_period			// $$HEX25$$1f044004380437043d0430043a0420003e0442043a0440044b0442043e0433043e0420003f043504400438043e0434043004$$ENDHEX$$
boolean		ib_select_mode			// $$HEX32$$1f044004380437043d0430043a0420003e0442043a0440044b04420438044f0420003204200040043504360438043c043504200032044b0431043e0440043004$$ENDHEX$$
string 		is_id_filial				// $$HEX29$$21043f04380441043e043a042000440438043b04380430043b043e0432042000470435044004350437042000370430043f044f04420443044e04$$ENDHEX$$
string 		is_filter_agent 			// $$HEX42$$4104420440043e043a043004200041043e043404350440043604380442042000420435043a0443044904380439042000440438043b044c0442044004200034043b044f0420003004330435043d0442043e043204$$ENDHEX$$
string 		is_filter_dep				// SYBASE-10832. $$HEX8$$25043e0445043b043e04320420001004$$ENDHEX$$. 06.04.2023
boolean 		ib_scip_row_process	// $$HEX23$$1f044004380437043d0430043a0420003f0440043e043f04430441043a04300420004104420440043e043a043804$$ENDHEX$$
boolean 		ib_scip_forming	 	// $$HEX29$$1f044004380437043d0430043a0420003f0440043e043f04430441043a043004200044043e0440043c04380440043e04320430043d0438044f04$$ENDHEX$$
string 		is_name_rep			//$$HEX4$$220438043f043004$$ENDHEX$$, $$HEX24$$34043e043b04360435043d04200031044b0442044c0420003d043e043c043504400420003e0442044704350442043004$$ENDHEX$$
string			is_multi_select			// SYBASE-3906. $$HEX10$$18043c044f0420003a043d043e043f043a043804$$ENDHEX$$, $$HEX20$$34043b044f0420003a043e0442043e0440043e04390420003e0442043a0440044b0442043e042000$$ENDHEX$$popup-$$HEX29$$3e043a043d043e0420003c043d043e043604350441044204320435043d043d043e0433043e04200032044b0431043e0440043004200020002000$$ENDHEX$$
string			is_entity_filter			// SYBASE-3906. $$HEX10$$240438043b044c044204400420003d0430042000$$ENDHEX$$DDDW "$$HEX18$$21043f04380441043e043a0420003f043e0441044004350434043d0438043a043e043204$$ENDHEX$$"
string			is_MicroHelp			// $$HEX5$$220435043a0441044204$$ENDHEX$$, $$HEX19$$3a043e0442043e0440044b0439042000370430043f043804410430043b043804200032042000$$ENDHEX$$MicroHelp ($$HEX30$$34043b044f04200034043e043104300432043b0435043d0438044f04200038043d0444044b042000380437042000440443043d043a04460438043904$$ENDHEX$$)
boolean		ib_auto					//$$HEX32$$1f044004380437043d0430043a0420003004320442043e043c043004420438044704350441043a043e04390420003e0431044004300431043e0442043a043804$$ENDHEX$$.
string			is_dberror				//$$HEX26$$2104420440043e043a043004200041042000420435043a04410442043e043c0420003e044804380431043a043804200011041404$$ENDHEX$$.
DATASTORE		ids_list
datetime idt_gen_date_from, idt_gen_date_to // SYBASE-10832. $$HEX8$$25043e0445043b043e04320420001004$$ENDHEX$$. 06.04.2023
STRING		is_group_path,			&
				is_extention
string      is_frommail ='Report_Sellers@renins.com'	// SYBASE-14808  email $$HEX50$$34043b044f0420003e0442043f044004300432043a04380420003f043804410435043c042000410420003e04420447043504420430043c04380420003f043e04200048044204300442043d044b043c0420003f0440043e04340430043204460430043c04$$ENDHEX$$

n_print_agent_agreement inv_log
end variables

forward prototypes
public function integer uf_create_multi ()
public function integer uf_print (ref n_cst_golden lnv_golden, string ls_rep_type, string ls_rep_com_type, long ll_row, long ll_flag_official, integer li_copy_count, ref string ls_error)
public function integer uf_mail (decimal ad_req_id, decimal ad_entity_id, string as_tema, string as_message, string as_operation, ref string as_err)
public function integer uf_mail_attachment (string as_message, string as_tema, datastore ads_attachment, string as_operation, ref string as_err)
public function string uf_get_errors (decimal ad_rep_id)
public function long uf_set_generated_reports (datastore ads)
public function boolean uf_retrieve_report_by_id (decimal adec_rep_id, string astr_login)
public function integer uf_extract_dvou ()
public subroutine uf_save_as_excel (datastore ads, string as_rep_number)
public function integer uf_send_email (string as_message, string as_tema, string as_frommail, string as_tomail[], string as_filename[], ref string as_err)
public function integer uf_copy_files (string src_files[], string dst_paths[], ref string file_names[], long al_mailtype, ref string as_error)
public subroutine usp_dover_update (long al_rep_id)
public subroutine uf_search_by_repid_list ()
public function boolean check_req (long al_rep)
public function integer check_ar ()
public function integer uf_diadoc_cancellation ()
public function integer uf_adjust_plan_amount ()
end prototypes

event ue_set_select_mode(boolean ab_mode);any	la_com_type, la_entity_type_id, la_our_subj_id
string ls_com_type, ls_rep_com_type, ls_filter
datawindowchild ldwc
boolean	lb_com_type_enabled // SYBASE-3906 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$, 10.01.2017

ib_select_mode = ab_mode 

if ( isValid( dw_list.inv_parmlinkage )) then 
	
	if ib_select_mode = TRUE then
		
		dw_list.inv_parmlinkage.of_setmasterlinkage()
		
		lb_com_type_enabled =  (   (gnv_app.ib_admin_role   or gnv_app.ib_operator_role) OR NOT  gnv_app.ib_b2b_role ) // SYBASE-3906 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$, 10.01.2017
		
		IF lb_com_type_enabled  THEN  // SYBASE-3906 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$, 10.01.2017
		
			// $$HEX14$$220438043f0420003f043e0441044004350434043d0438043a043004$$ENDHEX$$
			if dw_list.inv_parmlinkage.inv_masterlinkage.of_getparmvalue("com_type", la_com_type) = 1 then
				if  nvl(string(la_com_type),  "")  <> ""  and dw_filter.rowcount()> 0 then
					dw_filter.SetItem(1, "com_type", string(la_com_type))
	//				dw_filter.event ue_filter_period()  // SYBASE-3906 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$, 10.01.2017
				end if
			end if
			
			// $$HEX10$$220438043f0420003e0442044704350442043004$$ENDHEX$$
			if dw_list.inv_parmlinkage.inv_masterlinkage.of_getparmvalue("rep_com_type", la_com_type) = 1 then
				if nvl(STring(la_com_type), '') <>  '' and dw_filter.rowcount()> 0 then
					dw_filter.SetItem(1, "rep_com_type", String(la_com_type))
				end if
			end if
			
		END IF
		

		//--------------------------------------------------------------------
		// SYBASE-3906 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$, 10.01.2017
		//--------------------------------------------------------------------
		dw_filter.AcceptText()
		IF lb_com_type_enabled  THEN 
			ls_com_type  = dw_filter.object.com_type[1]
			ls_rep_com_type  = dw_filter.object.rep_com_type[1]
			
			IF ls_com_type = 'S'  or ls_com_type = 'E' THEN
				dw_filter.object.rep_com_type[1] = 'S'
				dw_filter.object.rep_com_type_list[1] = '$$HEX8$$1f0440043e0434043004320446044b04$$ENDHEX$$'
				
			ELSEIF ls_com_type = 'A' THEN
				
				IF ls_rep_com_type = '1' THEN
					dw_filter.SetItem(1, "rep_com_type", ls_com_type + ls_rep_com_type)
					dw_filter.SetItem(1, "rep_com_type_list",  '$$HEX6$$1004330435043d0442044b04$$ENDHEX$$. $$HEX16$$1d0435043e04440438044604380430043b044c043d043e04350420001a041204$$ENDHEX$$')
				ELSEIF ls_rep_com_type = '2' THEN
					dw_filter.SetItem(1, "rep_com_type", ls_com_type + ls_rep_com_type)
					dw_filter.SetItem(1, "rep_com_type_list",   '$$HEX5$$1e042104100413041e04$$ENDHEX$$+')
				ELSEIF ls_rep_com_type = '3' THEN
					dw_filter.SetItem(1, "rep_com_type", ls_com_type + ls_rep_com_type)
					dw_filter.SetItem(1, "rep_com_type_list",   '$$HEX6$$1004330435043d0442044b04$$ENDHEX$$. $$HEX12$$1a043e043d04410443043b044c04420430043d0442044b04$$ENDHEX$$')
				ELSE
					dw_filter.SetItem(1, "rep_com_type", 'A0')
					dw_filter.SetItem(1, "rep_com_type_list",  '$$HEX6$$1004330435043d0442044b04$$ENDHEX$$. $$HEX14$$1e04440438044604380430043b044c043d043e04350420001a041204$$ENDHEX$$')
				END IF
	
			ELSEIF ls_com_type = 'B' THEN
				
				IF ls_rep_com_type = '1' THEN
					dw_filter.SetItem(1, "rep_com_type", ls_com_type + ls_rep_com_type)
					dw_filter.SetItem(1, "rep_com_type_list",  '$$HEX7$$110440043e043a04350440044b04$$ENDHEX$$. $$HEX16$$1d0435043e04440438044604380430043b044c043d043e04350420001a041204$$ENDHEX$$')
				ELSEIF ls_rep_com_type = '3' THEN
					dw_filter.SetItem(1, "rep_com_type", ls_com_type + ls_rep_com_type)
					dw_filter.SetItem(1, "rep_com_type_list",   '$$HEX7$$110440043e043a04350440044b04$$ENDHEX$$. $$HEX12$$1a043e043d04410443043b044c04420430043d0442044b04$$ENDHEX$$')
				ELSEIF ls_rep_com_type = '4' THEN
					dw_filter.SetItem(1, "rep_com_type", ls_com_type + ls_rep_com_type)
					dw_filter.SetItem(1, "rep_com_type_list",   '$$HEX7$$110440043e043a04350440044b04$$ENDHEX$$. $$HEX16$$240438043a044104380440043e04320430043d043d043e04350420001a041204$$ENDHEX$$')
				ELSE
					dw_filter.SetItem(1, "rep_com_type", 'B0')
					dw_filter.SetItem(1, "rep_com_type_list",  '$$HEX7$$110440043e043a04350440044b04$$ENDHEX$$. $$HEX14$$1e04440438044604380430043b044c043d043e04350420001a041204$$ENDHEX$$')
				END IF
				
			ELSE
				
				IF ls_rep_com_type = '0' THEN
					dw_filter.SetItem(1, "rep_com_type", "A0,B0")
					dw_filter.SetItem(1, "rep_com_type_list",  '$$HEX6$$1004330435043d0442044b04$$ENDHEX$$. $$HEX14$$1e04440438044604380430043b044c043d043e04350420001a041204$$ENDHEX$$;$$HEX7$$110440043e043a04350440044b04$$ENDHEX$$. $$HEX14$$1e04440438044604380430043b044c043d043e04350420001a041204$$ENDHEX$$')
				ELSEIF ls_rep_com_type = '1' THEN
					dw_filter.SetItem(1, "rep_com_type", "A1,B1")
					dw_filter.SetItem(1, "rep_com_type_list",  '$$HEX6$$1004330435043d0442044b04$$ENDHEX$$. $$HEX16$$1d0435043e04440438044604380430043b044c043d043e04350420001a041204$$ENDHEX$$;$$HEX7$$110440043e043a04350440044b04$$ENDHEX$$. $$HEX16$$1d0435043e04440438044604380430043b044c043d043e04350420001a041204$$ENDHEX$$')
				ELSEIF ls_rep_com_type = '2' THEN
					dw_filter.SetItem(1, "rep_com_type", "A2")
					dw_filter.SetItem(1, "rep_com_type_list",  '$$HEX5$$1e042104100413041e04$$ENDHEX$$+')
				ELSEIF ls_rep_com_type = '3' THEN
					dw_filter.SetItem(1, "rep_com_type", "A3,B3")
					dw_filter.SetItem(1, "rep_com_type_list",  '$$HEX6$$1004330435043d0442044b04$$ENDHEX$$. $$HEX12$$1a043e043d04410443043b044c04420430043d0442044b04$$ENDHEX$$;$$HEX7$$110440043e043a04350440044b04$$ENDHEX$$. $$HEX12$$1a043e043d04410443043b044c04420430043d0442044b04$$ENDHEX$$')
				ELSEIF ls_rep_com_type = '4' THEN
					dw_filter.SetItem(1, "rep_com_type", ls_com_type + ls_rep_com_type)
					dw_filter.SetItem(1, "rep_com_type_list",   '$$HEX7$$110440043e043a04350440044b04$$ENDHEX$$. $$HEX16$$240438043a044104380440043e04320430043d043d043e04350420001a041204$$ENDHEX$$')
				ELSE
					dw_filter.SetItem(1, "rep_com_type", "%")
					dw_filter.SetItem(1, "rep_com_type_list",  '($$HEX3$$320441043504$$ENDHEX$$)')
				END IF
				
			END IF
		END IF
		
		dw_filter.ResetUpdate()
		
		// $$HEX8$$1a043e043c043f0430043d0438044f04$$ENDHEX$$
		if dw_list.inv_parmlinkage.inv_masterlinkage.of_getparmvalue("company_id", la_our_subj_id) = 1 then
			if nvl(Dec(la_our_subj_id),  0) > 0 and dw_filter.rowcount()> 0 then
				dw_filter.SetItem(1, "our_subj_id", Dec(la_our_subj_id))
				dw_filter.event ue_change_company(Dec(la_our_subj_id))
				dw_filter.event  itemchanged(1, dw_filter.object.our_subj_id, string(la_our_subj_id))   // SYBASE-2889 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$, 04.11.2016
				if not gnv_app.ib_admin_role and dw_filter.GEtItemString(1, "com_type") <> 'B' then  dw_filter.Modify("our_subj_id.Protect = 1")
			end if
		end if

		
		// $$HEX18$$21043f04380441043e043a0420003f043e0441044004350434043d0438043a043e043204$$ENDHEX$$
		if dw_filter.GetChild("entity_id", ldwc) = 1 then
			ls_filter = "com_type = '%' or com_type = '" + ls_com_type + "'"
			ldwc.SetFilter(ls_filter)
			ldwc.Filter()
			ldwc.Sort()
		end if

		//--------------------------------------------------------------------
		
		
		
		dw_list.inv_parmlinkage.of_setdetailwindow("","w")
	end if

end if

cb_return.visible = ib_select_mode




end event

event ue_retrieve_dddw();///////////////////////////////////////////////////////////////
// SYBASE-9490 Gurin 22.09.2022
///////////////////////////////////////////////////////////////
// $$HEX13$$1504410442044c0420004104460435043d043004400438043904$$ENDHEX$$, $$HEX45$$3a043e0433043404300420003e043a043d043e0420003e04420440044b04320430043504420441044f0420003f043e0441043b0435042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$
// $$HEX22$$3804200042043e0433043404300420003d04430436043d043e0420004104340435043b04300442044c042000$$ENDHEX$$
///////////////////////////////////////////////////////////////
DATAWINDOWCHILD		 ldwc


SetPointer(HourGlass!)

dw_list.Getchild( 'our_subj_id', ldwc) 
ldwc.SetTransObject(SQLCA)
ldwc.Retrieve()

dw_list.Getchild( 'com_pay_type_id', ldwc) 
ldwc.SetTransObject(SQLCA)
ldwc.Retrieve()

dw_list.Getchild( 'paymodgrp_id', ldwc) 
ldwc.SetTransObject(SQLCA)
ldwc.Retrieve()

dw_list.Getchild( 'recep_id', ldwc) 
ldwc.SetTransObject(SQLCA)
ldwc.Retrieve()

dw_list.Getchild( 'rep_state', ldwc) 
ldwc.SetTransObject(SQLCA)
ldwc.Retrieve()

ib_open_period 	= TRUE
cb_action.enabled = not gnv_app.ib_cb_audit //TRUE SYBASE-19378

RETURN
end event

event ue_load_id_list_clear99();// $$HEX32$$470438044104420438043c0420003f044004380437043d0430043a0420003f043e04380441043a04300420003f043e04200041043f04380441043a0443042000$$ENDHEX$$id $$HEX23$$3f043e0441043b04350420003704300433044004430437043a04380420003804370420004404300439043b043004$$ENDHEX$$
// SYBASE-13857	ABogachenkov  20240304

dw_filter.object.rep_id_yes[1] = -1

end event

event ue_change_for_cb();//SYBASE-19051 $$HEX15$$1f0440043e043204350440043a0430042000260411042000200424042000$$ENDHEX$$2026 04.2026 20260317 Gronskiy
int li_res = 0

If gnv_app.ib_change_for_cb Then li_res = 1
If li_res = 0 Then return

dw_filter.dataobject = "d_report_filter_new_cb"
dw_list.y = 600
dw_list.height = 1210
//
cb_req.visible = false
cb_dep.visible = false
//st_action.visible = false
//ddlb_action.visible = false
cb_action.enabled = false
cb_log.visible = false
p_3.visible = false
p_4.visible = false
//p_6.visible = false
cbx_group.visible = false
cbx_exp_oss.visible = false
cbx_full_log.visible = false
cbx_debug.visible = false

//$$HEX44$$1e044104420430043204380442044c0420003204200041043f04380441043a043504200042043e043b044c043a043e04200043043a043004370430043d043d044b043504200037043d043004470435043d0438044f042000$$ENDHEX$$($$HEX2$$41043c04$$ENDHEX$$.$$HEX6$$3c0430044104410438043204$$ENDHEX$$)
//SYBASE-19378 20260506 Gronskiy
string ls_items[] = {'$$HEX18$$1f043e04340442043204350440043404380442044c0420003e0442044704350442044b04$$ENDHEX$$','$$HEX13$$21043d044f0442044c0420004104420430044204430441042000$$ENDHEX$$"$$HEX11$$1f043e04340442043204350440043604340435043d04$$ENDHEX$$"','$$HEX21$$20043004410444043e0440043c04380440043e043204300442044c0420003e0442044704350442044b04$$ENDHEX$$','$$HEX21$$12044b0432043e04340420003e0442044704350442043e0432042000320420004404300439043b044b04$$ENDHEX$$', '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF','$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel','$$HEX12$$1f0435044004350432043504410442043804200032042000$$ENDHEX$$"$$HEX10$$1f0440043e0431043b0435043c043d044b043504$$ENDHEX$$"','$$HEX11$$1204350440043d04430442044c042000380437042000$$ENDHEX$$"$$HEX10$$1f0440043e0431043b0435043c043d044b044504$$ENDHEX$$"'}

ddlb_action.Reset()
int li_idx

FOR li_idx = 1 TO UpperBound(ls_items)
	ddlb_action.AddItem(ls_items[li_idx])
NEXT	

//$$HEX4$$1f04400435043404$$ENDHEX$$. $$HEX3$$30043a044204$$ENDHEX$$
dw_list.Object.compute_2.Visible='0'
dw_list.Object.t_1.Visible='0'
//$$HEX9$$1f043e0441044004350434043d0438043a04$$ENDHEX$$
dw_list.Object.rep_type.Visible='0'
dw_list.Object.rep_type_t.Visible='0'
//$$HEX12$$1a0430043d0430043b0420003f0440043e04340430043604$$ENDHEX$$
dw_list.Object.recep_name.Visible='0'
dw_list.Object.recep_name_t.Visible='0'
//$$HEX10$$220438043f0420003e043f043b04300442044b04$$ENDHEX$$
dw_list.Object.com_pay_type_id.Visible='0'
dw_list.Object.com_pay_type_id_t.Visible='0'
//$$HEX17$$21043f043e0441043e04310420003d0430044704380441043b0435043d0438044f04$$ENDHEX$$
dw_list.Object.com_calc_type.Visible='0'
dw_list.Object.com_calc_type_t.Visible='0'
//$$HEX3$$14043e043f04$$ENDHEX$$. $$HEX4$$30043a0442044b04$$ENDHEX$$
dw_list.Object.extend_dvou_act.Visible='0'
dw_list.Object.extend_dvou_act_t.Visible='0'
//$$HEX3$$220438043f04$$ENDHEX$$
dw_list.Object.rep_com_type.Visible='0'
dw_list.Object.rep_com_type_t.Visible='0'
//$$HEX14$$210443043c043c04300420003a0420003e043f043b04300442043504$$ENDHEX$$
dw_list.Object.paym_sum.Visible='0'
dw_list.Object.paym_sum_t.Visible='0'
//$$HEX11$$12043804340420003f043b0430044204350436043004$$ENDHEX$$
dw_list.Object.paymodgrp_id.Visible='0'
dw_list.Object.paymodgrp_id_t.Visible='0'
//$$HEX5$$1b043e04330438043d04$$ENDHEX$$
dw_list.Object.login.Visible='0'
dw_list.Object.login_t.Visible='0'
//$$HEX6$$1b043e04330438043d042000$$ENDHEX$$($$HEX10$$3a0442043e04200041043e043704340430043b04$$ENDHEX$$)
dw_list.Object.creator_login.Visible='0'
dw_list.Object.creator_login_t.Visible='0'
//$$HEX13$$2d043a0441043f043e04400442042000320420001e0421042104$$ENDHEX$$
dw_list.Object.export_status.Visible='0'
dw_list.Object.export_status_t.Visible='0'
//$$HEX14$$21044204300442044c044f04200031044e0434043604350442043004$$ENDHEX$$
dw_list.Object.department_code.Visible='0'
dw_list.Object.department_code_t.Visible='0'
//$$HEX9$$14043e043a0443043c0435043d0442042000$$ENDHEX$$CDP
dw_list.Object.cdp_key.Visible='0'
dw_list.Object.cdp_key_t.Visible='0'
//$$HEX4$$1e04440438044604$$ENDHEX$$. $$HEX9$$3f043e0441044004350434043d0438043a04$$ENDHEX$$
dw_list.Object.flag_official.Visible='0'
dw_list.Object.flag_official_t.Visible='0'
//$$HEX9$$120420004004350435044104420440043504$$ENDHEX$$
dw_list.Object.compute_1.Visible='0'
dw_list.Object.compute_1_t.Visible='0'
//$$HEX20$$1d04300438043c0435043d043e04320430043d043804350420004004350435044104420440043004$$ENDHEX$$
dw_list.Object.reestr_name.Visible='0'
dw_list.Object.reestr_name_t.Visible='0'
//B2B
dw_list.Object.b2b.Visible='0'
dw_list.Object.b2b_t.Visible='0'
//$$HEX15$$21044204300442044304410420003e0442043f044004300432043a043804$$ENDHEX$$
dw_list.Object.send_state_look.Visible='0'
dw_list.Object.send_state_look_t.Visible='0'
//$$HEX9$$18043c044f0420004404300439043b043004$$ENDHEX$$
dw_list.Object.rep_full_name.Visible='0'
dw_list.Object.rep_full_name_t.Visible='0'
//$$HEX15$$1f04430442044c04200041043e044504400430043d0435043d0438044f04$$ENDHEX$$
dw_list.Object.send_path.Visible='0'
dw_list.Object.send_path_t.Visible='0'
//$$HEX23$$1a0430043d0430043b0420003f0440043e0434043004360420003f043e0441044004350434043d0438043a043004$$ENDHEX$$
dw_list.Object.recep_id.Visible='0'
dw_list.Object.recep_id_t.Visible='0'
//$$HEX34$$18043d0444043e0440043c043004460438044f0420003f043e04200032044b043f043e043b043d0435043d0438044e04200034043504390441044204320438044f042000$$ENDHEX$$($$HEX19$$3d043504200041043e044504400430043d044f043504420441044f0420003204200011041404$$ENDHEX$$)
dw_list.Object.oper_info.Visible='0'
dw_list.Object.oper_info_t.Visible='0'
//$$HEX15$$2d043b0435043a04420440043e043d043d044b043904200010043a044204$$ENDHEX$$
dw_list.Object.sign_elec.Visible='0'
dw_list.Object.sign_elec_t.Visible='0'
//$$HEX21$$140430044204300420003e0442043f044004300432043a04380420003d04300420002d0426041f042000$$ENDHEX$$/$$HEX7$$1404300442043004200032042000$$ENDHEX$$Email
dw_list.Object.cdp_filial_id.Visible='0'
dw_list.Object.cdp_filial_id_t.Visible='0'
//$$HEX17$$170430043f0440043e04410420003d043004200032044b043f043b04300442044304$$ENDHEX$$
dw_list.Object.req_id.Visible='0'
dw_list.Object.req_id_t.Visible='0'
//$$HEX3$$1a043e043b04$$ENDHEX$$-$$HEX5$$32043e0420001a041204$$ENDHEX$$
dw_list.Object.com_count.Visible='0'
dw_list.Object.com_count_t.Visible='0'
//$$HEX15$$22043004310435043b044c043d044b04390420003d043e043c0435044004$$ENDHEX$$
dw_list.Object.tab_number.Visible='0'
dw_list.Object.tab_number_t.Visible='0'
//$$HEX14$$210443043c043c04300420003a043e043c0438044104410438043904$$ENDHEX$$
dw_list.Object.upd_com_sum.Visible='0'
dw_list.Object.upd_com_sum_t.Visible='0'
//$$HEX11$$220438043f0420004004350435044104420440043004$$ENDHEX$$
dw_list.Object.reestr_type_id.Visible='0'
dw_list.Object.reestr_type_id_t.Visible='0'
//ID $$HEX10$$4004350435044104420440043004200024042304$$ENDHEX$$
dw_list.Object.reestr_id.Visible='0'
dw_list.Object.reestr_id_t.Visible='0'
//$$HEX20$$1a0435043c04200032044b04340430043d04200041043504400442043804440438043a0430044204$$ENDHEX$$
dw_list.Object.doc_issue_place.Visible='0'
dw_list.Object.doc_issue_place_t.Visible='0'
//$$HEX23$$1a043e043c043c0435043d044204300440043804390420003a0420003204380434044304200030043a0442043004$$ENDHEX$$
dw_list.Object.comment_sign_elec.Visible='0'
dw_list.Object.comment_sign_elec_t.Visible='0'
//$$HEX18$$21044204300442044304410420003e043f043b04300442044b04200011041e0421042104$$ENDHEX$$
dw_list.Object.boss_state.Visible='0'
dw_list.Object.boss_state_t.Visible='0'
//$$HEX16$$1a043e043c043c0435043d0442043004400438043904200011041e0421042104$$ENDHEX$$
dw_list.Object.boss_comment.Visible='0'
dw_list.Object.boss_comment_t.Visible='0'
//$$HEX21$$12043a043b044e04470435043d04200032042000400435043504410442044004200011041e0421042104$$ENDHEX$$
dw_list.Object.boss_req.Visible='0'
dw_list.Object.boss_req_t.Visible='0'
//$$HEX9$$1404380432043804370438043e043d042000$$ENDHEX$$
dw_list.Object.division_name.Visible='0'
dw_list.Object.division_name_t.Visible='0'
//$$HEX13$$1f043e043404400430043704340435043b0435043d0438043504$$ENDHEX$$
dw_list.Object.dep_full_name.Visible='0'
dw_list.Object.dep_full_name_t.Visible='0'
//$$HEX13$$21044204300442044304410420003e0442044704350442043004$$ENDHEX$$
dw_list.Object.rep_state.Visible='0'
dw_list.Object.rep_state_t.Visible='0'
//$$HEX18$$1a0443044004300442043e04400420003f043e0441044004350434043d0438043a043004$$ENDHEX$$
dw_list.Object.manager_name.Visible='0'
dw_list.Object.manager_name_t.Visible='0'
end event

public function integer uf_create_multi ();string ls_sql
boolean lb_autocommit
decimal{0} ldec_our_subj_id

ldec_our_subj_id = nvl(dw_filter.object.our_subj_id[1],0)
lb_autocommit = sqlca.autocommit
sqlca.autocommit = true

ls_sql = "drop table #temp_our_subj_id"
 execute immediate :ls_sql;
choose case ldec_our_subj_id
	case -2
		ls_sql = " select subj_id into #temp_our_subj_id from v_sec_our_company where subj_id in ("+is_id_filial+")"
	case -1
		ls_sql =	" select subj_id into #temp_our_subj_id from v_sec_our_company "
	case else
		ls_sql =	" select subj_id into #temp_our_subj_id from v_sec_our_company where subj_id in ("+is_id_filial+")"
end choose	

execute immediate :ls_sql;

sqlca.autocommit = lb_autocommit
return 0


//commit;
//sqlca.autocommit = lb_autocommit
//sqlca.autocommit = true
end function

public function integer uf_print (ref n_cst_golden lnv_golden, string ls_rep_type, string ls_rep_com_type, long ll_row, long ll_flag_official, integer li_copy_count, ref string ls_error);// ************************************************
// Modified: 	29.04.2021	by: Gronskiy 
//     What: 	SYBASE-8102 $$HEX30$$1d043e04320430044f04200044043e0440043c043004200030043a0442043004200034043b044f042000310440043e043a04350440043e0432042000$$ENDHEX$$( $$HEX13$$42044004350431043e04320430043d0438043504200026041104$$ENDHEX$$)
// ************************************************
// Modified: 	03.06.2021	by: Gronskiy 
//     What: 	SYBASE-8168 $$HEX25$$20043504340430043a044204380440043e04320430043d0438043504200030043a04420430042000140412041e0423042000$$ENDHEX$$($$HEX17$$3d04430436043d043e04200032044b0432043e043404380442044c04200032042000$$ENDHEX$$Excel $$HEX4$$38043b0438042000$$ENDHEX$$PDF)
// ************************************************
// ************************************************
//Modified: 	08.06.2021	by: Gronskiy
//     What: 	SYBASE-8431 $$HEX42$$14043e044004300431043e0442043a043004200032044b0433044004430437043a043804200030043a0442043e0432042000380420001404210420003f043e0420003a043004420430043b043e04330430043c04$$ENDHEX$$
// ************************************************
// Modified: 4.08.2021	by: Gronskiy
//     What: 	SYBASE-8374 $$HEX46$$1d0435044104420430043d0434043004400442043d0430044f04200044043e0440043c043004200030043a044204300420003204200010041804210420003f043004400442043d043504400420001304300437043f0440043e043c04$$ENDHEX$$
//					SYBASE-9310 Gourin	07-02-2022
// ************************************************
// SYBASE-17221  $$HEX60$$14043e044004300431043e0442043a043004200038043d044204350440044404350439044104300420003e0442044704350442043e043204200034043b044f0420004304470435044204300420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e04320420002000$$ENDHEX$$ABogachenkov 25.07.2025
//     $$HEX15$$14043e0431043004320438043b04200032044b0437043e04320420004404$$ENDHEX$$-$$HEX32$$46043804380420003f043504470430044204380420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e04320420002000$$ENDHEX$$of_motivational_act 
// ************************************************
//SYBASE-11042 $$HEX51$$18043d0434043804320438043404430430043b044c043d0430044f04200044043e0440043c043004200030043a0442043004200010041a04110420001004310441043e043b044e0442042000110430043d043a04090009000900270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.  20.11.2025
/////////////////////////////////////////////////////////////////////////////////////
integer 		li_res
long 			ll_count

decimal		ld_entity_id			//ID $$HEX16$$3f043e0441044004350434043d0438043a043004200032042000100418042104$$ENDHEX$$, $$HEX24$$3f043e0420003a043e0442043e0440043e043c04430420004104340435043b0430043d0420003e044204470435044204$$ENDHEX$$.
decimal		ld_mis_ag_id		//MIS_AG_ID $$HEX19$$34043e0433043e0432043e044004300420003f043e0441044004350434043d0438043a043004$$ENDHEX$$, $$HEX24$$3f043e0420003a043e0442043e0440043e043c04430420004104340435043b0430043d0420003e044204470435044204$$ENDHEX$$.
integer		li_rc
long			ll_rep_id
string			ls_system

lnv_golden.inv_oleobject.visible = false 

ld_entity_id = dw_list.getitemdecimal( ll_row, "entity_id")
ld_mis_ag_id =  dw_list.getitemdecimal( ll_row, "ag_id")
ll_rep_id = dw_list.GetItemDecimal(ll_row, "rep_id")

//Sybase-3021 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. //$$HEX29$$1f0440043e043204350440044f0435043c042000410442043004420443044104200034043e0432043504400435043d043d043e04410442043804$$ENDHEX$$

//$$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2020-01-22 $$HEX35$$1f0440043e043204350440044f043b043804200043043604350420003f043504400435043404200032044b0437043e0432043e043c042000440443043d043a04460438043804$$ENDHEX$$. $$HEX18$$1a0440043e0435043c0420003a043e04340420003f0440043e043204350440043a043804$$ENDHEX$$. 
//long ll_check_dover_date
//ll_check_dover_date = long(nvl(dw_list.object.check_dover_date[ll_row], 0))
//$$HEX13$$1e043104400430043104300442044b043204300435043c042000$$ENDHEX$$ib_scip_forming = true  - $$HEX36$$3e043104350441043f043504470438043204300435043c0420003f044004350440044b04320430043d0438043504200044043e0440043c04380440043e04320430043d0438044f04$$ENDHEX$$
//if ll_check_dover_date > 0  and ib_scip_forming then

//if ll_check_dover_date > 0 then
//	if MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", is_name_rep + "~r$$HEX60$$1d043e043c0435044004200034043e0432043504400435043d043d043e0441044204380420003f043e0434043f043804410430043d0442043004200013042004210420003d043504200034043504390441044204320443043504420420003d04300420003404300442044304200030043a04420430042000$$ENDHEX$$~r~r" + & 
//					"$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?", Question!, YesNo!) <>1 then return -1
//end if

//is_MicroHelp = is_MicroHelp + " $$HEX8$$240443043d0446043a0438044f042000$$ENDHEX$$uf_print()."
w_frame_ag.SetMicroHelp(is_MicroHelp + " $$HEX8$$240443043d0446043a0438044f042000$$ENDHEX$$uf_print().")

if (MID(ls_rep_type,1, 1) = "A"  or MID(ls_rep_type, 1, 1) = 'B') and ls_rep_com_type = "C" then
	
	IF ld_entity_id =57586 then
		
		select count(*) 
		INTO :li_rc
		from ais_entity_ext_param
		where 
			param_name ='AOTemplate' AND 
			entity_id = :ld_entity_id AND
			ag_id = :ld_mis_ag_id AND
			num_param = 23;
			
		IF li_rc >0 THEN
		// $$HEX45$$1f0435044704300442044c04200038043d0434043804320438043404430430043b044c043d043e0433043e04200030043a04420430042000410420003d043e043c04350440043e043c0420003a043e0440043e0431043a043804$$ENDHEX$$.
			is_MicroHelp = is_MicroHelp + " $$HEX45$$1f0435044704300442044c04200038043d0434043804320438043404430430043b044c043d043e0433043e04200030043a04420430042000410420003d043e043c04350440043e043c0420003a043e0440043e0431043a043804$$ENDHEX$$."
			w_frame_ag.SetMicroHelp(is_MicroHelp)
			lnv_golden.is_MicroHelp = is_MicroHelp
			li_res = lnv_golden.uf_print_broker_box_number(ll_rep_id, li_copy_count, cbx_group.Checked, ref  ls_error)
		end if
	else
		select 
			count(*) 
		INTO
			 :li_rc
		from   
			ais_entity_ext_param
		where 
			param_name ='AOTemplate' AND 
			entity_id = :ld_entity_id AND
			ag_id = :ld_mis_ag_id AND
			num_param>=24 AND
			num_param NOT IN (25,26);
			
		if li_rc = 0 then
			//ld_mis_ag_id =  dw_list.getitemdecimal( 1, "rep_ag_id")
			ld_mis_ag_id =  dw_list.getitemdecimal( ll_row, "rep_ag_id") //SYBASE-8102
			
			select count(*) 
			INTO 	:li_rc
			from 	ais_entity_ext_param
			where param_name ='AOTemplate' AND 
					entity_id = :ld_entity_id AND
					ag_id = :ld_mis_ag_id AND
					num_param >= 24 AND
					num_param NOT IN (25,26);
		end if
		
		if li_rc = 0 then
			ld_mis_ag_id =  dw_list.getitemdecimal( ll_row, "rep_ag_id") //SYBASE-8102
			
			select count(*) 
			INTO :li_rc
			from ais_entity_ext_param
			where 
				param_name ='AOTemplate' AND 
				entity_id = :ld_entity_id AND
				ag_id = :ld_mis_ag_id AND
				(num_param between 24 and 65 OR num_param = 77)	//Gurin SYBASE-9455
				using SQLCA;
		END IF
			
		IF li_rc > 0 THEN
			is_MicroHelp = is_MicroHelp + " $$HEX27$$1f0435044704300442044c04200038043d0434043804320438043404430430043b044c043d043e0433043e04200030043a0442043004$$ENDHEX$$. $$HEX8$$240443043d043a04460438044f042000$$ENDHEX$$uf_print_broker_template."
			w_frame_ag.SetMicroHelp(is_MicroHelp)
			lnv_golden.is_MicroHelp = is_MicroHelp
			if ld_entity_id = 6614 and ld_mis_ag_id = 312341 then	//SYBASE-11042 $$HEX57$$18043d0434043804320438043404430430043b044c043d0430044f04200044043e0440043c043004200030043a0442043004200010041a04110420001004310441043e043b044e0442042000110430043d043a042000200034043b044f04200034043e0433043e0432043e04400430042000$$ENDHEX$$ID = 312341			$$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.  20.11.2025
																					// SUPRT-15990 $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.  23.01.2026
					li_res = lnv_golden.uf_print_broker_template_6614(ll_rep_id, li_copy_count, cbx_group.Checked, ref  ls_error)
			Else
				choose case ld_entity_id
					case 42958 //SYBASE-9455 $$HEX46$$1d0435044104420430043d0434043004400442043d0430044f04200044043e0440043c043004200030043a044204300420001f0410041e0420002104310435044004310430043d043a04200020043e04410441043804380420000900$$ENDHEX$$Gurin	//SUPRT-11383 Gurin	03-12-2024
						li_res = lnv_golden.uf_print_broker_template_9465(ll_rep_id, li_copy_count, cbx_group.Checked, ref  ls_error)
					case 23487 //SYBASE-8374 $$HEX9$$110410041d041a04200013041f0411042000$$ENDHEX$$($$HEX2$$10041e04$$ENDHEX$$)
						li_res = lnv_golden.dynamic uf_print_broker_template_8374(ll_rep_id, li_copy_count, cbx_group.Checked, ref  ls_error)
					case 66643 //SYBASE-8102 $$HEX4$$1e041e041e042000$$ENDHEX$$"$$HEX24$$210442044004300445043e0432043e0439042000310440043e043a043504400420001e043f04420438043c0443043c04$$ENDHEX$$"
						li_res = lnv_golden.uf_print_broker_template_8102(ll_rep_id, li_copy_count, cbx_group.Checked, ref  ls_error)
					CASE 67168 //SYBASE-9310 C$$HEX27$$42044004300445043e0432043e04350420003004330435043d0442044104420432043e0420001e041f04220418041c0423041c042000$$ENDHEX$$Gurin	
						li_res = lnv_golden.uf_print_broker_template_9310(ll_rep_id, li_copy_count, cbx_group.Checked, ref  ls_error)
					CASE 78031 //SYBASE-16932 $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.  01.11.2025	
						li_res = lnv_golden.of_agent_report_test(ll_rep_id, li_copy_count, cbx_group.Checked, ref ls_error)
					case else
						li_res = lnv_golden.uf_print_broker_template(ll_rep_id, li_copy_count, cbx_group.Checked, ref  ls_error)					
				end choose
			      //li_res = lnv_golden.uf_print_broker_template(ll_rep_id, li_copy_count, cbx_group.Checked, ref  ls_error)
			End if
			return li_res
		end if
	end if

	if li_res < 0 then 
				MessageBox ("$$HEX43$$1e044804380431043a04300420003f044004380420003f0435044704300442043804200038043d0434043804320438043404430430043b044c043d043e043904200044043e0440043c044b04200010043a0442043004$$ENDHEX$$.", &
									"Error = " +ls_error + "~r~n" + &
									"$$HEX6$$1f0435044704300442044c04$$ENDHEX$$/$$HEX27$$32044b0433044004430437043a0430042000320420004404300439043b0420003e044104420430043d043e0432043b0435043d043004$$ENDHEX$$!", StopSign!, OK!)
	end if

	is_MicroHelp = is_MicroHelp + " $$HEX8$$240443043d0446043a0438044f042000$$ENDHEX$$uf_print()."
	//IF cbx_test.Checked = TRUE THEN
	//SYBASE-7577 $$HEX11$$2004300437044004300431043e0442043a0430042000$$ENDHEX$$- $$HEX29$$120435044004410442043a04300420003d043e0432043e043904200044043e0440043c044b04200030043a04420430042000140412041e042304$$ENDHEX$$
	//$$HEX7$$1f044204380447043a0430042000$$ENDHEX$$cbx_dvou $$HEX47$$3f0435044004350432043504340435043d04300420003204200040043504360438043c0420003f0435044704300442043804200030043a0442043e0432042000140412041e04230420003204200044043e0440043c043004420435042000$$ENDHEX$$2021.
	//$$HEX18$$150441043b043804200035045104200043044104420430043d043e043204380442044c04$$ENDHEX$$, $$HEX19$$3204370432043e04340438043c0420003f043504400435043c0435043d043d0443044e042000$$ENDHEX$$lnv_golden.ib_dvou2021 $$HEX19$$38042000410431044004300441044b043204300435043c0420003f044204380447043a044304$$ENDHEX$$.
	//2021-02-08 $$HEX9$$2104350434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX7$$1f044204380447043a0443042000$$ENDHEX$$cbx_dvou.checked $$HEX8$$41043f0440044f04420430043b042000$$ENDHEX$$($$HEX14$$3d043504200043044104420430043d043e0432043b0435043d043004$$ENDHEX$$!).
	if cbx_dvou.checked then 
		lnv_golden.ib_dvou2021 = True
		cbx_dvou.checked = False
	end if
	if cbx_dvou.checked and ll_flag_official = 3 then
			if rb_30.checked then
				is_MicroHelp = is_MicroHelp + " $$HEX8$$240443043d043a04460438044f042000$$ENDHEX$$of_agent_report_dvou."
				w_frame_ag.SetMicroHelp(is_MicroHelp)
				lnv_golden.is_MicroHelp = is_MicroHelp
				li_res = lnv_golden.of_agent_report_dvou(ll_rep_id, li_copy_count, cbx_group.Checked,  ls_error)
			elseif rb_72.checked then
				is_MicroHelp = is_MicroHelp + " $$HEX8$$240443043d043a04460438044f042000$$ENDHEX$$of_agent_report_dvou72."
				w_frame_ag.SetMicroHelp(is_MicroHelp)
				lnv_golden.is_MicroHelp = is_MicroHelp
				li_res = lnv_golden.of_agent_report_dvou72(ll_rep_id, li_copy_count, cbx_group.Checked,  ls_error)
			else
				is_MicroHelp = is_MicroHelp + " $$HEX8$$240443043d043a04460438044f042000$$ENDHEX$$of_agent_report_dvou_old."
				w_frame_ag.SetMicroHelp(is_MicroHelp)
				lnv_golden.is_MicroHelp = is_MicroHelp
				li_res = lnv_golden.of_agent_report_dvou_old(ll_rep_id, li_copy_count, cbx_group.Checked,  ls_error)
			end if
	else
		is_MicroHelp = is_MicroHelp + " $$HEX8$$240443043d043a04460438044f042000$$ENDHEX$$of_agent_report_test."
		w_frame_ag.SetMicroHelp(is_MicroHelp)
		lnv_golden.is_MicroHelp = is_MicroHelp
		li_res = lnv_golden.of_agent_report_test(ll_rep_id, li_copy_count, cbx_group.Checked,  ls_error)
	end if

				
elseif left(ls_rep_type,1) = "A" and ls_rep_com_type = "+" then
	is_MicroHelp = is_MicroHelp + " $$HEX8$$240443043d043a04460438044f042000$$ENDHEX$$of_report_osago."
	w_frame_ag.SetMicroHelp(is_MicroHelp)
	lnv_golden.is_MicroHelp = is_MicroHelp
	li_res = lnv_golden.of_report_osago(ll_rep_id, nvl(dw_list.GetItemString(ll_row, "rep_number"),'$$HEX5$$1e044104300433043e04$$ENDHEX$$'))

elseif ls_rep_type = "S" and ls_rep_com_type = "C" then
	is_MicroHelp = is_MicroHelp + " $$HEX8$$240443043d043a04460438044f042000$$ENDHEX$$of_sale_report."
	w_frame_ag.SetMicroHelp(is_MicroHelp)
	lnv_golden.is_MicroHelp = is_MicroHelp
	li_res = lnv_golden.of_sale_report(ll_rep_id, li_copy_count,  cbx_group.Checked, ls_error)

elseif (ls_rep_type = 'A' or ls_rep_type = 'B') and pos ('MQY', nvl (ls_rep_com_type,' ')) > 0 then
	// SYBASE-17221  $$HEX60$$14043e044004300431043e0442043a043004200038043d044204350440044404350439044104300420003e0442044704350442043e043204200034043b044f0420004304470435044204300420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e04320420002000$$ENDHEX$$ABogachenkov 25.07.2025
	is_MicroHelp = is_MicroHelp + " $$HEX8$$240443043d043a04460438044f042000$$ENDHEX$$of_motivational_act."
	w_frame_ag.SetMicroHelp (is_MicroHelp)
	lnv_golden.is_MicroHelp = is_MicroHelp
	li_res = lnv_golden.of_motivational_act (ll_rep_id, li_copy_count, ls_error)
				
elseif ls_rep_com_type = "M" then
	is_MicroHelp = is_MicroHelp + " $$HEX8$$240443043d043a04460438044f042000$$ENDHEX$$of_manager_report."
	w_frame_ag.SetMicroHelp(is_MicroHelp)
	lnv_golden.is_MicroHelp = is_MicroHelp
	li_res = lnv_golden.of_manager_report(ll_rep_id, li_copy_count, ls_error)
	
elseif ls_rep_com_type = "R" then
	is_MicroHelp = is_MicroHelp + " $$HEX8$$240443043d043a04460438044f042000$$ENDHEX$$of_ar_report."
	w_frame_ag.SetMicroHelp(is_MicroHelp)
	lnv_golden.is_MicroHelp = is_MicroHelp
	li_res = lnv_golden.of_ar_report(ll_rep_id, li_copy_count, cbx_group.Checked, ls_error)
end if

//2021-12-14 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX12$$1a043e04340420003d0438043604350420003f043e042000$$ENDHEX$$SYBASE-8168 $$HEX32$$3f043504400435043d043504410451043d042000320420003a043e04340420003a043d043e043f043a043804200014043504390441044204320438044f042000$$ENDHEX$$"$$HEX21$$12044b0432043e04340420003e0442044704510442043e0432042000320420004404300439043b044b04$$ENDHEX$$".
////<!-- SYBASE-8168
//If (ddlb_action.text =  "$$HEX21$$12044b0432043e04340420003e0442044704350442043e0432042000320420004404300439043b044b04$$ENDHEX$$" or ddlb_action.text = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel") and cbx_pdf.checked and not li_res < 0 Then
//	 
//	string ls_file_name, ls_file_full_name, ls_file_path, ls_file_name_noext
//	oleobject lnv_oleobject
//	
//	ls_file_full_name = lnv_golden.is_file_Full_Name
//	
//	lnv_oleobject = lnv_golden.inv_oleobject 
//	//lnv_oleobject.visible = false
//	//lnv_oleobject.Workbooks.open(ls_file_full_name)
//	
//	ls_file_name_noext = lnv_golden.is_file_Name
//	If ddlb_action.text = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" Then
//		ls_file_path = lnv_golden.is_send_path //$$HEX14$$38043704200041043f044004300432043e0447043d0438043a043004$$ENDHEX$$
//	Else
//		ls_file_path = lnv_golden.is_file_path
//	End If
//	ls_file_name = ls_file_path + '\' + ls_file_name_noext +  '.pdf'
//	lnv_oleobject.DisplayAlerts = False
//	lnv_oleobject.ActiveWorkBook.ExportAsFixedFormat(0, ls_file_name ,0)
//	lnv_oleobject.DisplayAlerts = True
//	
//	If cbx_xls.checked = false Then
//		lnv_oleobject.ActiveWorkBook.close()
//		If ddlb_action.text = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" Then
//			ls_file_name = ls_file_path + '\' + ls_file_name_noext +  '.xlsx'			
//		Else
//			ls_file_name = ls_file_full_name
//		End If
//		FileDelete(ls_file_name)
//	End If
//End If
////-->
//
return li_res
end function

public function integer uf_mail (decimal ad_req_id, decimal ad_entity_id, string as_tema, string as_message, string as_operation, ref string as_err);//PolusVl 04/04/2016 Sybase-3334
int	li_cnt, li_ret
string	ls_err,  ls_frommail, ls_tomail[]
string	ls_err_text, ls_curator, ls_curmail
decimal	ld_entity_detail 

li_ret = 1

select max(a2.entity_data_id) into :ld_entity_detail from ais_entity_data a1
inner join ais_entity_data a2 on a1.curator_id = a2.entity_id
where a1.entity_id = :ad_entity_id and 
IsNull(a1.flag_not_used, 'N') = 'N' and a1.date_to is null
and IsNull(a2.flag_not_used, 'N') = 'N' and a2.date_to is null;

if IsNull(ld_entity_detail) Then ld_entity_detail = 0

If ld_entity_detail = 0 Then 
	as_err = "$$HEX23$$1a0443044004300442043e044004200034043b044f0420003f043e0441044004350434043d0438043a0430042000$$ENDHEX$$entity_id= " + string(ld_entity_detail) + " $$HEX12$$3d04350420003e043f0440043504340435043b0435043d04$$ENDHEX$$!"
	return -1
end if	

select entity_email, entity_name into :ls_curmail, :ls_curator 
from ais_entity_data where entity_data_id = :ld_entity_detail;

if nvl(ls_curmail,"") = "" Then
	as_err = "email $$HEX9$$3a0443044004300442043e04400430042000$$ENDHEX$$" + ls_curator + " $$HEX12$$3d04350420003e043f0440043504340435043b0435043d04$$ENDHEX$$!"
	return -1
end if	

choose case as_operation
	case "P"
		select Count(*) into :li_cnt from mis.dbo.mis_request_error_audit where req_id = :ad_req_id and  error_status = 'A' and action = 'S';
	case "E"
		select Count(*) into :li_cnt from dbo.mis_report_error_audit where rep_id = :ad_req_id and  error_status = 'A' and action = 'S';
	case else
		select Count(*) into :li_cnt from mis.dbo.mis_request_error_audit where req_id = :ad_req_id and  error_status = 'A' and action = 'S';
end choose		

if li_cnt > 0 Then 
	as_err = "$$HEX21$$21043e043e043104490435043d043804350420003f043e042000370430043f0440043e04410443042000$$ENDHEX$$" + string(ad_req_id) + " $$HEX14$$43043604350420003e0442043f044004300432043b0435043d043e04$$ENDHEX$$!"
	return 0
end if	

ls_frommail = "Report_KV@renins.com" //"AISRequestsErrors@renins.com"
ls_tomail[1] = ls_curmail
//ls_tomail = {"vpolushin@renins.com" }
if gf_sendmail( as_message, as_tema,  ls_frommail, ls_tomail, ls_err  ) >= 0 Then
	
	ls_err_text = ls_curmail  + "   " + as_message
	
	choose case as_operation
		case "P"
			insert into mis.dbo.mis_request_error_audit ( req_id, error_status, action, login, log_date, error_text )
			values (:ad_req_id, 'A', 'S', suser_name(), getdate(), :ls_err_text);
			as_err = "$$HEX7$$1e044804380431043a0430042000$$ENDHEX$$insert into mis.dbo.mis_request_error_audit - "
		case "E"
			insert into mis_report_error_audit ( rep_id, error_status, action, login, log_date, error_text )
			values (:ad_req_id, 'A', 'S', suser_name(), getdate(), :ls_err_text);
			as_err = "$$HEX7$$1e044804380431043a0430042000$$ENDHEX$$insert into mis_report_error_audit - "
		case else
			insert into mis.dbo.mis_request_error_audit ( req_id, error_status, action, login, log_date, error_text )
			values (:ad_req_id, 'A', 'S', suser_name(), getdate(), :ls_err_text);
			as_err = "$$HEX7$$1e044804380431043a0430042000$$ENDHEX$$insert into mis.dbo.mis_request_error_audit - "
	end choose		
	
	if sqlca.sqlcode <> 0 Then
		as_err = as_err + sqlca.sqlerrtext
		Rollback;
		 li_ret = -1
	else	
		Commit;
	end if
end if	

as_err =  "$$HEX38$$21043e043e043104490435043d04380435042000430441043f04350448043d043e0420003e0442043f044004300432043b0435043d043e0420003a0443044004300442043e04400443042000$$ENDHEX$$" + ls_curator + " ( " + ls_curmail + " )"
Return 1
end function

public function integer uf_mail_attachment (string as_message, string as_tema, datastore ads_attachment, string as_operation, ref string as_err);//PolusVl 04/05/2016 Sybase-3334
// uf_mail_attachment( ls_mess, ls_tema, lds_attachment, "E", ls_err )
int	li_cnt, li_ret, i, j
string	ls_err,  ls_frommail, ls_tomail[], ls_attach[]
string	ls_err_text, ls_curator, ls_curmail, ls_curmail_old, ls_message, ls_tema
decimal	ld_entity_detail , ld_entity_id, ld_req_id
datastore	lds_attach, lds_arr[]

li_ret = 1
ls_frommail = "Report_KV@renins.com" //"AISRequestsErrors@renins.com"

for i = 1 to ads_attachment.RowCount()
	
	ld_entity_id = ads_attachment.GetItemNumber( i, "entity_id" ) 
	
	select max(a2.entity_data_id) into :ld_entity_detail from ais_entity_data a1
	inner join ais_entity_data a2 on a1.curator_id = a2.entity_id
	where a1.entity_id = :ld_entity_id and 
	IsNull(a1.flag_not_used, 'N') = 'N' and a1.date_to is null
	and IsNull(a2.flag_not_used, 'N') = 'N' and a2.date_to is null;
	
	if IsNull(ld_entity_detail) Then ld_entity_detail = 0
	
	If ld_entity_detail = 0 Then continue
	
	select entity_email, entity_name into :ls_curmail, :ls_curator 
	from ais_entity_data where entity_data_id = :ld_entity_detail;
	
	if nvl(ls_curmail,"") <> "" Then
		ads_attachment.SetItem( i, "email", ls_curmail )
	end if		
next	

ads_attachment.SetFilter("email<>''")
ads_attachment.Filter()

if ads_attachment.RowCount() <> 0 Then
	
	ads_attachment.SetSort("email a")
	
	lds_attach = create datastore
	lds_attach.DataObject = ads_attachment. DataObject
	lds_attach.SetTransObject(sqlca)
	
	ls_curmail_old = ads_attachment.GetItemString( 1, "email" )
	for i = 1 to ads_attachment.RowCount()
		ls_curmail = ads_attachment.GetItemString( i, "email" )

		if ls_curmail <> ls_curmail_old Then
			
			ls_tomail[1] = ls_curmail
			//ls_tomail = {"vpolushin@renins.com" }
			
			lds_arr[1] = lds_attach
			if gf_sendmailattachment( as_message, as_tema,  ls_frommail, ls_tomail, ls_attach, lds_arr, ls_err  ) >= 0 Then
				
				ls_err_text = ls_curmail  + "   " + as_message
				
				for j = 1 to lds_attach.RowCount()
					ld_req_id = lds_attach.GetItemDecimal( j, "id_$$HEX7$$370430043f0440043e0441043004$$ENDHEX$$" )
					
					choose case as_operation
						case "P"
							insert into mis.dbo.mis_request_error_audit ( req_id, error_status, action, login, log_date, error_text )
							values (:ld_req_id, 'A', 'S', suser_name(), getdate(), :ls_err_text);
							as_err = "$$HEX7$$1e044804380431043a0430042000$$ENDHEX$$insert into mis.dbo.mis_request_error_audit - "
						case "E"
							ld_req_id = lds_attach.GetItemDecimal( j, "rep_id" )
							insert into mis_report_error_audit ( rep_id, error_status, action, login, log_date, error_text )
							values (:ld_req_id, 'A', 'S', suser_name(), getdate(), :ls_err_text);
							as_err = "$$HEX7$$1e044804380431043a0430042000$$ENDHEX$$insert into mis_report_error_audit - "
						case else
							insert into mis.dbo.mis_request_error_audit ( req_id, error_status, action, login, log_date, error_text )
							values (:ld_req_id, 'A', 'S', suser_name(), getdate(), :ls_err_text);
							as_err = "$$HEX7$$1e044804380431043a0430042000$$ENDHEX$$insert into mis.dbo.mis_request_error_audit - "
					end choose		
					
					if sqlca.sqlcode <> 0 Then
						as_err = as_err + sqlca.sqlerrtext
						Rollback;
						 li_ret = -1
					else	
						Commit;
					end if
				next
				
			end if	
			ls_curmail_old = ls_curmail
			lds_attach.RowsMove(1, lds_attach.RowCount(), Primary!, lds_attach, 1, Delete!)
		end if
		ads_attachment.RowsCopy(i, i, Primary!, lds_attach, 1, Primary!)
	next

	ls_tomail[1] = ls_curmail
	//ls_tomail = {"vpolushin@renins.com" }
	
	lds_arr[1] = lds_attach
	if gf_sendmailattachment( as_message, as_tema,  ls_frommail, ls_tomail, ls_attach, lds_arr, ls_err  ) >= 0 Then
		
		ls_err_text = ls_curmail  + "   " + as_message
		for j = 1 to lds_attach.RowCount()
			ld_req_id = lds_attach.GetItemDecimal( j, "id_$$HEX7$$370430043f0440043e0441043004$$ENDHEX$$" )
			
			choose case as_operation
				case "P"
					insert into mis.dbo.mis_request_error_audit ( req_id, error_status, action, login, log_date, error_text )
					values (:ld_req_id, 'A', 'S', suser_name(), getdate(), :ls_err_text);
					as_err = "$$HEX7$$1e044804380431043a0430042000$$ENDHEX$$insert into mis.dbo.mis_request_error_audit - "
				case "E"
					ld_req_id = lds_attach.GetItemDecimal( j, "rep_id" )
					insert into mis_report_error_audit ( rep_id, error_status, action, login, log_date, error_text )
					values (:ld_req_id, 'A', 'S', suser_name(), getdate(), :ls_err_text);
					as_err = "$$HEX7$$1e044804380431043a0430042000$$ENDHEX$$insert into mis_report_error_audit - "
				case else
					insert into mis.dbo.mis_request_error_audit ( req_id, error_status, action, login, log_date, error_text )
					values (:ld_req_id, 'A', 'S', suser_name(), getdate(), :ls_err_text);
					as_err = "$$HEX7$$1e044804380431043a0430042000$$ENDHEX$$insert into mis.dbo.mis_request_error_audit - "
			end choose		
			
			if sqlca.sqlcode <> 0 Then
				as_err = as_err + sqlca.sqlerrtext
				Rollback;
				 li_ret = -1
			else	
				Commit;
			end if
		next
		
	end if	
	
	destroy lds_attach
	
end if	

return li_ret
end function

public function string uf_get_errors (decimal ad_rep_id);int i
string	ls_ret
datastore	lds

if not (ad_rep_id > 0) Then return ""

lds = create datastore
lds.DataObject = "d_report_error"
lds.SetTransObject( sqlca )
lds.Retrieve(ad_rep_id)

for i = 1 to lds.RowCount()
	ls_ret = ls_ret + " ; " + lds.GetItemString( i, "error_text" )
next	
ls_ret = mid( ls_ret, 4 )

destroy lds

Return ls_ret
end function

public function long uf_set_generated_reports (datastore ads);// SYBASE-9490 Gurin $$HEX12$$3f043504400435043404300435043c042000380437042000$$ENDHEX$$w_generate_report_result 
// DataStore d_ds_generate_report_result $$HEX28$$410420004104330435043d0435044004380440043e04320430043d043d044b043c0438042000400435043f043e044004420430043c043804$$ENDHEX$$
DEC			ldec_eport_id
LONG			ll_row,				&
				ll_rows
STRING		ls_User_Login
DATETIME 	ldt_generation_start
SetPointer(HourGlass!)

IF IsValid(ads) AND NOT IsNull(ads) THEN
	ll_rows = ads.RowCount()

	SQLCA.Autocommit = TRUE	//Should it be here or inside uf_retrieve_report_by_id()??? 
	
	TriggerEvent('ue_retrieve_dddw')

	// SYBASE-10832. $$HEX8$$25043e0445043b043e04320420001004$$ENDHEX$$. 06.04.2023
	SELECT upper(suser_name()) INTO :ls_User_Login FROM (select 'One' as 'X') T using sqlca;

	FOR ll_row = 1 TO ll_rows
		ldec_eport_id = ads.GetItemDecimal(ll_row, 'rep_id')
		// SYBASE-10832. $$HEX8$$25043e0445043b043e04320420001004$$ENDHEX$$. 06.04.2023	
		ldt_generation_start = ads.GetItemDateTime(ll_row, 'generation_start')
		if isnull(idt_gen_date_from) or idt_gen_date_from = DateTime(Date('1900-01-01'))  then idt_gen_date_from = ldt_generation_start
		if isnull(idt_gen_date_to) or idt_gen_date_to = DateTime(Date('1900-01-01')) then idt_gen_date_to = ldt_generation_start
		// --------------------------------------------
		IF ldec_eport_id > 0 THEN
			uf_retrieve_report_by_id(ldec_eport_id, ls_User_Login)
		END IF
		// SYBASE-10832. $$HEX8$$25043e0445043b043e04320420001004$$ENDHEX$$. 06.04.2023
		if idt_gen_date_from > ldt_generation_start then 	idt_gen_date_from = ldt_generation_start
		if idt_gen_date_to < ldt_generation_start then idt_gen_date_to = ldt_generation_start
		// --------------------------------------------
	END FOR
	SQLCA.Autocommit = FALSE
ELSE
	MessageBox('$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$', '$$HEX34$$2104330435043d0435044004380440043e04320430043d043d044b04350420003e0442044704350442044b0420003d04350420003f04350440043504340430043d044b04$$ENDHEX$$!')
END IF

RETURN 0
end function

public function boolean uf_retrieve_report_by_id (decimal adec_rep_id, string astr_login);STRING		ls_system,				&
				ls_rep_com_type,		&
				ls_rep_number,			&
				ls_rep_state,			&
				ls_mid_type,			&
				ls_cdp,					&
				ls_act_number,			&
				ls_manager_name,		&
				ls_recep_name,			&
				ls_agent_recep_name,	&
				ls_paymodgrp_id,		&
				ls_reestr_name,		&
				ls_ag_state,			&
				ls_flag_not_actual,	&
				ls_filial_list,	&
				ls_login, &
				ls_cash_flow_code

DATETIME		ldt_date_from,		&
				ldt_date_to,		&
				ldt_generate_date_from,		&
				ldt_generate_date_to
				
LONG			ll_rows,					&
				ll_entity_id,			&
				ll_b2b,					&
				ll_com_pay_type_id,	&
				ll_reestr_flag,		&
				ll_not_send,			&
				ll_com_calc_type_id,	&
				ll_dep_ex,				&
				ll_req_flag,			&
				ll_cdp_flag,			&
				ll_sign_elec,			&
				ll_boss_state, &
				ll_bill_type_filter_id, &
				ll_not_fill_ag_id
				
DEC			ldc_dep_id,				&
				ldc_our_subj_id

SetPointer(hourGlass!)

IF NOT IsValid(ids_list) THEN
	ids_list = CREATE DATASTORE
	
	ids_list.DataObject = 'd_report_list_m'
	ids_list.SetTransObject(SQLCA)
END IF

ids_list.Reset()

IF IsNull(adec_rep_id) OR adec_rep_id < 1 THEN RETURN FALSE

ldc_dep_id 				= -1
ll_entity_id 			= -1
ls_system				= '%'
ls_rep_com_type 		= 'A0'
ldc_our_subj_id 		= 1
ls_rep_number 			= '%'
ls_rep_state 			= '%'
ll_b2b 					= -1
ll_com_pay_type_id 	= -1
ll_reestr_flag			= -1
ll_dep_ex				= 0
ll_req_flag				= -1
ls_act_number			= '%'
ls_recep_name			= '%'
ll_not_send				= 0
ll_com_calc_type_id	= -1
ls_mid_type 			= '%'
ll_cdp_flag				= -1
ls_cdp 					= '%'
ls_manager_name 		= '%'
ls_agent_recep_name 	= '%'
ls_ag_state			 	= '%'
ls_paymodgrp_id		= '%'
ls_flag_not_actual 	= '%'
ls_reestr_name 		= '%'
ll_sign_elec 			= -1
ls_filial_list 		= '1'
ls_login 			= 	astr_login 	// SYBASE-10832. $$HEX8$$25043e0445043b043e04320420001004$$ENDHEX$$. 06.04.2023
ls_cash_flow_code = '%' 		// SYBASE-16145 $$HEX9$$1a043e043b043e043c043804350446042000$$ENDHEX$$04.03.2025
ll_boss_state = 99					// SYBASE-17754 $$HEX5$$27043004330430042000$$ENDHEX$$02.10.2025
ll_bill_type_filter_id = 1			// SUPRT-17693. $$HEX10$$1a043e043b043e043c0438043504460420001404$$ENDHEX$$. 25.05.2026
ll_not_fill_ag_id = 0

ll_rows = ids_list.Retrieve(ldc_dep_id, 			&
									ll_entity_id, 			&
									ls_system,				&
									ldt_date_from,			&
									ldt_date_to,			&
									ls_rep_com_type,		&
									ldc_our_subj_id,		&
									ls_rep_number,			&
									ls_rep_state,			&
									ll_b2b,					&
									ll_com_pay_type_id,	&
									ll_reestr_flag,		&
									ll_dep_ex,				&
									ll_req_flag,			&
									ls_act_number, 		&
									ls_recep_name, 		&
									ll_not_send, 			&
									ll_com_calc_type_id,	& 
									ls_mid_type,			& 
									ll_cdp_flag,			& 
									ls_cdp,					& 
									ls_manager_name,		& 
									ls_agent_recep_name,	&
									ls_ag_state,			&
									ls_paymodgrp_id,		&
									ls_flag_not_actual,	&
									ls_reestr_name,		&
									ll_sign_elec,			&
									adec_rep_id,			&
									ls_filial_list, &
									ls_login, 	&	
									ldt_generate_date_from,		&
									ldt_generate_date_to, &
									ls_cash_flow_code, &
									ll_boss_state, &
									ll_bill_type_filter_id, &
									ll_not_fill_ag_id &
									)

IF ll_rows > 0 THEN
	ids_list.RowsMove(1, ll_rows, Primary!, dw_list, dw_list.RowCount() + 1, Primary!)
	RETURN TRUE
END IF	

RETURN FALSE
end function

public function integer uf_extract_dvou ();///////////////////////////////////////////////////////////////////////////////
//	u_report_list.uf_decoding_dvou()
///////////////////////////////////////////////////////////////////////////////
//	SYBASE-10809 $$HEX35$$21043e043a0440043004490435043d043d0430044f04200040043004410448043804440440043e0432043a0430042000140412041e0423042000320420001004180421040900$$ENDHEX$$
//	30-05-2023 Gurin
///////////////////////////////////////////////////////////////////////////////
LONG				ll_row,					&
					ll_rows,					&
					ll_row_details,		&
					ll_dvou,					&
					ll_record_number,		&
					ll_dvou_row,			&
					ll_line_report,		&
					ll_cnt
DEC				ldc_com_sum,			&
					ldc_rep_id,				&
					ldc_paym_sum, &
					ldc_pp_sum_rur,&
					ldc_com_percent
STRING			ls_ag_info,				&
					ls_num_agreement,		&
					ls_insurant,			&
					ls_rep_number,			&
					ls_insure_kind,&
					ls_option,&
					ls_date_sale
DATASTORE		lds_report,				&
					lds_report_details

		
SetPointer(HourGlass!)

ll_row = dw_list.GetSelectedRow(0)

IF ll_row <= 0 THEN 
	MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX34$$1d043504200032044b043104400430043d044b042000370430043f0438044104380420003204200041043f04380441043a04350420003e0442044704510442043e043204$$ENDHEX$$.") 
	RETURN 0 
END IF

DO WHILE (ll_row > 0)
	ll_cnt 		= 0
	ls_ag_info 	= Trim(dw_list.GetItemString(ll_row, 'ag_info'))
	ll_dvou		= dw_list.GetItemNumber(ll_row, 'dvou_type')		//1 - DVOU, 2 - DVOU + OSAGO, 0 - not DVOU
	
//	$$HEX43$$22043e043b044c043a043e04200034043b044f04200014043e0433043e0432043e0440043e04320420003e043a043004370430043d0438044f04200038043d0444043e0440043c043004460438043e043d043d043e04$$ENDHEX$$-$$HEX27$$3a043e043d04410443043b044c0442043004460438043e043d043d044b0445042000430441043b04430433042000140412041e042304$$ENDHEX$$! $$HEX29$$180433043d043e044004380440043e043204300442044c0420004104420440043e043a0438042000410420003d0435042000140412041e042304$$ENDHEX$$
	IF ll_dvou > 0 THEN	//ls_ag_info > '' AND Pos(nvl(ls_ag_info, ''),'$$HEX30$$14043e0433043e0432043e04400420003e043a043004370430043d0438044f04200038043d0444043e0440043c043004460438043e043d043d043e04$$ENDHEX$$-$$HEX22$$3a043e043d04410443043b044c0442043004460438043e043d043d044b0445042000430441043b0443043304$$ENDHEX$$' ) > 0  THEN
		//$$HEX4$$140412041e042304$$ENDHEX$$
		ll_dvou++
	ELSE
		//$$HEX7$$1d0435042000140412041e042304$$ENDHEX$$
		ll_cnt++	
	END IF
	
	ll_row = dw_list.GetSelectedRow(ll_row)
LOOP

//luo_progr = create n_cst_progressbar
//luo_progr.of_open('$$HEX10$$1f043e04360430043b0443043904410442043004$$ENDHEX$$, $$HEX9$$3f043e0434043e0436043404380442043504$$ENDHEX$$...' , '$$HEX12$$12044b043f043e043b043d044f043504420441044f042000$$ENDHEX$$"'+ls_action+'"'  , ll_Selected, True)
//

IF ll_dvou = 0 THEN
	MessageBox('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX53$$21044004350434043804200032044b043104400430043d044b04450420003e0442044704350442043e04320420003d043504420420003d04380420003e0434043d043e0433043e0420004104200034043e0433043e0432043e0440043e043c042000140412041e042304$$ENDHEX$$')
	RETURN 0 
END IF

IF ll_cnt > 0 THEN
	MessageBox('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX53$$21044004350434043804200032044b043104400430043d044b04450420003e0442044704350442043e04320420003504410442044c04200034043e0433043e0432043e044004300420003e0442043b04380447043d044b04350420003e0442042000140412041e042304$$ENDHEX$$~r~n$$HEX29$$2d044204380420003e0442044704510442044b042000310443043404430442042000380433043d043e044004380440043e04320430043d044b04$$ENDHEX$$')
	RETURN 0 
END IF

lds_report = CREATE DATASTORE
lds_report.dataobject = 'd_dvou_details_to_excel'

lds_report_details = CREATE DATASTORE
lds_report_details.dataobject = 'd_mid_report_detail_quick'

IF lds_report_details.SetTransObject(SQLCA) <> 1 THEN
	MessageBox('$$HEX3$$100418042104$$ENDHEX$$', '$$HEX32$$1e044804380431043a04300420003f043e0434043a043b044e04470435043d0438044f0420003a04200031043004370435042000340430043d043d044b044504$$ENDHEX$$~r~n' + String(SQLCA.SqlCode) + '~r~n' + SQLCA.SqlErrText)
	RETURN -1
END IF	

ll_row = dw_list.GetSelectedRow(0)

DO WHILE (ll_row > 0)
	ls_ag_info 	= Trim(dw_list.GetItemString(ll_row, 'ag_info'))
	ll_dvou		= dw_list.GetItemNumber(ll_row, 'dvou_type')
	
//	$$HEX43$$22043e043b044c043a043e04200034043b044f04200014043e0433043e0432043e0440043e04320420003e043a043004370430043d0438044f04200038043d0444043e0440043c043004460438043e043d043d043e04$$ENDHEX$$-$$HEX27$$3a043e043d04410443043b044c0442043004460438043e043d043d044b0445042000430441043b04430433042000140412041e042304$$ENDHEX$$! $$HEX29$$180433043d043e044004380440043e043204300442044c0420004104420440043e043a0438042000410420003d0435042000140412041e042304$$ENDHEX$$
	IF ll_dvou > 0 THEN	//AND Pos(nvl(ls_ag_info, ''),'$$HEX30$$14043e0433043e0432043e04400420003e043a043004370430043d0438044f04200038043d0444043e0440043c043004460438043e043d043d043e04$$ENDHEX$$-$$HEX22$$3a043e043d04410443043b044c0442043004460438043e043d043d044b0445042000430441043b0443043304$$ENDHEX$$' ) > 0  THEN

		ls_rep_number 	= Trim(dw_list.GetItemString(ll_row,  'rep_number'))
		ldc_rep_id 		= dw_list.GetItemdecimal(ll_row, 'rep_id')
		
		ll_rows = lds_report_details.Retrieve(ldc_rep_id)
		
		lds_report.Reset()
		
// new report_id		
		FOR ll_row_details = 1 TO ll_rows
			ls_insure_kind 	= lds_report_details.GetItemString(ll_row_details,  'insure_kind')
			ls_num_agreement 	= lds_report_details.GetItemString(ll_row_details,  'num_agreement')
			ls_date_sale 	= lds_report_details.GetItemString(ll_row_details,  'date_sale')
			
//			IF ll_row_details = 1 THEN
//				ll_line_report = 0
//				ll_dvou_row = lds_report.InsertRow(0) // $$HEX31$$1f0443044104420430044f0420004104420440043e043a043004200034043b044f04200038043c0435043d0438042000400435043f043e04400442043004$$ENDHEX$$
//				
//				lds_report.SetItem(ll_dvou_row,  'insurant', '$$HEX6$$1e0442044704350442042000$$ENDHEX$$' + ls_rep_number)
//			END IF

			IF ls_insure_kind = '$$HEX5$$1e042104100413041e04$$ENDHEX$$' THEN
				ls_num_agreement = Right(ls_num_agreement, Len(ls_num_agreement) - 3)
			END IF
			
			ls_insurant	 = lds_report_details.GetItemString(ll_row_details,  'insurant')
			ldc_com_sum	 = lds_report_details.GetItemDecimal(ll_row_details, 'com_sum')
			ldc_paym_sum = lds_report_details.GetItemDecimal(ll_row_details, 'paym_sum')
			ldc_pp_sum_rur = lds_report_details.GetItemDecimal(ll_row_details, 'pp_sum_rur')
			ldc_com_percent = lds_report_details.GetItemDecimal(ll_row_details, 'com_percent')
			
			if ldc_com_percent > 0 then
				ls_option = String(ldc_com_percent * 0.1, '#.0')
				ls_option = Replace(ls_option, Pos(ls_option, ','), 1, '/')
			else
				ls_option = '0'
			end if
			
			IF ls_num_agreement > '' AND ls_insurant > '' THEN
				//$$HEX2$$12042000$$ENDHEX$$d_mid_report_detail_quick $$HEX63$$3f043e0441043b04350434043d044f044f0420004104420440043e043a043004200041042000410443043c04300440043d044b043c043804200037043d043004470435043d0438044f043c0438042000380420003504350420003d04350420003d04430436043d043e04200034043e043104300432043b044f0442044c04$$ENDHEX$$
				ll_dvou_row 	= lds_report.InsertRow(0)
				ll_line_report = ll_line_report + 1
				
				//lds_report.SetItem(ll_dvou_row, 'record_number',	ll_line_report)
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
				ll_dvou_row = lds_report.InsertRow(0)
			END IF
		NEXT
	END IF

	uf_save_as_excel(lds_report, ls_rep_number)

	ll_row = dw_list.GetSelectedRow(ll_row)
LOOP	

IF is_group_path > '' THEN
	MessageBox('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!', '$$HEX32$$140430043d043d044b04350420003e0442044704510442043e043204200041043e044504400430043d0435043d044b042000320420003f0430043f043a043504$$ENDHEX$$:' + is_group_path)
END IF
is_group_path 	= '' //$$HEX33$$12044104350420004404300439043b044b04200041043e044504400430043d0435043d044b042000320420003e0434043d043e04460420003f0430043f043a043504$$ENDHEX$$
is_extention	= '' 

//uf_save_as_excel(lds_report, ls_rep_number)

RETURN 0
end function

public subroutine uf_save_as_excel (datastore ads, string as_rep_number);///////////////////////////////////////////////////////////////////////////////
//	u_report_list.uf_save_as_excel()
// SYBASE-23 $$HEX11$$13043e043b043e043204300447043504320430042000$$ENDHEX$$19.04.2011 
// SYBASE-1019 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 02.05.2012 
///////////////////////////////////////////////////////////////////////////////
//	SYBASE-10809 $$HEX35$$21043e043a0440043004490435043d043d0430044f04200040043004410448043804440440043e0432043a0430042000140412041e0423042000320420001004180421040900$$ENDHEX$$
//	30-05-2023 Gurin
///////////////////////////////////////////////////////////////////////////////
int 						li_rc,li_ret
boolean 					lb_exist,						&
							lb_first_save
STRING					ls_rep_number_original,		&
							ls_path,							&
							ls_file,							&
							ls_dop,							&
							ls_name
LONG						ll_limit,						&
							ll_rows,							&
							ll_row,							&
							ll_start,						&
							ll_finish
n_dwr_service_parm 	lnvo_parm
n_dwr_service_excel 	lnvo_excel
DATASTORE				lds


SetPointer(HourGlass!)

ll_rows = ads.RowCount()

IF ll_rows = 0 THEN RETURN

lds = CREATE DATASTORE
lds.dataobject = ads.dataobject

ls_rep_number_original = as_rep_number

///\=:;?*%.,$$HEX1$$1621$$ENDHEX$$@()
as_rep_number = f_global_replace(as_rep_number, '@', '_')
as_rep_number = f_global_replace(as_rep_number, '=', '_')
as_rep_number = f_global_replace(as_rep_number, ';', '_')
as_rep_number = f_global_replace(as_rep_number, '?', '_')
as_rep_number = f_global_replace(as_rep_number, '(', '_')
as_rep_number = f_global_replace(as_rep_number, ')', '_')
as_rep_number = f_global_replace(as_rep_number, ':', '_')
as_rep_number = f_global_replace(as_rep_number, '*', '_')
as_rep_number = f_global_replace(as_rep_number, '\', '_')
as_rep_number = f_global_replace(as_rep_number, '/', '_')
as_rep_number = f_global_replace(as_rep_number, '$$HEX1$$1621$$ENDHEX$$', ' ')

ls_file = '$$HEX2$$20042000$$ENDHEX$$' + as_rep_number
ls_path = 'c:\'

IF NVL(is_group_path, '') = '' THEN
	lb_first_save = TRUE

	ls_path += ls_file 
	li_rc 	= GetFileSaveName ("$$HEX22$$12044b0431043e04400420004404300439043b043004200034043b044f042000370430043f04380441043804$$ENDHEX$$", ls_path, ls_file, "", "$$HEX6$$2404300439043b044b042000$$ENDHEX$$Excel 2007-2010 (*.xlsx),*.xlsx,$$HEX6$$2404300439043b044b042000$$ENDHEX$$Excel 97-2003 (*.xls),*.xls" , ls_path,  32770)
	
	//$$HEX33$$210420004e04340430042000370430043f043804480435043c04200032044104350420004404300439043b044b0420003804370420003304400443043f043f044b04$$ENDHEX$$
	IF Right(lower(ls_file),3)='xls' THEN
		is_extention = '.xls'
	ELSE
		is_extention = '.xlsx'
	END IF
	
	is_group_path = Left(ls_path, Pos(ls_path, ls_file) - 1)

ELSE
	ls_path = is_group_path + ls_file + is_extention
	ls_file = ls_file + is_extention
END IF

IF FileExists(ls_path) THEN 
	FileDelete(ls_path) 
	// $$HEX13$$2304340430043b044f0435043c0420003c043e043b0447043004$$ENDHEX$$, $$HEX30$$470442043e0431044b0420003d043504200041043f0440043004480438043204300442044c0420003a043004360434044b0439042000400430043704$$ENDHEX$$
// li_ret = MessageBox("$$HEX12$$170430043f04380441044c0420004404300439043b043004$$ENDHEX$$", "$$HEX19$$2404300439043b04200043043604350420004104430449043504410442043204430435044204$$ENDHEX$$: " + ls_path+"~n$$HEX12$$1f04350440043504370430043f0438044104300442044c04$$ENDHEX$$?", Question!, YesNo!)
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

	if ll_rows > ll_limit then
		MessageBox('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$','$$HEX28$$1e0431044a0435043c0420004104420440043e043a0420003f044004350432044b04480430043504420420003b0438043c04380442042000$$ENDHEX$$'+string(ll_limit)+' $$HEX5$$4104420440043e043a04$$ENDHEX$$~n$$HEX45$$12044b0433044004430437043a04300420003104430434043504420420003f0440043e043804370432043504340435043d0430042000320420003d04350441043a043e043b044c043a043e0420004404300439043b043e043204$$ENDHEX$$')
	end if	

	if ll_rows <= ll_limit then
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
//	MessageBox('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!', '$$HEX14$$140430043d043d044b04350420003e04420447045104420430042000$$ENDHEX$$"' + ls_rep_number_original + '"~r~n$$HEX17$$41043e044504400430043d0435043d044b042000320420004404300439043b043504$$ENDHEX$$:~r~n"' + ls_file + '"')
//	MessageBox('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!', '$$HEX16$$140430043d043d044b043504200041043e044504400430043d0435043d044b04$$ENDHEX$$!')
	
//END IF
end subroutine

public function integer uf_send_email (string as_message, string as_tema, string as_frommail, string as_tomail[], string as_filename[], ref string as_err);// SYBASE-14808 $$HEX60$$1e0442043f044004300432043a04300420003804200041043e044504400430043d0435043d04380435042000320420003f0430043f043a04430420003e0442044704350442043e04320420003f043e04200048044204300442043d044b043c0420003f0440043e04340430043204460430043c0420002000$$ENDHEX$$ABogachenkov 13.11.2024
// $$HEX7$$3a043e043f0438044f0420004404$$ENDHEX$$-$$HEX4$$4604380438042000$$ENDHEX$$uf_mail_attachment $$HEX8$$3804370420003e043a043d0430042000$$ENDHEX$$w_report_reestr

int li_ret
	
//$$HEX13$$140430043b043504350420003a043e0434042000380437042000$$ENDHEX$$gf_sendmailattachment( as_message, as_tema,  as_frommail, ls_tomail, ls_attach, lds_arr, ls_err)
int 		li_bound, i
uo_class	lu_class

lu_class = create uo_class

li_ret = 0 ;  as_err=''
//$$HEX45$$220438043f04300420003f0440043e043204350440043a043004200030043404400435044104300420003e0442043f044004300432043804420435043b044f0420003d04300420003d0435043f044304410442043e0442044304$$ENDHEX$$?
if IsNull (as_frommail) or as_frommail = "" Then
	as_err = "$$HEX10$$1d043504200043043a043004370430043d042000$$ENDHEX$$email $$HEX11$$3e0442043f044004300432043804420435043b044f04$$ENDHEX$$."
	li_ret = -1
	goto EXIT_MAIL	//$$HEX11$$1e044804380431043a04300420003504410442044c04$$ENDHEX$$, $$HEX14$$3f043e0448043b04380420003d043004200032044b0445043e043404$$ENDHEX$$.
end if	

//$$HEX46$$220438043f04300420003f0440043e043204350440043a0430042000300434044004350441043e04320420003f043e043b04430447043004420435043b043504390420003d04300420003d0435043f044304410442043e0442044304$$ENDHEX$$? $$HEX40$$25043e0442044f0420004d0442043e042000340435043b0430043504420441044f04200034043e04200032044b0437043e043204300420004d0442043e0439042000440443043d043a04460438043804$$ENDHEX$$
li_bound = upperbound (as_tomail[])
if li_bound = 0 then
	as_err = "$$HEX10$$1d043504200043043a043004370430043d042000$$ENDHEX$$email $$HEX10$$3f043e043b04430447043004420435043b044f04$$ENDHEX$$"
	li_ret = -1
	goto EXIT_MAIL	//$$HEX11$$1e044804380431043a04300420003504410442044c04$$ENDHEX$$, $$HEX14$$3f043e0448043b04380420003d043004200032044b0445043e043404$$ENDHEX$$.
end if

if li_bound > 0 Then
	for i = 1 to li_bound
		//$$HEX44$$240443043d043a04460438044f04200034043e043104300432043b044f043504420420003004340440043504410420003f043e043b04430447043004420435043b044f042000320420003c04300441044104380432042000$$ENDHEX$$lu_classis_mails[] $$HEX32$$3804200032043e04370432044004300449043004350442042000350433043e0420003d043e043c04350440042000320420003c04300441044104380432043504$$ENDHEX$$.
		li_ret = lu_class.uf_add_mail (as_tomail[i])
		if li_ret < 0 then
			//$$HEX33$$150441043b0438042000320420003c0430044104410438043204350420003504410442044c0420003f044304410442043e0439042000300434044004350441042000$$ENDHEX$$($$HEX13$$3f0443044104420430044f0420004104420440043e043a043004$$ENDHEX$$), $$HEX19$$3204350440043d045104420441044f0420003c0438043d044304410420003e04340438043d04$$ENDHEX$$.
			//li_ret = -1
			//$$HEX33$$1d043e042000400430043d044c04480435042000460438043a043b0420003f0440043e0434043e043b04360430043b0441044f042000340430043b044c0448043504$$ENDHEX$$, $$HEX12$$300420003c044b04200032044b0445043e04340438043c04$$ENDHEX$$, $$HEX36$$3d04300434043e0420003f0440043004320438043b044c043d043e042000370430043f043e043b043d044f0442044c04200041043f044004300432043e0447043d0438043a043804$$ENDHEX$$!.
			as_err = "$$HEX10$$1d043504200043043a043004370430043d042000$$ENDHEX$$email $$HEX17$$3f043e043b04430447043004420435043b044f0420003d043e043c04350440042000$$ENDHEX$$" + string (i) + "."
			goto EXIT_MAIL	//$$HEX11$$1e044804380431043a04300420003504410442044c04$$ENDHEX$$, $$HEX14$$3f043e0448043b04380420003d043004200032044b0445043e043404$$ENDHEX$$.
		end if
	next
	
	//$$HEX41$$14043e043104300432043b044f0435043c0420004404300439043b044b04200034043b044f0420003f04400438043a04400435043f043b0435043d0438044f0420003a0420003f04380441044c043c044304$$ENDHEX$$
	for i = 1 to UpperBound (as_filename)
		//$$HEX48$$240443043d043a04460438044f04200034043e043104300432043b044f0435044204200038043c044f04200032043b043e04360435043d043d043e0433043e0420004404300439043b0430042000320420003c04300441044104380432042000$$ENDHEX$$lu_class.is_attachments[] $$HEX32$$3804200032043e04370432044004300449043004350442042000350433043e0420003d043e043c04350440042000320420003c04300441044104380432043504$$ENDHEX$$.
		li_ret = lu_class.uf_add_attachment (as_filename[i])
		if li_ret < 0 then
			//$$HEX42$$230420003d0430044104200042044304420420004404300439043b0420003f043e043a043004200034043e043b04360435043d04200031044b0442044c04200032044104350433043e0420003e04340438043d04$$ENDHEX$$, $$HEX15$$3d043e042000340430042000310443043404350442042000420430043a04$$ENDHEX$$.
			//$$HEX37$$150441043b0438042000320420003c0430044104410438043204350420003504410442044c0420003f044304410442043e043504200038043c044f0420004404300439043b0430042000$$ENDHEX$$($$HEX13$$3f0443044104420430044f0420004104420440043e043a043004$$ENDHEX$$), $$HEX19$$3204350440043d045104420441044f0420003c0438043d044304410420003e04340438043d04$$ENDHEX$$.
			as_err = "$$HEX40$$1d043504200043043a043004370430043d043e04200038043c044f0420004404300439043b043004200034043b044f04200032043b043e04360435043d0438044f0420003d043e043c04350440042000$$ENDHEX$$" + string (i) + "."
			goto EXIT_MAIL	//$$HEX11$$1e044804380431043a04300420003504410442044c04$$ENDHEX$$, $$HEX14$$3f043e0448043b04380420003d043004200032044b0445043e043404$$ENDHEX$$.
		end if
	next
	
	//$$HEX25$$14043e043104300432043b044f0435043c0420003704300433044004430437043a0438042000340430043d043d044b044504$$ENDHEX$$, $$HEX42$$3a043e0442043e0440044b04350420003104430434044304420420003f04400438043a04400435043f043b0435043d044b0420003a0420003f04380441044c043c04430420003204200032043804340435042000$$ENDHEX$$csv $$HEX6$$4404300439043b043e043204$$ENDHEX$$
	//$$HEX26$$17043404350441044c0420003c044b0420004d0442043e0420003d0435042000380441043f043e043b044c043704430435043c04$$ENDHEX$$.
	//for i = 1 to UpperBound(ads_attach)
	//	lu_class.uf_add_load( ads_attach[i] )
	//next
	
	li_ret = lu_class.uf_init ()
	If li_ret >= 0 Then
		li_ret = lu_class.uf_sendmailattachmentone (as_message, as_tema, as_frommail, ref as_err)
		lu_class.uf_destroy ()
	else 
		as_err = "$$HEX26$$1e044804380431043a043004200038043d0438044604380430043b0438043704300446043804380420003f043e04470442044b04$$ENDHEX$$."
	end if	
end if	

EXIT_MAIL:
destroy lu_class
return li_ret

end function

public function integer uf_copy_files (string src_files[], string dst_paths[], ref string file_names[], long al_mailtype, ref string as_error);// SYBASE-15840 $$HEX61$$1e0442043f044004300432043a04300420003e0434043d043e0433043e0420003f04380441044c043c0430042000410420003d04350441043a043e043b044c043a0438043c04380420003e04420447043504420430043c04380420003f043e0420003f0440043e04340430043204460430043c04200020002000$$ENDHEX$$ABogachenkov 27.12.2024
// $$HEX26$$3a043e043f043804400443043504420420003e0442044704350442044b042000320420003a043004420430043b043e0433043804$$ENDHEX$$, $$HEX23$$43043a043004370430043d043d044b04350420003204200041043f044004300432043e0447043d0438043a043504$$ENDHEX$$
string ls_dst_path, ls_src, ls_file_name, ls_err=''
long   ll_rc=0, i, ll_lpos
		
for i=1 to upperBound (file_names)
	ls_dst_path = dst_paths[i]
	if right (ls_dst_path, 1) <> '\' then ls_dst_path += '\'
	
	ls_file_name = file_names[i]
	if al_mailtype = 0 then
		// $$HEX50$$34043b044f0420003f044004350434043204300440043804420435043b044c043d043e0433043e0420003e0442044704350442043004200034043e0431043004320438043c0420003a04200038043c0435043d04380420004404300439043b0430042000$$ENDHEX$$"$$HEX15$$3f044004350434043204300440043804420435043b044c043d044b043904$$ENDHEX$$"
		ll_lpos = lastpos (ls_file_name, '.')
		ls_file_name = left (ls_file_name, ll_lpos - 1) + '_$$HEX15$$3f044004350434043204300440043804420435043b044c043d044b043904$$ENDHEX$$' + mid (ls_file_name, ll_lpos)
		file_names[i] = ls_file_name
	end if
	
	ll_rc = FileCopy (src_files[i], ls_dst_path + ls_file_name, true)
	
	choose case ll_rc
		case -1
			ls_err += "~r~n$$HEX19$$1e044804380431043a04300420004704420435043d0438044f0420004404300439043b043004$$ENDHEX$$: " + src_files[i]
			ll_rc = -1
			
		case -2
			ls_err += "~r~n$$HEX19$$1e044804380431043a0430042000370430043f0438044104380420004404300439043b043004$$ENDHEX$$: " + ls_dst_path + ls_file_name
			ll_rc = -1
			
		case 1
			//$$HEX42$$1f0440043e043204350440044f0435043c0420003d0430043b04380447043804350420004404300439043b0430042000320420003f0430043f043a04350420003d04300437043d043004470435043d0438044f04$$ENDHEX$$
			if FileExists (ls_dst_path + ls_file_name) then	
				//$$HEX40$$2304340430043b044f0435043c0420003804410445043e0434043d044b04390420004404300439043b0420003f043e0441043b04350420003a043e043f04380440043e04320430043d0438044f042000$$ENDHEX$$
				FileDelete (src_files[i])
			else
				ls_err += "~r~n$$HEX6$$1e044804380431043a043004$$ENDHEX$$!: $$HEX6$$4404300439043b0430042000$$ENDHEX$$'" + ls_file_name + "' $$HEX25$$3d04350442042000320420003a043004420430043b043e043304350420003d04300437043d043004470435043d0438044f04$$ENDHEX$$: " + ls_dst_path
				ll_rc = -1
			end if
	end choose
next

return ll_rc

end function

public subroutine usp_dover_update (long al_rep_id);/************************************************************************\
*   $$HEX8$$1d0430043704320430043d0438043504$$ENDHEX$$:     usp_dover_update
*
*   $$HEX8$$1e043f043804410430043d0438043504$$ENDHEX$$:   $$HEX16$$12044b0437043e04320420003f0440043e04460435043404430440044b042000$$ENDHEX$$usp_dover_update
*
*   $$HEX7$$1804410442043e04400438044f04$$ENDHEX$$:     15.09.2025    - $$HEX8$$1a043e043b043e043c04380435044604$$ENDHEX$$, $$HEX7$$41043e043704340430043b042000$$ENDHEX$$(SYBASE-17226)
*               
*   $$HEX9$$10044004330443043c0435043d0442044b04$$ENDHEX$$:  
*                            
*   $$HEX10$$12043e0437043204400430044904300435044204$$ENDHEX$$: 
*
\************************************************************************/

boolean lb_autocommit

DECLARE usp_dover_update PROCEDURE FOR dbo.usp_dover_update
        @rep_id        = :al_rep_id;

lb_autocommit = sqlca.AutoCommit
sqlca.AutoCommit = TRUE
EXECUTE usp_dover_update;
sqlca.AutoCommit = lb_autocommit
end subroutine

public subroutine uf_search_by_repid_list ();// SYBASE-17872 $$HEX47$$1f0440043e043204350440043a04300420003f0440043804200044043e0440043c04380440043e04320430043d043804380420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e04320420002000$$ENDHEX$$ABogachenkov 23.10.2025
// $$HEX29$$1d0430043904340435043c042000410444043e0440043c04380440043e04320430043d043d044b0435042000320420003e043a043d0435042000$$ENDHEX$$w_report_load $$HEX4$$30043a0442044b04$$ENDHEX$$, $$HEX3$$380445042000$$ENDHEX$$rep_id $$HEX16$$37043004330440044304360435043d044b042000320420004204300431043b04$$ENDHEX$$. ais_report_id_list   

// $$HEX39$$43044104420430043d04300432043b0438043204300435043c0420003f044004380437043d0430043a0420003f043e04380441043a04300420003f043e04200041043f04380441043a0443042000$$ENDHEX$$id 
dw_filter.object.rep_id_yes[1] = -99	

cb_filter.post event clicked ()

end subroutine

public function boolean check_req (long al_rep);long ll_reg
select count(*) into :ll_reg from ais_report 
where ais_report.rep_id = :al_rep
and ais_report.req_id  is not  null;
if ll_reg = 0 then
	return false
else 
	return true
end if
end function

public function integer check_ar ();long ll_row,ll_fo,ll_sign_elec
string ls_rep_com_type,ls_rep_type,ls_rep_state
decimal ll_rep_pr

ll_row = dw_list.GetSelectedRow(0)
if ll_row <= 0 then ll_row = dw_list.GetRow()
if ll_row <= 0 then return 0

ls_rep_com_type = dw_list.GEtItemString(ll_row, "rep_com_type") 	//
ll_rep_pr = nvl(dw_list.GetItemDecimal(ll_row, "prior_rep_id"), 0)
ll_fo = nvl(dw_list.GetItemDecimal(ll_row, "flag_official"), 0)
ls_rep_type = NVL(dw_list.GEtItemString(ll_row, "rep_type"), "")
ls_rep_state = NVL(dw_list.GEtItemString(ll_row, "rep_state"), "N")
//ll_sign_elec = Nvl(dw_list.GetItemNumber(ll_row, "sign_elec"), 0)		


//if ll_rep_pr = 0 then return 0
if ls_rep_type <> 'B' or ll_fo <> 0 then 
	messagebox('','$$HEX47$$1c043e0436043d043e042000340435043b04300442044c04200010042004200042043e043b044c043a043e04200034043b044f042000310440043e043a04350440043e04320420003e04440438044604380430043b044c043d044b044504$$ENDHEX$$!')
	return 0
end if
if ls_rep_com_type = 'R' and  ls_rep_state <> 'N' then 
	messagebox('','$$HEX36$$2d0442043e0420001004200420003204200041043e04410442043e044f043d043804380420003e0442043b04380447043d043e043c0420003e04420420001d043e0432044b043904$$ENDHEX$$. $$HEX16$$14043e043104300432043b044f0442044c0420003d0435043b044c0437044f04$$ENDHEX$$!')
	return 0
end if
if ls_rep_com_type = 'R' then return 2

return 1


end function

public function integer uf_diadoc_cancellation ();// SYBASE-19976  15.09.2026  ABogachenkov  $$HEX39$$10043d043d0443043b04380440043e04320430043d0438043504200030043a044204300420004004300437043d043e0433043b04300441043804390420003204200014043804300434043e043a04$$ENDHEX$$
// SYBASE-18977  $$HEX32$$10043d043d0443043b04380440043e04320430043d043804350420003e0442044704350442043e04320420003204200014043804300434043e043a0420002000$$ENDHEX$$ABogachenkov 15.04.2026
// $$HEX9$$340435043904410442043204380435042000$$ENDHEX$$"$$HEX27$$10043d043d0443043b04380440043e043204300442044c0420003e04420447043504420420003204200014043804300434043e043a04$$ENDHEX$$"
// $$HEX47$$34043504390441044204320438043504200034043e044104420443043f043d043e04200042043e043b044c043a043e04200034043b044f0420003e0442044704350442043e04320420003204200041044204300442044304410435042000$$ENDHEX$$"$$HEX16$$1e0442043f044004300432043b0435043d0420003d04300420002d0426041f04$$ENDHEX$$" rep_state='S' $$HEX2$$38042000$$ENDHEX$$send_state <> 'C' "$$HEX16$$1d043004200030043d043d0443043b04380440043e04320430043d0438043504$$ENDHEX$$"
// $$HEX6$$3804200034043b044f042000$$ENDHEX$$doc_issue_place = '$$HEX6$$14043804300434043e043a04$$ENDHEX$$'

long   ll_row, ll_cnt=0, ll_cnt_err=0
string ls_rep_state, ls_send_state, ls_errmes='', ls_log=''
long   ll_rc, ll_doctype_id
dec{0} ld_rep_id
str_array_str  lsts_info

SetPointer(HourGlass!)

ll_row = dw_list.GetSelectedRow (0)

if ll_row <= 0 THEN 
	MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX34$$1d043504200032044b043104400430043d044b042000370430043f0438044104380420003204200041043f04380441043a04350420003e0442044704510442043e043204$$ENDHEX$$.", StopSign!) 
	return 0 
end if

do while ll_row > 0
	if nvl (dw_list.object.rep_state[ll_row], '') = 'S' and nvl (dw_list.object.send_state[ll_row], '') <> 'C' &
	  and trim (nvl (dw_list.object.doc_issue_place[ll_row], '')) = '$$HEX6$$14043804300434043e043a04$$ENDHEX$$' then
		ll_cnt ++
	else
		ll_cnt_err ++
	end if 
	
	ll_row = dw_list.GetSelectedRow (ll_row)
loop

if ll_cnt = 0 then
	MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX75$$21044004350434043804200032044b043104400430043d044b04450420003e0442044704350442043e04320420003d043504420420003d04380420003e0434043d043e0433043e0420003f043e04340445043e0434044f044904350433043e04200034043b044f04200030043d043d0443043b04380440043e04320430043d0438044f0420003204200014043804300434043e043a04$$ENDHEX$$.", StopSign!)
	return 0 
end if
if ll_cnt_err = 0 then
	if MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", '$$HEX62$$12044b0420003404350439044104420432043804420435043b044c043d043e04200045043e044204380442043504200030043d043d0443043b04380440043e043204300442044c04200032044b043104400430043d043d044b04350420003e0442044704350442044b0420003204200014043804300434043e043a04$$ENDHEX$$?', Question!, YesNo!, 2) <> 1 then return 0
else
	if MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", '$$HEX35$$21044004350434043804200032044b043104400430043d043d044b04450420003e0442044704350442043e04320420003504410442044c0420003e0442044704350442044b04$$ENDHEX$$, $$HEX45$$3a043e0442043e0440044b04350420003d04350420003c043e04330443044204200031044b04380442044c04200030043d043d0443043b04380440043e04320430043d044b0420003204200014043804300434043e043a042000$$ENDHEX$$('+ string (ll_cnt_err) + &
	   ' $$HEX2$$48044204$$ENDHEX$$.). $$HEX32$$2d044204380420003e0442044704510442044b0420003d043504200031044304340443044204200030043d043d0443043b04380440043e04320430043d044b04$$ENDHEX$$. $$HEX48$$10043d043d0443043b04380440043e043204300442044c0420003e044104420430043b044c043d044b043504200032044b043104400430043d043d044b04350420003e0442044704350442044b0420003204200014043804300434043e043a04$$ENDHEX$$?', Question!, YesNo!, 2) <> 1 then return 0
end if

w_frame_ag.SetMicroHelp ("$$HEX42$$12044b043f043e043b043d044f043504420441044f04200030043d043d0443043b04380440043e04320430043d043804350420003e0442044704350442043e04320420003204200014043804300434043e043a04$$ENDHEX$$...")

ls_log = '';   ll_cnt_err = 0;  ll_rc = 0
sqlca.of_setAutocommit ()

ll_row = dw_list.GetSelectedRow (0)

do while ll_row > 0
	if nvl (dw_list.object.rep_state[ll_row], '') = 'S' and nvl (dw_list.object.send_state[ll_row], '') <> 'C' &
	  and trim (nvl (dw_list.object.doc_issue_place[ll_row], '')) = '$$HEX6$$14043804300434043e043a04$$ENDHEX$$' then
	  
		ld_rep_id = dw_list.object.rep_id[ll_row]
		ls_errmes = space (256)
		
		// SYBASE-19976 $$HEX39$$10043d043d0443043b04380440043e04320430043d0438043504200030043a044204300420004004300437043d043e0433043b04300441043804390420003204200014043804300434043e043a04$$ENDHEX$$
		if nvl (dw_list.object.rep_com_type[ll_row], '') = 'R' then
			ll_doctype_id = 5
		else
			ll_doctype_id = 3
		end if
		
		ll_rc = sqlca.usp_diadocpackage_cancellation (ld_rep_id, ll_doctype_id, ls_errmes)
		//  $$HEX10$$12043e0437043204400430044904300435044204$$ENDHEX$$:
		//  0 - $$HEX3$$1e043a042000$$ENDHEX$$
		// -2 - $$HEX106$$230420003f043e043b044c0437043e0432043004420435043b044f0420003d043504420420003f0440043004320420003d043004200032044b043f043e043b043d0435043d04380435042000370430043f0440043e044104300420003204200014043804300434043e043a0420003d043004200030043d043d0443043b04380440043e04320430043d043804350420003e0442043f044004300432043b0435043d043d043e0433043e0420003d04300420003f043e0434043f043804410430043d043804350420003f0430043a04350442043004$$ENDHEX$$
		// -1 - $$HEX16$$3204200041043b04430447043004350420003e044804380431043a0438042000$$ENDHEX$$
		//  ls_errmes - $$HEX19$$41043e043e043104490435043d043804350420003e04310420003e044804380431043a043504$$ENDHEX$$, 
		//              $$HEX20$$350441043b04380420003d043504200031044b043b043e0420003e044804380431043e043a042000$$ENDHEX$$- package_id
		
		if SQLCA.sqlcode = 0 then
			choose case ll_rc
				case -2
					// $$HEX53$$230420003f043e043b044c0437043e0432043004420435043b044f0420003d043504420420003f0440043004320420003d043004200032044b043f043e043b043d0435043d04380435042000340430043d043d043e04390420003e043f04350440043004460438043804$$ENDHEX$$
					MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX49$$2304200012043004410420003d043504420420003f0440043004320420003d04300420003e043f04350440043004460438044e04200030043d043d0443043b04380440043e04320430043d0438044f0420003204200014043804300434043e043a04$$ENDHEX$$.", StopSign!)
					exit
					
				case IS >= 0
					// $$HEX53$$3e0442043f044004300432043b0435043d043e04200041043e043e043104490435043d043804350420003d043004200030043d043d0443043b04380440043e04320430043d043804350420003e044204470435044204300420003204200014043804300434043e043a04$$ENDHEX$$
					ls_log += string (ld_rep_id) + char(9) + trim (ls_errmes) + char(13) + char(10)
					dw_list.object.send_state[ll_row] = 'C'											// $$HEX15$$41044204300442044304410420003e0442043f044004300432043a043804$$ENDHEX$$: "$$HEX16$$1d043004200030043d043d0443043b04380440043e04320430043d0438043504$$ENDHEX$$"
					dw_list.SetItemStatus (ll_row, "send_state", Primary!, NotModified!)		// $$HEX24$$410442043004420443044104200043043604350420003f043e043c0435043d044f043b04380420003204200025041f04$$ENDHEX$$
					
				case else
					// $$HEX19$$3e044804380431043a04300420003f044004380420003e0442043f044004300432043a043504$$ENDHEX$$
					ls_log += string (ld_rep_id) + char(9) + '$$HEX6$$1e044804380431043a043004$$ENDHEX$$: '+ trim (ls_errmes) + char(13) + char(10)
					ll_cnt_err ++
			end choose

		else
			MessageBox ("$$HEX9$$1e044804380431043a043004200011041404$$ENDHEX$$", "$$HEX21$$1e044804380431043a04300420003f0440043804200032044b0437043e0432043504200025041f042000$$ENDHEX$$usp_diadocpackage_cancellation: ~n"+ sqlca.sqlerrtext, StopSign!) 
			exit
		end if
	end if 
	
	ll_row = dw_list.GetSelectedRow (ll_row)
loop
sqlca.of_restoreAutocommit ()

if ll_rc = -2 then return -2

/* $$HEX6$$1f043e0445043e0436043504$$ENDHEX$$, $$HEX2$$41042000$$ENDHEX$$Sybase ASE $$HEX40$$3c043e0436043d043e042000380441043f043e043b044c0437043e043204300442044c04200042043e043b044c043a043e0420003104300437043e0432044b04350420004104420438043b0438042000$$ENDHEX$$"style(type=grid)", "style(type=tabular)"
$$HEX45$$20043004410448043804400435043d043d044b0439042000410438043d04420430043a044104380441042000380441043f043e043b044c0437043e043204300442044c0420003d04350420004304340430043b043e0441044c04$$ENDHEX$$.
$$HEX22$$20043004410448043804400435043d043d044b0439042000410438043d04420430043a044104380441042000$$ENDHEX$$presentation:
Style(Type=presentationstyle)
[Column(columnname=properties)]
[Text(textname=properties)]
[Header(headername=properties)]
[Summary(summaryname=properties)]
[Footer(footername=properties)]
[Detail(detailname=properties)]

ls_dwsyntax = sqlca.SyntaxFromSQL( &
   "SELECT customer_id, company_name FROM customer", &
   "Style(Type=Form) " + &
   "Column(customer_id=width(100) heading('ID')) " + &
   "Column(company_name=width(300) heading('$$HEX8$$1a043e043c043f0430043d0438044f04$$ENDHEX$$'))", &
   ls_errors )
	
ls_dwsyntax = sqlca.SyntaxFromSQL( &
   "SELECT order_id, order_date, total FROM orders", &
   "Style(Type=Grid) " + &
	"column(order_id=heading('ID')) " + &
   "Text(t_title=font('Arial' height=20 bold=1)) " + &
   "Header(h1=background.color='lightgrey')", &
   ls_errors )
*/
lsts_info.info = 'SyntaxFromSQL'
lsts_info.arg[1] = "select rep_id = '1234567890', [PACKAGE_ID $$HEX23$$38043b043804200041043e043e043104490435043d043804350420003e04310420003e044804380431043a043504$$ENDHEX$$] = replicate (' ', 250)"
lsts_info.arg[2] = "style(type=grid) "
lsts_info.arg[3] = '$$HEX41$$20043504370443043b044c044204300442044b04200030043d043d0443043b04380440043e04320430043d0438044f0420003e0442044704350442043e04320420003204200014043804300434043e043a04$$ENDHEX$$'+ '#w3500#h1528' // $$HEX24$$3704300433043e043b043e0432043e043a042000380420004004300437043c04350440044b0420003e043a043d043004$$ENDHEX$$
lsts_info.arg[4] = ls_log
lsts_info.arg[5] = 'header0'   // $$HEX31$$32044b044004300432043d043804320430043d043804350420003704300433043e043b043e0432043a043e04320420003a043e043b043e043d043e043a04$$ENDHEX$$: 0 $$HEX2$$13202000$$ENDHEX$$Left, 1 $$HEX2$$13202000$$ENDHEX$$Right, 2 $$HEX2$$13202000$$ENDHEX$$Center

openWithParm (w_show_load_motivact_info, lsts_info)

return 0

end function

public function integer uf_adjust_plan_amount ();// SYBASE-19185 ABogachenkov 15.05.2026  $$HEX37$$1f043e0434043e0431044004300442044c042000410443043c043c04430420003f043b0430043d043004200034043b044f0420003c043e04420438043204200030043a0442043e043204$$ENDHEX$$
// $$HEX9$$340435043904410442043204380435042000$$ENDHEX$$"$$HEX14$$1f043e0434043e0431044004300442044c0420003f043b0430043d04$$ENDHEX$$"
// $$HEX42$$34043504390441044204320438043504200034043e044104420443043f043d043e04200042043e043b044c043a043e04200034043b044f0420001c04100420003204200041044204300442044304410435042000$$ENDHEX$$"$$HEX5$$1d043e0432044b043904$$ENDHEX$$" rep_state='N' $$HEX31$$380420003f043e043b044c0437043e0432043004420435043b04350439042000410420003f0440043004320430043c04380420003d04300420001c041004$$ENDHEX$$

long   ll_row, ll_cnt=0, ll_cnt_err=0
string ls_rep_state, ls_send_state, ls_errmes='', ls_log='', ls_null, ls_value
long   ll_rc, ll_ma
dec{0} ld_rep_id
dec    ldec_plan, ldec_premium_sum, ldec_premium_sum_min = 100000   // $$HEX59$$3c0438043d0438043c0430043b044c043d0430044f042000410443043c043c04300420003e043f043b043004470435043d043d043e04390420003f04400435043c0438043804200034043b044f0420003a043e044004400435043a044204380440043e0432043a04380420003f043b0430043d043004$$ENDHEX$$
str_array_str  lsts_info

setNull (ls_null)		// $$HEX59$$3f0440043e043204350440044f0435043c0420003f0440043004320430042000420435043a0443044904350433043e0420003f043e043b044c0437043e0432043004420435043b044f0420003d04300420003c043e044204380432043004460438043e043d043d044b043504200030043a0442044b04$$ENDHEX$$

select dbo.fn_ais_rights_by_login (:ls_null, 'motivact') into :ll_ma FROM (select 'One' as 'X') T ;
if sqlca.sqlcode < 0 then
	messageBox ('$$HEX9$$1e044804380431043a043004200011041404$$ENDHEX$$', '$$HEX47$$1e044804380431043a04300420003f044004380420003f0440043e043204350440043a04350420003f0440043004320420003d04300420003c043e044204380432043004460438043e043d043d044b043504200030043a0442044b042000$$ENDHEX$$(fn_ais_rights_by_login): ~n'+ sqlca.sqlerrtext, StopSign!)
	return -1
end if
if ll_ma <> 1 then
	MessageBox('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$','$$HEX66$$2304200012043004410420003e04420441044304420441044204320443044e04420420003f04400430043204300420003d043004200032043d043504410435043d04380435042000380437043c0435043d0435043d04380439042000320420003c043e044204380432043004460438043e043d043d044b043504200030043a0442044b04$$ENDHEX$$.', StopSign!)
	return -2
end if
select dbo.fn_ais_get_vague_parameter ('motivact_premium_sum_min') into :ls_value FROM (select 'One' as 'X') T ;
if sqlca.sqlcode < 0 then
	messageBox ('$$HEX9$$1e044804380431043a043004200011041404$$ENDHEX$$', '$$HEX81$$1e044804380431043a04300420003f044004380420003f043e043b044304470435043d043804380420003c0438043d0438043c0430043b044c043d043e0439042000410443043c043c04300420003e043f043b043004470435043d043d043e04390420003f04400435043c0438043804200034043b044f0420003a043e044004400435043a044204380440043e0432043a04380420003f043b0430043d0430042000$$ENDHEX$$(fn_ais_get_vague_parameter): ~n'+ &
			sqlca.sqlerrtext, StopSign!)
else
	ldec_plan = dec (trim (nvl (ls_value,'0')))	// $$HEX28$$42043e043b044c043a043e04200034043b044f0420003f0440043e043204350440043a043804200037043d043004470435043d0438044f04$$ENDHEX$$
	if ldec_plan > 0 then ldec_premium_sum_min = ldec_plan
end if

SetPointer(HourGlass!)

ll_row = dw_list.GetSelectedRow (0)

if ll_row <= 0 THEN 
	MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX34$$1d043504200032044b043104400430043d044b042000370430043f0438044104380420003204200041043f04380441043a04350420003e0442044704510442043e043204$$ENDHEX$$.", StopSign!) 
	return 0 
end if

do while ll_row > 0
	// $$HEX25$$150441043b043804200030043a04420420003d04350420003c043e044204380432043004460438043e043d043d044b043904$$ENDHEX$$, $$HEX15$$42043e042000410443043c043c04300420003f043b0430043d0430042000$$ENDHEX$$ma_sum_plan = -1 
	ldec_plan = dw_list.object.ma_sum_plan[ll_row]				// $$HEX4$$3f043b0430043d04$$ENDHEX$$
	ldec_premium_sum = dw_list.object.premium_sum[ll_row]		// $$HEX23$$410443043c043c04300420003e043f043b043004470435043d043d043e04390420003f04400435043c0438043804$$ENDHEX$$
	
	if nvl (dw_list.object.rep_state[ll_row], '') = 'N' and ldec_plan > 0 and ldec_premium_sum < ldec_plan &
	  and ldec_premium_sum >= ldec_premium_sum_min then
		ll_cnt ++
	else
		ll_cnt_err ++
	end if 
	
	ll_row = dw_list.GetSelectedRow (ll_row)
loop

if ll_cnt = 0 then
	MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX20$$1d043504420420003f043e04340445043e0434044f04490438044504200030043a0442043e043204$$ENDHEX$$. $$HEX68$$180437043c0435043d04380442044c042000410443043c043c04430420003f043b0430043d04300420003c043e0436043d043e04200042043e043b044c043a043e04200034043b044f0420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e04320420003204200041044204300442044304410435042000$$ENDHEX$$'$$HEX5$$1d043e0432044b043904$$ENDHEX$$', "+ &
	            "$$HEX56$$430420003a043e0442043e0440044b0445042000410443043c043c04300420003e043f043b043004470435043d043d043e04390420003f04400435043c043804380420003c0435043d044c044804350420003f043b0430043d04300420003804200031043e043b044c04480435042000$$ENDHEX$$"+ string (ldec_premium_sum_min, '#,##0.00') +' $$HEX3$$400443043104$$ENDHEX$$.', StopSign!)
	return 0 
end if
if ll_cnt_err = 0 then
	if MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", '$$HEX79$$12044b0420003404350439044104420432043804420435043b044c043d043e04200045043e04420438044204350420003f043e0434043e0431044004300442044c042000410443043c043c04430420003f043b0430043d043004200034043b044f04200032044b043104400430043d043d044b04450420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e043204$$ENDHEX$$?', Question!, YesNo!, 2) <> 1 then return 0
else
	if MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", '$$HEX45$$21044004350434043804200032044b043104400430043d043d044b04450420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e04320420003504410442044c04200030043a0442044b04$$ENDHEX$$, $$HEX47$$3d043504200041043e043e04420432043504420441044204320443044e0449043804350420003a044004380442043504400438044f043c04200034043b044f0420003f043e04340431043e044004300420003f043b0430043d0430042000$$ENDHEX$$('+ &
	   string (ll_cnt_err) +' $$HEX2$$48044204$$ENDHEX$$). $$HEX40$$14043b044f0420003d04380445042000380437043c0435043d0435043d043804350420003f043b0430043d04300420003d04350420003f04400435043404430441043c043e044204400435043d043e04$$ENDHEX$$. $$HEX35$$1f043e0434043e0431044004300442044c0420003f043b0430043d04200034043b044f0420003e04410442043004320448043804450441044f04200030043a0442043e043204$$ENDHEX$$?', Question!, YesNo!, 2) <> 1 then return 0
end if

w_frame_ag.SetMicroHelp ("$$HEX38$$12044b043f043e043b043d044f043504420441044f0420003f043e04340431043e0440042000410443043c043c044b0420003f043b0430043d043004200034043b044f0420001c0410042000$$ENDHEX$$...")

ls_log = '';   ll_cnt_err = 0;  ll_rc = 0

ll_row = dw_list.GetSelectedRow (0)

do while ll_row > 0
	ldec_plan = dw_list.object.ma_sum_plan[ll_row]				// $$HEX4$$3f043b0430043d04$$ENDHEX$$
	ldec_premium_sum = dw_list.object.premium_sum[ll_row]		// $$HEX23$$410443043c043c04300420003e043f043b043004470435043d043d043e04390420003f04400435043c0438043804$$ENDHEX$$
	ls_rep_state = nvl (dw_list.object.rep_state[ll_row], '')
	ld_rep_id = dw_list.object.rep_id[ll_row]
	
	if ls_rep_state = 'N' and ldec_plan > 0 and ldec_premium_sum < ldec_plan and ldec_premium_sum >= ldec_premium_sum_min then
		// $$HEX35$$1d043e0432043e043504200037043d043004470435043d043804350420003f043b0430043d04300420003e043f0440043504340435043b044f0435043c042000420430043a04$$ENDHEX$$: $$HEX36$$3804370420001c041004200031043504400435043c042000210443043c043c04430420003e043f043b043004470435043d043d043e04390420003f04400435043c04380438042000$$ENDHEX$$(premium_sum) 
		// $$HEX36$$380420003e043a044004430433043b044f0435043c042000350451042000320420003c0435043d044c04480443044e042000410442043e0440043e043d044304200034043e042000$$ENDHEX$$ldec_premium_sum_min
		ldec_plan = Truncate (ldec_premium_sum / ldec_premium_sum_min, 0) * ldec_premium_sum_min
					
		update dbo.ais_motivact_add_agreement set sum_plan = :ldec_plan where rep_id = :ld_rep_id ;
		
		if sqlca.sqlcode < 0 then
			ls_errmes = '$$HEX64$$1e044804380431043a04300420003f044004380420003f043e043f044b0442043a04350420003e0431043d043e043204380442044c042000410443043c043c04430420003f043b0430043d043004200034043b044f0420003c043e044204380432043004460438043e043d043d043e0433043e04200030043a04420430042000$$ENDHEX$$(rep_id = '+ &
							string (ld_rep_id) +'): ~n'+ sqlca.sqlerrtext
			messageBox ('$$HEX9$$1e044804380431043a043004200011041404$$ENDHEX$$', ls_errmes, StopSign!)
								
			ls_log += string (ld_rep_id) + char(9) +'- '+ left (ls_errmes, 235) + char(13) + char(10)
			ll_cnt_err ++
			
		else
			if sqlca.autocommit = false then 
				commit ;
			end if
			
			dw_list.object.ma_sum_plan[ll_row] = ldec_plan											// $$HEX17$$3d043e04320430044f042000410443043c043c04300420003f043b0430043d043004$$ENDHEX$$
			ll_rc = dw_list.SetItemStatus (ll_row, "ma_sum_plan", Primary!, NotModified!)	// $$HEX18$$3f043b0430043d0420003c0435043d044f0435043c042000320420004204300431043b04$$ENDHEX$$. ais_motivact_add_agreement

			ls_log += string (ld_rep_id) + char(9) + '+ $$HEX20$$1d043e0432043e043504200037043d043004470435043d043804350420003f043b0430043d043004$$ENDHEX$$: '+ string (ldec_plan, '#,##0.00') + char(13) + char(10)
		end if
		
	else
		// $$HEX30$$30043a04420420003d043504200041043e043e04420432043504420441044204320443043504420420003a044004380442043504400438044f043c04$$ENDHEX$$
		if ldec_plan < 0 then
			// $$HEX26$$150441043b043804200030043a04420420003d04350420003c043e044204380432043004460438043e043d043d044b0439042000$$ENDHEX$$ldec_plan = -1
			ls_errmes='$$HEX20$$10043a04420420003d04350420003c043e044204380432043004460438043e043d043d044b043904$$ENDHEX$$.'
		elseif ls_rep_state <> 'N' then
			ls_errmes='$$HEX15$$210442043004420443044104200030043a044204300420003d0435042000$$ENDHEX$$"$$HEX5$$1d043e0432044b043904$$ENDHEX$$".'
		elseif ldec_premium_sum >= ldec_premium_sum_min then
			ls_errmes='$$HEX31$$210443043c043c04300420003e043f043b043004470435043d043d043e04390420003f04400435043c043804380420003c0435043d044c04480435042000$$ENDHEX$$'+ string (ldec_premium_sum_min, '#,##0.00') +' $$HEX3$$400443043104$$ENDHEX$$.'
		else
			ls_errmes='$$HEX42$$210443043c043c04300420003e043f043b043004470435043d043d043e04390420003f04400435043c0438043804200031043e043b044c04480435042000410443043c043c044b0420003f043b0430043d043004$$ENDHEX$$.'
		end if
		ls_log += string (ld_rep_id) + char(9) +'- '+ ls_errmes + char(13) + char(10)
		ll_cnt_err ++
	end if 
	
	ll_row = dw_list.GetSelectedRow (ll_row)
loop

//if ll_rc = -2 then return -2

lsts_info.info = 'SyntaxFromSQL'
lsts_info.arg[1] = "select rep_id = '1234567890', replicate (' ', 250) as "+ '"$$HEX24$$20043504370443043b044c044204300442044b0420003f043e04340431043e044004300420003f043b0430043d043004$$ENDHEX$$"'
lsts_info.arg[2] = "style(type=grid) "
lsts_info.arg[3] = '$$HEX48$$20043504370443043b044c044204300442044b0420003f043e04340431043e044004300420003f043b0430043d043004200034043b044f0420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e043204$$ENDHEX$$'+ '#w3500#h1528' // $$HEX24$$3704300433043e043b043e0432043e043a042000380420004004300437043c04350440044b0420003e043a043d043004$$ENDHEX$$
lsts_info.arg[4] = ls_log
lsts_info.arg[5] = 'header0'   // $$HEX31$$32044b044004300432043d043804320430043d043804350420003704300433043e043b043e0432043a043e04320420003a043e043b043e043d043e043a04$$ENDHEX$$: 0 $$HEX2$$13202000$$ENDHEX$$Left, 1 $$HEX2$$13202000$$ENDHEX$$Right, 2 $$HEX2$$13202000$$ENDHEX$$Center

openWithParm (w_show_load_motivact_info, lsts_info)

return 0

end function

on u_report_list.create
int iCurrent
call super::create
this.p_9=create p_9
this.cb_show_agr=create cb_show_agr
this.cb_doc_load=create cb_doc_load
this.p_8=create p_8
this.cb_repid_load=create cb_repid_load
this.cbx_pdf=create cbx_pdf
this.cbx_xls=create cbx_xls
this.cb_log=create cb_log
this.cbx_full_log=create cbx_full_log
this.gb_dvou=create gb_dvou
this.p_7=create p_7
this.p_6=create p_6
this.p_5=create p_5
this.p_4=create p_4
this.p_3=create p_3
this.p_2=create p_2
this.rb_72=create rb_72
this.rb_30=create rb_30
this.st_action=create st_action
this.cb_dep=create cb_dep
this.cb_email=create cb_email
this.cb_req=create cb_req
this.cb_view=create cb_view
this.dw_list=create dw_list
this.cb_return=create cb_return
this.cb_action=create cb_action
this.cbx_dvou=create cbx_dvou
this.st_copy=create st_copy
this.em_copy=create em_copy
this.cbx_group=create cbx_group
this.cb_filter=create cb_filter
this.p_1=create p_1
this.dw_filter=create dw_filter
this.cbx_new_report=create cbx_new_report
this.cbx_test=create cbx_test
this.st_test=create st_test
this.rb_old=create rb_old
this.ddlb_action=create ddlb_action
this.cbx_exp_oss=create cbx_exp_oss
this.cbx_debug=create cbx_debug
iCurrent=UpperBound(this.Control)
this.Control[iCurrent+1]=this.p_9
this.Control[iCurrent+2]=this.cb_show_agr
this.Control[iCurrent+3]=this.cb_doc_load
this.Control[iCurrent+4]=this.p_8
this.Control[iCurrent+5]=this.cb_repid_load
this.Control[iCurrent+6]=this.cbx_pdf
this.Control[iCurrent+7]=this.cbx_xls
this.Control[iCurrent+8]=this.cb_log
this.Control[iCurrent+9]=this.cbx_full_log
this.Control[iCurrent+10]=this.gb_dvou
this.Control[iCurrent+11]=this.p_7
this.Control[iCurrent+12]=this.p_6
this.Control[iCurrent+13]=this.p_5
this.Control[iCurrent+14]=this.p_4
this.Control[iCurrent+15]=this.p_3
this.Control[iCurrent+16]=this.p_2
this.Control[iCurrent+17]=this.rb_72
this.Control[iCurrent+18]=this.rb_30
this.Control[iCurrent+19]=this.st_action
this.Control[iCurrent+20]=this.cb_dep
this.Control[iCurrent+21]=this.cb_email
this.Control[iCurrent+22]=this.cb_req
this.Control[iCurrent+23]=this.cb_view
this.Control[iCurrent+24]=this.dw_list
this.Control[iCurrent+25]=this.cb_return
this.Control[iCurrent+26]=this.cb_action
this.Control[iCurrent+27]=this.cbx_dvou
this.Control[iCurrent+28]=this.st_copy
this.Control[iCurrent+29]=this.em_copy
this.Control[iCurrent+30]=this.cbx_group
this.Control[iCurrent+31]=this.cb_filter
this.Control[iCurrent+32]=this.p_1
this.Control[iCurrent+33]=this.dw_filter
this.Control[iCurrent+34]=this.cbx_new_report
this.Control[iCurrent+35]=this.cbx_test
this.Control[iCurrent+36]=this.st_test
this.Control[iCurrent+37]=this.rb_old
this.Control[iCurrent+38]=this.ddlb_action
this.Control[iCurrent+39]=this.cbx_exp_oss
this.Control[iCurrent+40]=this.cbx_debug
end on

on u_report_list.destroy
call super::destroy
destroy(this.p_9)
destroy(this.cb_show_agr)
destroy(this.cb_doc_load)
destroy(this.p_8)
destroy(this.cb_repid_load)
destroy(this.cbx_pdf)
destroy(this.cbx_xls)
destroy(this.cb_log)
destroy(this.cbx_full_log)
destroy(this.gb_dvou)
destroy(this.p_7)
destroy(this.p_6)
destroy(this.p_5)
destroy(this.p_4)
destroy(this.p_3)
destroy(this.p_2)
destroy(this.rb_72)
destroy(this.rb_30)
destroy(this.st_action)
destroy(this.cb_dep)
destroy(this.cb_email)
destroy(this.cb_req)
destroy(this.cb_view)
destroy(this.dw_list)
destroy(this.cb_return)
destroy(this.cb_action)
destroy(this.cbx_dvou)
destroy(this.st_copy)
destroy(this.em_copy)
destroy(this.cbx_group)
destroy(this.cb_filter)
destroy(this.p_1)
destroy(this.dw_filter)
destroy(this.cbx_new_report)
destroy(this.cbx_test)
destroy(this.st_test)
destroy(this.rb_old)
destroy(this.ddlb_action)
destroy(this.cbx_exp_oss)
destroy(this.cbx_debug)
end on

event constructor;call super::constructor;// ************************************************
// Modified: 	03.06.2021	by: Gronskiy 
//     What: 	SYBASE-8168 $$HEX25$$20043504340430043a044204380440043e04320430043d0438043504200030043a04420430042000140412041e0423042000$$ENDHEX$$($$HEX17$$3d04430436043d043e04200032044b0432043e043404380442044c04200032042000$$ENDHEX$$Excel $$HEX4$$38043b0438042000$$ENDHEX$$PDF)
// ************************************************
n_cst_renins_security lnv_renins_security
string ls_error
string ls_User_Login
ib_open_period = FALSE

this.of_setresize(true)

this.inv_resize.of_register(dw_list, "ScaleToRight&Bottom")
this.inv_resize.of_register(cb_filter, "FixedToRight")
this.inv_resize.of_register(p_1, "FixedToRight")
this.inv_resize.of_register(cbx_group, "FixedToRight")
this.inv_resize.of_register(cbx_test, "FixedToRight")
this.inv_resize.of_register(cbx_new_report, "FixedToRight")
this.inv_resize.of_register(cbx_dvou, "FixedToRight")
this.inv_resize.of_register(gb_dvou, "FixedToRight")
this.inv_resize.of_register(rb_old, "FixedToRight")
this.inv_resize.of_register(rb_30, "FixedToRight")
this.inv_resize.of_register(rb_72, "FixedToRight")
this.inv_resize.of_register(em_copy, "FixedToRight")
this.inv_resize.of_register(st_copy, "FixedToRight")
this.inv_resize.of_register(cb_view, "FixedToBottom")
this.inv_resize.of_register(cb_req, "FixedToBottom")
this.inv_resize.of_register(cb_email, "FixedToBottom")

this.inv_resize.of_register(cb_action, "FixedToBottom")
this.inv_resize.of_register(cb_dep, "FixedToBottom")
this.inv_resize.of_register(st_action, "FixedToBottom")
this.inv_resize.of_register(ddlb_action, "FixedToBottom")

this.inv_resize.of_register(cb_return, "FixedToRight&Bottom")
this.inv_resize.of_register (cb_show_agr, "FixedToBottom")		// SYBASE-17221  $$HEX29$$14043e044004300431043e0442043a043004200038043d044204350440044404350439044104300420003e0442044704350442043e0432042000$$ENDHEX$$($$HEX18$$3c043e044204380432043004460438043e043d043d044b043504200030043a0442044b04$$ENDHEX$$) ABogachenkov 18.07.2025
this.inv_resize.of_register(cb_log, "FixedToBottom")

this.inv_resize.of_register(p_2, "FixedToBottom")
this.inv_resize.of_register(p_3, "FixedToBottom")
this.inv_resize.of_register(p_4, "FixedToBottom")
this.inv_resize.of_register(p_5, "FixedToBottom")
this.inv_resize.of_register(p_6, "FixedToBottom")
this.inv_resize.of_register(p_7, "FixedToBottom")
this.inv_resize.of_register (p_9, "FixedToBottom")		// SYBASE-17221 

this.inv_resize.of_register(cbx_debug, "FixedToRight")	// $$HEX19$$24043b0430043304200040043504360438043c04300420003e0442043b04300434043a043804$$ENDHEX$$.
this.inv_resize.of_register(cbx_full_log, "FixedToRight")	// $$HEX24$$1f043e043a0430043704300442044c0420003f043e043b043d044b04390420003b043e043304200030043a0442043004$$ENDHEX$$.
this.inv_resize.of_register(cbx_exp_oss, "FixedToRight") //$$HEX57$$12043a043b044e044704380442044c0420003a043e043d04420440043e043b044c0420004d043a0441043f043e044004420430042000320420001e042104210420003f0440043804200032044b0432043e0434043504200030043a0442043e0432042000320420004404300439043b044b04$$ENDHEX$$

//<!-- SYBASE-8168
this.inv_resize.of_register(cbx_xls, "FixedToBottom")
this.inv_resize.of_register(cbx_pdf, "FixedToBottom")
//-->

this.inv_resize.of_register (cb_repid_load, "FixedToRight")		// SYBASE-13857	ABogachenkov 20240301
this.inv_resize.of_register (p_8, "FixedToRight")

this.inv_resize.of_register (cb_doc_load, "FixedToRight")

//$$HEX44$$12043804340438043c043e04410442044c04200032043a043b044e04470430043504420441044f04200042043e043b044c043a043e04200034043b044f0420004d0442043804450420001b043e04330438043d043e043204$$ENDHEX$$: SerdyAn, KutyrEk
SELECT upper(suser_name()) INTO :ls_User_Login FROM (select 'One' as 'X') T using sqlca;
choose case ls_User_Login	//gs_logid
	case upper('SerdyAn'), upper('KutyrEk'), upper('A_test1'), &
		  upper('Agronsky'), upper('KopteMa'), upper('ABogachenkov'), upper('ShustNa'), upper('AKostyushko'), &
		  upper('KarpoOl3'), upper('ButorMa'), upper('LacheEk'),upper('Ymolochn'), upper('VarenYu'), upper('DKolomiets'), upper('VChaga'), upper('ShipiEk') 
		cbx_debug.visible = True
	case else 
		cbx_debug.visible = False 
end choose


is_filter_agent =''
is_id_filial = string(gd_our_subj_id)


dw_filter.post event ue_display()
//dw_filter.post event ue_filter_period()

//Sybase-724 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. $$HEX35$$1f0440043e043204350440044f0435043c0420003f04400430043204300420003d043004200041043e043704340430043d04380435042000370430043f0440043e0441043004$$ENDHEX$$
cb_req.enabled= (lnv_renins_security.check_access( 'AIS_CREATE_REQUEST',  ls_error)>0)

// SYBASE-3906. $$HEX10$$240438043b044c044204400420003d0430042000$$ENDHEX$$DDDW "$$HEX18$$21043f04380441043e043a0420003f043e0441044004350434043d0438043a043e043204$$ENDHEX$$" ( $$HEX13$$3f043e04200043043c043e043b04470430043d0438044e042000$$ENDHEX$$"$$HEX6$$1004330435043d0442044b04$$ENDHEX$$")
is_entity_filter = "com_type = '%' or com_type = 'A'" 

//SYBASE-19051 $$HEX3$$260411042000$$ENDHEX$$20260317 Gronskiy
this.event ue_change_for_cb()

end event

event destructor;call super::destructor;string ls_sql


sqlca.autocommit = TRUE

ls_sql = "drop table #temp_our_subj_id"
execute immediate :ls_sql;
sqlca.autocommit = FALSE

end event

type p_9 from picture within u_report_list
boolean visible = false
integer x = 3803
integer y = 1864
integer width = 73
integer height = 64
boolean originalsize = true
string picturename = "AddWatch5!"
boolean focusrectangle = false
end type

event clicked;cb_show_agr.event clicked ()

end event

type cb_show_agr from u_cb within u_report_list
boolean visible = false
integer x = 3781
integer y = 1840
integer width = 224
integer height = 112
integer taborder = 160
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "      $$HEX2$$14042104$$ENDHEX$$"
end type

event clicked;call super::clicked;// SYBASE-17221  $$HEX29$$14043e044004300431043e0442043a043004200038043d044204350440044404350439044104300420003e0442044704350442043e0432042000$$ENDHEX$$($$HEX18$$3c043e044204380432043004460438043e043d043d044b043504200030043a0442044b04$$ENDHEX$$) ABogachenkov 18.07.2025
long   crow
dec{0} ldec_repid

crow = dw_list.getRow ()
if crow < 1 or crow > dw_list.RowCount () then return

if pos ('MQY', dw_list.object.rep_com_type[crow]) = 0 then return

if dw_list.object.rep_state[crow] = 'Z' then 
	messageBox ('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX31$$1c043e044204380432043004460438043e043d043d044b043904200030043a044204200040043004410444043e0440043c04380440043e04320430043d04$$ENDHEX$$!', StopSign!)
	return
end if

ldec_repid = dw_list.object.rep_id[crow]
	
openWithParm (w_motivact_add_agreement, string (ldec_repid))

end event

type cb_doc_load from u_cb within u_report_list
integer x = 4306
integer y = 316
integer width = 663
integer height = 112
integer taborder = 30
integer weight = 400
string text = "$$HEX18$$170430043304400443043704380442044c0420003804370420004404300439043b043004$$ENDHEX$$"
end type

event clicked;call super::clicked;// SYBASE-17872 $$HEX47$$1f0440043e043204350440043a04300420003f0440043804200044043e0440043c04380440043e04320430043d043804380420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e04320420002000$$ENDHEX$$ABogachenkov 23.10.2025

//w_report_load lw
//
//open (lw)

if this.GetParent().GetParent().ClassName() = 'w_middleman_report' then
	Message.powerobjectparm = this.GetParent().GetParent()
end if
Message.StringParm = "w_report_load"
gnv_app.of_getframe().TriggerEvent ("pfc_Open")

end event

type p_8 from picture within u_report_list
integer x = 4590
integer y = 200
integer width = 73
integer height = 64
boolean bringtotop = true
boolean enabled = false
boolean originalsize = true
string picturename = "EditDataGrid!"
boolean focusrectangle = false
end type

type cb_repid_load from u_cb within u_report_list
string tag = "$$HEX24$$1f043e04380441043a0420003e0442044704350442043e04320420003f043e04200041043f04380441043a0443042000$$ENDHEX$$id"
integer x = 4567
integer y = 180
integer width = 402
integer height = 116
integer taborder = 20
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "      $$HEX8$$1804370420004404300439043b043004$$ENDHEX$$"
end type

event clicked;call super::clicked;// SYBASE-13857		$$HEX10$$2004300437044004300431043e0442043a043004$$ENDHEX$$. AIS. $$HEX24$$1f043e04380441043a0420003e0442044704350442043e04320420003f043e04200041043f04380441043a0443042000$$ENDHEX$$id
// ABogachenkov  20240301
//
OLEObject 	myoleobject 
OLEObject 	myworkbook 
long        li_rc, ll_id_cnt, ll_file_rows, ll_row_count=0, ll_row
string      ls_info, ls_value, ls_sql, ls_User
string      ls_file='', ls_path= 'c:\*.xls'
boolean     lb_error=false, lb_Visible = False, lb_debug 	//True
dec{0}      ld_rep_id

lb_debug = cbx_debug.checked	// $$HEX38$$150441043b04380420003f044204380447043a043004200040043504360438043c04300420003e0442043b04300434043a043804200043044104420430043d043e0432043b0435043d043004$$ENDHEX$$, $$HEX41$$42043e04200032043a043b044e044704300435043c042000430447043004410442043a04380420003a043e0434043004200034043b044f0420004d0442043e0433043e04200040043504360438043c043004$$ENDHEX$$.
if lb_debug then
	//$$HEX17$$270438044204300435043c042000340430043d043d044b0435042000380437042000$$ENDHEX$$ais_report_id_list
	SELECT suser_name() INTO :ls_User FROM (select 'One' as 'X') T;
	select count(*) into :ll_file_rows from dbo.ais_report_id_list where request_operator = :ls_User ;
	if ll_file_rows > 0 then
		li_rc = MessageBox("$$HEX21$$12043a043b044e04470451043d04200040043504360438043c0420003e0442043b04300434043a043804$$ENDHEX$$.", "$$HEX28$$21043f04380441043e043a0420003f043e043b04380441043e04320420004304360435043d04200037043004330440044304360435043d04$$ENDHEX$$.~r~r$$HEX16$$1f0440043e0434043e043b043604300435043c042000410420003d0438043c04$$ENDHEX$$?", Question!, YesNo!, 1 )
		if li_rc = 1 then
			goto LIST_REP
		end if
	end if
	//$$HEX23$$170430043304400443043604300435043c0420003d043e0432044b043904200041043f04380441043e043a042000$$ENDHEX$$rep_id $$HEX8$$3804370420004404300439043b043004$$ENDHEX$$
end if

myoleobject = CREATE OLEObject

li_rc = myoleobject.ConnectToNewObject ( "Excel.Application" )

if li_rc  <>  0 then
	MessageBox ("$$HEX6$$1e044804380431043a043004$$ENDHEX$$", "Error on Connect to Excel application: " + string (li_rc))
	DESTROY (myoleobject)
	return -1
end if

li_rc = GetFileOpenName ( "$$HEX24$$23043a043004360438044204350420004404300439043b04200041043e04200041043f04380441043a043e043c042000$$ENDHEX$$id $$HEX7$$3e0442044704350442043e043204$$ENDHEX$$",  ls_path, ls_file, "XLS", "$$HEX6$$2404300439043b044b042000$$ENDHEX$$Excel (*.xls;*.xlsx),*.xls;*.xlsx" , "C:\")

if li_rc < 1 then return 

SetPointer (HourGlass!)

if nvl (ls_file, '') <> '' then
	
	TRY
		myoleobject.Visible = lb_Visible
		myworkbook = myoleobject.Workbooks.Open (ls_path)
	
		ll_id_cnt = myworkbook.Sheets(1).Range("A1").CurrentRegion.Rows.Count	// $$HEX50$$3a043e043b043804470435044104420432043e0420004104420440043e043a04200034043e0420003f043504400432043e04390420001f041e041b041d041e04210422042c042e0420003f044304410442043e04390420004104420440043e043a043804$$ENDHEX$$

		if nvl (ll_id_cnt, 0) < 2 then	// $$HEX26$$320420003f043504400432043e04390420004104420440043e043a04350420003704300433043e043b043e0432043e043a042000$$ENDHEX$$"ID $$HEX6$$3e0442044704350442043004$$ENDHEX$$"
			lb_error = TRUE
			ls_info	= '$$HEX26$$120420004404300439043b04350420003e04420441044304420441044204320443044e0442042000340430043d043d044b043504$$ENDHEX$$!'
			MessageBox ('$$HEX18$$170430043304400443043704380442044c0420003804370420004404300439043b043004$$ENDHEX$$', ls_info, StopSign!)
		else
			ll_row_count 		= 0
			sqlca.AutoCommit = TRUE
			
			// $$HEX17$$470438044104420438043c0420004204300431043b04380446044304200041042000$$ENDHEX$$rep_id $$HEX25$$34043b044f042000420435043a0443044904350433043e0420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$
			SELECT suser_name() INTO :ls_User FROM (select 'One' as 'X') T;
			
			delete from dbo.ais_report_id_list where request_operator = :ls_User ;
			if sqlca.sqlcode <> 0 then
				lb_error = TRUE
				MessageBox ('$$HEX7$$1e044804380431043a0430042000$$ENDHEX$$delete dbo.ais_report_id_list', sqlca.sqlerrtext)
				ll_id_cnt = 0
			end if
		end if

		for ll_row = 2 to ll_id_cnt
			lb_error = FALSE
			ls_info  = ''
			
			ls_value = nvl (string (myworkbook.Sheets(1).Rows[ll_row].Cells[1].Value), '$$HEX5$$3f044304410442043e04$$ENDHEX$$')
			
			ld_rep_id = dec (ls_value)
			
			if ld_rep_id > 0 then
				// $$HEX10$$370430043304400443043604300435043c042000$$ENDHEX$$rep_id $$HEX9$$320420004204300431043b04380446044304$$ENDHEX$$
				INSERT INTO dbo.ais_report_id_list (rep_id, request_operator) VALUES (:ld_rep_id, :ls_User);
				
				if sqlca.sqlcode <> 0 then
					MessageBox ('$$HEX6$$1e044804380431043a043004$$ENDHEX$$', sqlca.sqlerrtext)
					lb_error = TRUE
					exit
				end if 	
				
				ll_row_count ++
			else
				ls_info	= '$$HEX29$$2404300439043b04200041043e0434043504400436043804420420003d0435043204350440043d044b0435042000340430043d043d044b043504$$ENDHEX$$: '+ ls_value
				MessageBox ('$$HEX18$$170430043304400443043704380442044c0420003804370420004404300439043b043004$$ENDHEX$$', ls_info, StopSign!)
				lb_error = TRUE
				exit
			end if
		next		
		
		sqlca.AutoCommit = FALSE
		
		myworkbook.Close (FALSE)
		
		if IsValid (myoleobject) then
			//myoleobject.DisconnectObject()
			myoleobject.Quit ()
			destroy myoleobject
		end if

		select count(*) into :li_rc from dbo.ais_report_id_list where request_operator = :ls_User ;
		
		if (ll_id_cnt - 1) <> li_rc and not lb_error then
			MessageBox ("$$HEX18$$170430043304400443043704380442044c0420003804370420004404300439043b043004$$ENDHEX$$", "$$HEX8$$210447043804420430043d043e042000$$ENDHEX$$req_id: " + string (ll_id_cnt - 1) + '~n$$HEX18$$34043e043104300432043b0435043d043e04200032042000370430043f0440043e044104$$ENDHEX$$: ' + string (li_rc)) //ll_row_count
		end if
		
	catch (throwable e)
		
		MessageBox ("$$HEX6$$1e044804380431043a043004$$ENDHEX$$", "RuntimeError: " + e.GetMessage ())
		li_rc = -1
		sqlca.AutoCommit = FALSE
	end try	
LIST_REP:
	if not lb_error then
		dw_filter.object.rep_id_yes[1] = -99	// $$HEX39$$43044104420430043d04300432043b0438043204300435043c0420003f044004380437043d0430043a0420003f043e04380441043a04300420003f043e04200041043f04380441043a0443042000$$ENDHEX$$id $$HEX20$$37043004330440044304360435043d043d044b04450420003804370420004404300439043b043004$$ENDHEX$$
		cb_filter.post event clicked ()
	end if
end if

end event

type cbx_pdf from checkbox within u_report_list
boolean visible = false
integer x = 2711
integer y = 1864
integer width = 151
integer height = 68
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = "pdf"
boolean checked = true
end type

type cbx_xls from checkbox within u_report_list
boolean visible = false
integer x = 2565
integer y = 1864
integer width = 155
integer height = 68
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = "xls"
boolean checked = true
end type

type cb_log from commandbutton within u_report_list
integer x = 4023
integer y = 1840
integer width = 347
integer height = 116
integer taborder = 150
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
string text = "$$HEX11$$1e0442043a0440044b0442044c0420003b043e043304$$ENDHEX$$"
end type

event clicked;boolean		lb_autocommit
datastore 	lds_result
long			ll_rowcount
decimal		ld_company_id
decimal		ld_rep_id
decimal		ld_entity_id
integer		li_group, li_flag_external, li_include_storno
string			ls_user_rep_number
integer		li_debug
window		lwnd_result

string			ls_system
string			ls_com_type
string			ls_rep_number
integer		li_sign_elec
datetime 	ldt_date_from
datetime 	ldt_date_to

	// $$HEX8$$21043e0437043404300435043c042000$$ENDHEX$$datastore $$HEX22$$4104200040043504370443043b044c0442043004420430043c04380420004004300441044704350442043004$$ENDHEX$$, $$HEX28$$3e043d043e04200020003f043e044104420440043e0435043d043e0420003d04300420003f0440043e044604350434044304400435042000$$ENDHEX$$usp_generate_report_2013,
	// $$HEX47$$320420003a043e0442043e0440043e043904200032044b043f043e043b043d044f043504420441044f0420003f0440043e044604350434044304400430042000330435043d04350440043004460438043804200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$.
	// $$HEX13$$12043e0437043204400430044904300435043c044b0439042000$$ENDHEX$$recordset - $$HEX26$$40043504370443043b044c0442043004420420004004300431043e0442044b0420003f0440043e04460435043404430440044b04$$ENDHEX$$
	//----------------------------------------------------------------------------------------------------------------------------
	lds_result = CREATE datastore
	//lds_result.DataObject =  'd_ds_generate_report_result'
	lds_result.DataObject =  'd_ds_generate_report_result_log'
	lds_result.SetTransObject(sqlca)
	
	dw_filter.AcceptText()

	//$$HEX23$$2d0442043e04200034043b044f04200041044204300440043e0433043e04200032044b0437043e04320430042000$$ENDHEX$$usp_generate_report_2020
	ld_company_id = -1
	li_group = -1
	ld_rep_id = -1
	ls_user_rep_number = ""
	li_include_storno = 0
	li_flag_external = 0
	li_debug = 44
	//sqlca.usp_get_trancount( ld_trancount)

	//$$HEX22$$2d0442043e04200034043b044f0420003d043e0432043e0433043e04200032044b0437043e04320430042000$$ENDHEX$$usp_generate_report_2020_log
	ld_company_id = dw_filter.getitemdecimal( 1, "our_subj_id")
	ld_rep_id = dw_filter.getitemdecimal( 1, "rep_id_yes")
	ld_entity_id = dw_filter.getitemdecimal( 1, "entity_id")
	ls_system = dw_filter.GetItemString(1, "syst_name")
	ls_com_type = dw_filter.GetItemString(1, "com_type")
	ls_rep_number = dw_filter.GetItemString(1, "rep_number")
	li_sign_elec = dw_filter.getitemNumber( 1, "sign_elec")
	ldt_date_from = dw_filter.getitemDateTime( 1, "date_from")
	ldt_date_to = dw_filter.getitemDateTime( 1, "date_to")
	
	
	// $$HEX26$$21043e04310441044204320435043d043d043e042000330435043d04350440043004460438044f04200030043a0442043e043204$$ENDHEX$$-$$HEX8$$3e0442044704350442043e0432042000$$ENDHEX$$($$HEX24$$32044b043f043e043b043d044f043504420441044f042000320420003f0440043e044604350434044304400435042000$$ENDHEX$$usp_generate_report_2013 $$HEX4$$34043b044f042000$$ENDHEX$$lds_result (d_ds_generate_report_result)
	// $$HEX26$$21043e044504400430043d044f0435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit	//$$HEX39$$2d0442043e04200031044b043b043e0420004104340435043b0430043d043e04200032042000410430043c043e043c0420003d043004470430043b0435042000440443043d043a04460438043804$$ENDHEX$$.
	lb_autocommit = sqlca.AutoCommit
	sqlca.AutoCommit = TRUE
	//execute dbo.usp_generate_report_2020
	//ll_rowcount = lds_result.Retrieve(ld_company_id, li_group, ld_rep_id, ls_user_rep_number, li_include_storno, li_flag_external, li_debug, 0)

	//execute dbo.usp_generate_report_2020_log
	ll_rowcount = lds_result.Retrieve(ld_company_id, ld_rep_id, ld_entity_id, ls_system, ls_com_type, ls_rep_number, li_sign_elec, ldt_date_from, ldt_date_to)
	
	//execute dbo.usp_generate_report_2020_log
	//    @our_subj_id numeric(10, 0) = -1
	//    , @rep_id numeric(10, 0) = NULL
	//    , @entity_id numeric(10, 0) = NULL
	//    , @system varchar(3) = NULL
	//    , @com_type varchar(1) = NULL
	//    , @rep_number varchar(32) = NULL
	//    , @sign_elec int = NULL
	//    , @report_start_dt datetime = NULL

	//execute dbo.usp_generate_report_2020
	//@our_subj_id, 			numeric(10, 0)				ld_company_id				-- ID $$HEX21$$3a043e043c043f0430043d043804380420003f043e04200043043c043e043b04470430043d0438044e04$$ENDHEX$$
	//@grouping, 				int = 0,                     	li_group						-- $$HEX15$$220438043f0420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$:
	//@rep_id, 					numeric(10, 0) = NULL	ld_rep_id						-- ID  $$HEX20$$410443044904350441044204320443044e044904350433043e0420003e0442044704350442043004$$ENDHEX$$, $$HEX30$$320420003a043e0442043e0440044b043904200031044304340443044204200034043e043104300432043b0435043d044b0420001a04120420002000$$ENDHEX$$($$HEX12$$42043e043b044c043a043e04200034043b044f0420002000$$ENDHEX$$@grouping = 0)
	//@user_rep_number		varchar(32) = NULL		ls_user_rep_number		-- $$HEX12$$1d043e043c043504400420003e0442044704350442043004$$ENDHEX$$, $$HEX23$$37043004340430043d043d044b04390420003f043e043b044c0437043e0432043004420435043b0435043c042000$$ENDHEX$$($$HEX12$$42043e043b044c043a043e04200034043b044f0420002000$$ENDHEX$$@grouping = 3)
	//@include_storno			int = 1						1                 				-- $$HEX43$$3f044004380437043d0430043a042000200032043a043b044e04470435043d0438044f0420003204200030043a0442044b042000410442043e0440043d04380440043e04320430043d043d044b04450420001a041204$$ENDHEX$$
	//@flag_external			int = 0                   		li_flag_external				-- $$HEX37$$3f044004380437043d0430043a042000370430043f043e043b043d0435043d0438044f0420003d043e043c043504400430042000380420003404300442044b04200030043a0442043004$$ENDHEX$$. SYBASE-7122 2020-09-29 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 
	//@debug 					int = NULL                     0								-- $$HEX5$$20043504360438043c04$$ENDHEX$$: $$HEX8$$3e0442043b04300434043a0438042000$$ENDHEX$$@debug = 1; NULL $$HEX4$$38043b0438042000$$ENDHEX$$0 - $$HEX13$$4004300431043e04470438043904200040043504360438043c04$$ENDHEX$$; 55 - $$HEX32$$3004320442043e043c043004420438044704350441043a0430044f042000330435043d04350440043004460438044f0420003e0442044704510442043e043204$$ENDHEX$$.
	//@spid 						int = NULL                     Null							-- $$HEX25$$22043e043b044c043a043e04200034043b044f04200040043504360438043c04300420003e0442043b04300434043a043804$$ENDHEX$$, $$HEX9$$37043d043004470435043d04380435042000$$ENDHEX$$@spid $$HEX37$$3c043e0436043d043e0420003f043504400435043404300442044c042000470435044004350437042000320445043e0434043d043e04390420003f043004400430043c04350442044004$$ENDHEX$$, $$HEX12$$38043d04300447043504200031043504400451043c042000$$ENDHEX$$@@SPID
	IF sqlca.sqlcode <> 0 THEN
		messagebox ("$$HEX26$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504$$ENDHEX$$", "$$HEX48$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$~r" + sqlca.sqlerrtext)
		//sqlca.of_rollback()	-- ROLLBACK $$HEX70$$37043404350441044c0420003104350441043f043e043b043504370435043d042000420430043a0420003a0430043a04200032044b043f043e043b043d044f043b04300441044c0420003f0440043e044104420430044f0420003e043f04350440043004460438044f042000410420003e0434043d043e04390420004204300431043b043804460435043904$$ENDHEX$$. 
		//$$HEX20$$1e043d04300420003b04380431043e04200032044b043f043e043b043d0438043b04300441044c04$$ENDHEX$$, $$HEX8$$3b04380431043e0420003d0435044204$$ENDHEX$$. $$HEX21$$150441043b04380420003f0440043e04380437043e0448043b04300420003e044804380431043a043004$$ENDHEX$$, $$HEX45$$42043e0420003d0438044704350433043e0420004104340435043b0430043d043e0420003d043504200031044b043b043e042000380420003e0442043a04300442044b043204300442044c0420003d0435044704350433043e04$$ENDHEX$$.
		//$$HEX74$$2204400430043d04370430043a04460438044f04200034043b044f04200041043e0432043c043504410442043d043e0433043e04200032044b0432043e043b043d0435043d0438044f04200041043b043504340443044e0449043504390420003e043f043504400430044604380438042000420443044204200042043e043604350420003d04350420003d04430436043d043004$$ENDHEX$$. $$HEX38$$2d044204380420003e043f0435044004300446043804380420003d0435042000370430043204380441044f04420420003e0434043d04300420003e044204200034044004430433043e043904$$ENDHEX$$.
	END IF

	//----------------------------------------------------------------------------------------------------------------------------
	// $$HEX23$$1e0442043e04310440043004360435043d0438043504200040043504370443043b044c044204300442043e043204$$ENDHEX$$
	//----------------------------------------------------------------------------------------------------------------------------
	//OpenWithParm ( lwnd_result, lds_result, "w_generate_report_result" )
	OpenWithParm ( lwnd_result, lds_result, "w_generate_report_result_log" )
	// Retrieve $$HEX68$$41043f04380441043a04300420001a041204200032044b043f043e043b043d044f043504420441044f04200042043e043b044c043a043e04200034043b044f04200041043b044304470430044f04200041043e043704340430043d0438044f04200045043e0442044f04200031044b0420003e0434043d043e0433043e04200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$
	
	//if ll_rowcount > 0 then 
	//	IF lds_result.Find("NOT IsNull(rep_id) ", 1, ll_rowcount) > 0 THEN	cb_filter.post event clicked()
	//END IF

	sqlca.AutoCommit = lb_autocommit
	if IsValid(lds_result) then destroy lds_result
	return 0

end event

type cbx_full_log from checkbox within u_report_list
integer x = 3986
integer y = 704
integer width = 951
integer height = 64
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = "$$HEX29$$1f043e043a0430043704300442044c0420003f043e043b043d044b04390420003b043e04330420003f043e0420003e0442044704510442044304$$ENDHEX$$"
boolean lefttext = true
end type

event clicked;if this.checked then
	dw_list.Object.DataWindow.Detail.Height.AutoSize = "Yes"
else
	dw_list.Object.DataWindow.Detail.Height.AutoSize = "No"
end if
end event

type gb_dvou from groupbox within u_report_list
boolean visible = false
integer x = 3986
integer y = 544
integer width = 841
integer height = 160
integer taborder = 60
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
end type

type p_7 from picture within u_report_list
boolean visible = false
integer x = 3438
integer y = 1868
integer width = 73
integer height = 64
boolean enabled = false
boolean originalsize = true
string picturename = "Custom038!"
boolean focusrectangle = false
end type

type p_6 from picture within u_report_list
integer x = 3017
integer y = 1864
integer width = 73
integer height = 64
boolean enabled = false
boolean originalsize = true
string picturename = "Run!"
boolean focusrectangle = false
end type

type p_5 from picture within u_report_list
boolean visible = false
integer x = 1399
integer y = 1864
integer width = 73
integer height = 64
boolean enabled = false
boolean originalsize = true
string picturename = "Custom025!"
boolean focusrectangle = false
end type

type p_4 from picture within u_report_list
integer x = 878
integer y = 1864
integer width = 73
integer height = 64
boolean enabled = false
boolean originalsize = true
string picturename = "GroupBox!"
boolean focusrectangle = false
end type

type p_3 from picture within u_report_list
integer x = 471
integer y = 1864
integer width = 73
integer height = 64
boolean enabled = false
boolean originalsize = true
string picturename = "FormatDollar!"
boolean focusrectangle = false
end type

type p_2 from picture within u_report_list
integer x = 55
integer y = 1864
integer width = 73
integer height = 64
boolean enabled = false
boolean originalsize = true
string picturename = "RegistrationDir5!"
boolean focusrectangle = false
end type

type rb_72 from radiobutton within u_report_list
boolean visible = false
integer x = 3973
integer y = 256
integer width = 553
integer height = 64
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = "$$HEX11$$24043e0440043c04300420003f043e0420003f044004$$ENDHEX$$. $$HEX2$$16212000$$ENDHEX$$72"
end type

type rb_30 from radiobutton within u_report_list
boolean visible = false
integer x = 4027
integer y = 636
integer width = 695
integer height = 64
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = "$$HEX19$$24043e0440043c04300420003f043e0420003f04400438043a04300437044304200016212000$$ENDHEX$$30"
end type

type st_action from statictext within u_report_list
integer x = 1714
integer y = 1868
integer width = 242
integer height = 64
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = "$$HEX8$$14043504390441044204320438043504$$ENDHEX$$"
boolean focusrectangle = false
end type

type cb_dep from u_cb within u_report_list
integer x = 864
integer y = 1840
integer width = 494
integer height = 116
integer taborder = 120
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "     $$HEX13$$1f043e043404400430043704340435043b0435043d0438044f04$$ENDHEX$$"
end type

event clicked;call super::clicked;long ll_row, ll_count, i
string ls_filter, ls_filter_fix, ls_filter_sel, ls_filter_dep
datastore lds 
lds = create datastore
lds.dataobject = 'd_check_dep_for_sel'
dw_list.setredraw( false)
//if trim(is_filter_agent)<>'' and trim(is_filter_null)<>'' then 
//ls_filter = is_filter_agent +' and ' +is_filter_null else 
ls_filter = is_filter_agent  ///+is_filter_null
dw_list.setfilter( ls_filter )
dw_list.filter( )
dw_list.setsort("if(Isnull(dep_full_name),'<$$HEX15$$3f044304410442043e043504200037043d043004470435043d0438043504$$ENDHEX$$>',dep_full_name) a" )
dw_list.sort()
if ls_filter<>'' then ls_filter_fix = ls_filter +' and '
ls_filter_sel = ls_filter_fix +" (If(isNull(dep_full_name),'<$$HEX15$$3f044304410442043e043504200037043d043004470435043d0438043504$$ENDHEX$$>',dep_full_name) <> if(isNull(dep_full_name[-1]),'<$$HEX15$$3f044304410442043e043504200037043d043004470435043d0438043504$$ENDHEX$$>',dep_full_name[-1]) or GetRow () = 1 )" 
dw_list.SetFilter( ls_filter_sel)
dw_list.filter( )
ll_count = dw_list.rowcount( )
if  ll_count > 0 then
	for i =1 to ll_count
		ll_row = lds.insertrow( 0)
		lds.object.dep_full_name[ll_row] = dw_list.object.dep_full_name[i]
	next
	OpenWithParm(w_check_dep_for_sel,lds)
	if isValid(Message) then
		ls_filter_dep = trim(nvl(message.stringparm,''))
		
		is_filter_dep = ls_filter_dep
	
//		if trim(is_filter_agent)<>'' and trim(is_filter_null)<>'' then 
//			ls_filter = is_filter_agent +' and ' +is_filter_null 
//		else 
			ls_filter = is_filter_agent // +is_filter_null
		//end if	
		if trim(ls_filter)<>'' and len(is_filter_dep) > 0 then	 
			ls_filter_fix = ls_filter +' and '
			
			//MessageBox('3',ls_filter_fix)
		else
		
			 ls_filter_fix =ls_filter
			//MessageBox('4',ls_filter_fix)
		end if
		ls_filter_fix +=ls_filter_dep
		//if right(trim(ls_filter_fix+is_filter_dep),3 ) ='and' then ls_filter_fix = mid(trim(ls_filter_fix+is_filter_dep),1, len(trim(ls_filter_fix+is_filter_dep))-3)
		dw_list.SetFilter(ls_filter_fix)
//	else
//		
//		is_filter_dep =''
//		if trim(is_filter_agent)<>'' and trim(is_filter_null)<>'' then ls_filter = is_filter_agent +' and ' +is_filter_null else ls_filter = is_filter_agent  +is_filter_null
//		if ls_filter<>'' and trim(is_filter_dep)<>'' then ls_filter_fix = ls_filter +' and '
//	MessageBox('',ls_filter_fix+is_filter_dep)
//		dw_list.SetFilter(ls_filter_fix+is_filter_dep )
end if	
	
else
	//if trim(is_filter_agent)<>'' and trim(is_filter_null)<>'' then ls_filter = is_filter_agent +' and ' +is_filter_null else 
	ls_filter = is_filter_agent // +is_filter_null
	if ls_filter<>'' and trim(is_filter_dep)<>'' then ls_filter_fix = ls_filter +' and '
	dw_list.SetFilter(ls_filter_fix+is_filter_dep )

end if

dw_list.filter( )
dw_list.selectrow( 0, false)

dw_list.setredraw( true)
//dw_list.groupcalc( )
end event

type cb_email from u_cb within u_report_list
boolean visible = false
integer x = 1367
integer y = 1844
integer width = 320
integer height = 116
integer taborder = 110
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "     Email"
end type

event clicked;call super::clicked;datastore ds_report
mailMessage 	lm_Msg
mailFileDescription	lm_files[]
string				ls_info, ls_state, ls_list_number, ls_caption, ls_filename, ls_email, ls_rep_number
long				ll_row, ll_row_old, ll_r, ll_start_row

integer			li_email_flag
n_cst_string	lnv_string
string				ls_arr_email[]
integer			li_email_count, li_n, li_em

string				ls_note, ls_error, ls_path, ls_rep_type, ls_sum_literal
decimal			ld_mid_id
string 			ls_system, ls_department_code,  ls_char_value, ls_company, ls_city, ls_person_info
long				ll_our_subj_id, ll_ag_id

mailSession 			lm_Ses
mailReturnCode 	lm_Ret

// $$HEX38$$170430043f0440043004480438043204300435043c0420003f043e04340442043204350440043604340435043d043804350420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$
if MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX59$$12044b043f043e043b043d04380442044c0420003e0442043f044004300432043a04430420004d043b0435043a04420440043e043d043d044b04450420003f043804410435043c04200034043b044f0420003e0442043c043504470435043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$?" + & 
										"~r($$HEX9$$1f0435044004350434042000420435043c04$$ENDHEX$$, $$HEX21$$3a0430043a0420003d0430043604300442044c0420003d04300420003a043d043e043f043a0443042000$$ENDHEX$$Yes, $$HEX9$$3f0440043e043204350440044c0442043504$$ENDHEX$$, $$HEX4$$470442043e042000$$ENDHEX$$OutLook $$HEX8$$4004300431043e044204300435044204$$ENDHEX$$)",Question!,YesNo!) <> 1 then
	return 0
end if

oleobject lnv_app, lnv_namespace
long		ll_rc
string		ls_null

lnv_app = create oleobject
ll_rc = lnv_app.ConnectToObject("", "OutLook.Application")
if nvl(ll_rc, -1) <> 0 then
	MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX21$$1d0435043e04310445043e04340438043c043e042000370430043f04430441044204380442044c042000$$ENDHEX$$OutLook")
	destroy  lnv_app
	return 0
end if
lnv_app.DisconnectObject ( )


ll_row = dw_list.GetSelectedRow(0)
if ll_row <= 0 then ll_row = dw_list.getrow() 
if ll_row <= 0 then return 0

ls_path = "C:\tmp"
if GetFolder("$$HEX27$$12044b0431043504400438044204350420003f04430442044c04200034043b044f0420004504400430043d0435043d0438044f042000$$ENDHEX$$PDF $$HEX6$$4404300439043b043e043204$$ENDHEX$$", ls_path) <> 1 then return 0

ls_note = '$$HEX11$$14043e04310440044b0439042000340435043d044c04$$ENDHEX$$!' + char(13) + char(10) + & 
			'$$HEX79$$1e041e041e042000ab001304400443043f043f0430042000200435043d0435044104410430043d0441042000210442044004300445043e04320430043d0438043504bb0020003f0440043e04410438044204200012043004410420003f04400438043d044f0442044c042000320420004004300431043e0442044304200032043b043e04360435043d043d044b04350420003f04380441044c043c043004$$ENDHEX$$.'+ char(13) + char(10) + & 
			'$$HEX112$$1f044004380420003f043e043b044304470435043d04380438042000340430043d043d043e0433043e0420003f04380441044c043c04300420003f0440043e04410438043c04200012043004410420003f044004380441043b04300442044c0420003f043e04340442043204350440043604340435043d043804350420003e0420003f043e043b044304470435043d043804380420004104200043043a043004370430043d04380435043c042000240418041e0420003f04400438043d044f0432044804350433043e04200041043e0442044004430434043d0438043a043004$$ENDHEX$$.'+ char(13) + char(10) + & 
			char(13) + char(10) + char(13) + char(10) + & 
			'$$HEX11$$21042000430432043004360435043d04380435043c04$$ENDHEX$$,'+ char(13) + char(10) + & 
			'$$HEX25$$1e044204340435043b0420003e0444043e0440043c043b0435043d0438044f0420003e043f04350440043004460438044f04$$ENDHEX$$'+ char(13) + char(10) +  char(13) + char(10) + & 
			'$$HEX19$$210430043c04350446043a0430044f0420001b044e0434043c0438043b043004200020002000$$ENDHEX$$' +  char(13) + char(10) + & 
			'$$HEX3$$420435043b04$$ENDHEX$$: 725-10-50, $$HEX3$$34043e043104$$ENDHEX$$.3677	'+  char(13) + char(10) + & 
			'e-mail: lsametskaya@renins.com' 
			

			
// Create a mail session
lm_Ses = create mailSession

// Log on to the session
//lm_Ret = lm_Ses.mailLogon("MS Exchange Settings", "", mailNewSession!)
lm_Ret = lm_Ses.mailLogon("", "", mailNewSession!)


choose case lm_Ret
	case mailReturnSuccess!
		ls_info = "mailReturnSuccess"
	case mailReturnLoginFailure!
		ls_info = "mailReturnLoginFailure"
	case mailReturnInsufficientMemory!
		ls_info = "mailReturnInsufficientMemory"
	case mailReturnTooManySessions!
		ls_info = "mailReturnTooManySessions"
	case mailReturnUserAbort!
		ls_info = "mailReturnUserAbort"
	case else
		ls_info = "ERROR"
end choose
IF lm_Ret <> mailReturnSuccess! THEN
	 MessageBox("",  '$$HEX37$$1e044804380431043a04300420003f043e0434043a043b044e04470435043d0438044f0420003a0420003f043e04470442043e0432043e0439042000410438044104420435043c043504$$ENDHEX$$:~r' + ls_info)
	 DESTROY lm_Ses
	 RETURN -1
end IF	

ds_report = CREATE datastore
ds_report.DataObject = "d_agent_report_pdf"
ds_report.SetTRansObject(sqlca)
	


DO WHILE (ll_row > 0)

	ls_rep_type = dw_list.GetItemString(ll_row, "rep_type")
	ld_mid_id = dw_list.GetItemDecimal(ll_row, "entity_id")
	
	if IsNull(ld_mid_id) then 
		ll_row = dw_list.GetSelectedRow(ll_row)
		CONTINUE
	end if
	
	ls_system = nvl(dw_list.GetItemString(ll_row, "system"), '%')
	ls_rep_number  = nvl(dw_list.GetItemString(ll_row, "rep_number"), "$$HEX1$$3104$$ENDHEX$$/$$HEX1$$3d04$$ENDHEX$$")
	ls_department_code= nvl(dw_list.GetItemString(ll_row, "department_code"), '%')
	ll_our_subj_id = dw_list.GetItemDecimal(ll_row, "our_subj_id")
		
	select e.entity_email into :ls_email
	from  ais_entity_data e 
	where e.entity_id = :ld_mid_id 
	  and e.date_to is null
	 using sqlca;
	
	if sqlca.sqlcode <> 0 or nvl(ls_email, "") = ""  then
		 if MessageBox('$$HEX8$$1e044204470435044204200016212000$$ENDHEX$$' + ls_rep_number,  '$$HEX24$$1d04350420003d0430043904340435043d0420003f043e04470442043e0432044b043904200030043404400435044104$$ENDHEX$$.~r$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?' , & 
		 					Question!, YesNo!) <> 1 then
		 	EXIT
		else
			ls_email = ""
		end if
	end if
	
	if LEN(ls_email) > 0 and Pos(ls_email , "@") <= 1 then
		 if MessageBox('$$HEX8$$1e044204470435044204200016212000$$ENDHEX$$' + ls_rep_number, "$$HEX23$$1d0435043204350440043d044b04390420003f043e04470442043e0432044b043904200030043404400435044104$$ENDHEX$$: " + ls_email + '.~r$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?' , & 
		 					Question!, YesNo!) <> 1 then
		 	EXIT
		else
			ls_email = ""
		end if
	end if

	ls_filename = dw_list.GetItemString(ll_row, "rep_number")
	ls_filename = lnv_string.of_GlobalReplace(ls_filename, ".", "_")
	ls_filename = lnv_string.of_GlobalReplace(ls_filename, ",", "_")
	ls_filename = lnv_string.of_GlobalReplace(ls_filename, "\", "_")
	ls_filename = lnv_string.of_GlobalReplace(ls_filename, "/", "_")
	
	ls_filename = ls_path + "\" + ls_filename + ".pdf"
	
	if ls_rep_type <> 'S' then
		ds_report.DataObject = "d_agent_report_pdf"
	else
		ds_report.DataObject = "d_sale_report_pdf"
	end if
	ds_report.SetTRansObject(sqlca)
	ds_report.Object.DataWindow.Export.PDF.Method = Distill!
	ds_report.Object.DataWindow.Printer = "Sybase DataWindow PS"
	ds_report.Object.DataWindow.Export.PDF.Distill.CustomPostScript="Yes"
	ds_report.Retrieve(dw_list.GetItemDecimal(dw_list.getrow() , "rep_id"))
	
	select char_value into :ls_char_value from ag_report_char where rep_system  = :ls_system 
	and :ls_department_code like policy_type
	and our_subj_id = :ll_our_subj_id
	using sqlca;
	
	IF sqlca.sqlcode = 100 and ls_system <> '%' then
		select char_value into :ls_char_value from ag_report_char where rep_system  = '%'
		and :ls_department_code like policy_type
		and our_subj_id = :ll_our_subj_id
		using sqlca;
	end if
	
	ls_char_value = nvl(ls_char_value, "$$HEX54$$130435043d043504400430043b044c043d043e0433043e04200034043804400435043a0442043e044004300420001f043e0434043104350440043504370441043a043e043904200015043b0435043d044b04200012043b043004340438043c04380440043e0432043d044b04$$ENDHEX$$, $$HEX31$$34043504390441044204320443044e0449043504390420003d04300420003e0441043d043e04320430043d04380438042000230441044204300432043004$$ENDHEX$$")
	
	select max(c.corp_full_name), max(a.adr_city) into :ls_company, :ls_city
	from mis.dbo.corporation c, mis.dbo.address a 
	where c.subj_id = :ll_our_subj_id
	  and c.subj_id = a.subj_id 
	  and a.adrtype_id = 'L' 
	using sqlca;
	
	ls_company = nvl(ls_company, '$$HEX4$$1e041e041e042000$$ENDHEX$$"$$HEX28$$1304400443043f043f0430042000200435043d0435044104410430043d0441042000210442044004300445043e04320430043d0438043504$$ENDHEX$$"')
	ls_city = TRIM(nvl(ls_city, '$$HEX1$$3304$$ENDHEX$$. $$HEX6$$1c043e0441043a0432043004$$ENDHEX$$'))
	if Pos(ls_city, '$$HEX1$$3304$$ENDHEX$$.') <= 0  then ls_city  = '$$HEX1$$3304$$ENDHEX$$. ' + ls_city
	
	if ls_rep_type = 'B' then
		ll_ag_id = dw_list.GetItemDecimal(ll_row, "ag_id")
		select person_info into :ls_person_info
		from ais_entity_basis ag where ag.mis_ag_id = :ll_ag_id
		using sqlca;
		
		ls_person_info = nvl(ls_person_info, "")
		if LEN(ls_person_info ) > 0 then ls_person_info = ', $$HEX7$$320420003b043804460435042000$$ENDHEX$$' + ls_person_info
	else
		ls_person_info = ""
	end if
	
	
	ds_report.setItem(1, "city", ls_city)
	ds_report.setItem(1, "manager", ls_char_value)
	ds_report.setItem(1, "person_info", ls_person_info)
	ds_report.SetItem(1, "com_literal", sum_literal(ds_report.GEtItemDecimal(1, "rep_sum") - ds_report.GEtItemDecimal(1, "com_sum_deduct")) )
	ds_report.SetItem(1, "premium_literal", sum_literal(ds_report.GEtItemDecimal(1, "premium_sum")) )
	
	if ds_report.DataObject = "d_agent_report_pdf" then
		ds_report.SetItem(1, "deduct_com_literal", sum_literal(ds_report.GEtItemDecimal(1, "com_sum_deduct")) )
	end if
	
	
	ds_report.AcceptText()
	ll_r = ds_report.SaveAs(ls_filename, PDF!, true)
	if ll_r <> 1 then
		 if MessageBox('$$HEX8$$1e044204470435044204200016212000$$ENDHEX$$' + ls_rep_number,  '$$HEX24$$1e044804380431043a043004200041043e044504400430043d0435043d0438044f0420004404300439043b0430042000$$ENDHEX$$"' + ls_filename + '".~r$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?' , & 
		 					Question!, YesNo!) <> 1 then
		 	EXIT
		else
			ll_row = dw_list.GetSelectedRow(ll_row)
			CONTINUE
			
		end if
	end if
	
	ls_error = ""
	
//	ls_email = 'EGolovacheva@renins.com'
//	ls_email = 'ABaryshev@renins.com'

	// Populate the mailMessage structure
	
	if LEN(ls_email) > 0 then
	
		lm_Msg.AttachmentFile[1].FileType = mailAttach!
		lm_Msg.AttachmentFile[1].FileName =  ls_filename
		lm_Msg.AttachmentFile[1].PathName = ls_filename
		lm_Msg.AttachmentFile[1].Position = 1
		lm_Msg.Subject = '$$HEX28$$1304400443043f043f0430042000200435043d0435044104410430043d0441042000210442044004300445043e04320430043d0438043504$$ENDHEX$$: $$HEX16$$1004330435043d04420441043a043804350420003e0442044704350442044b04$$ENDHEX$$.'
		lm_Msg.NoteText = ls_note
		lm_Msg.Recipient[1].name = ls_email
		lm_Msg.ReceiptRequested	 = TRUE		// $$HEX47$$110443043404350442042000330435043d0435044004380442044c0441044f04200043043204350434043e043c043b0435043d043804350420003e0420004704420435043d0438043804200041043e043e043104490435043d0438044f04$$ENDHEX$$
		// Send the mail
		lm_Ret = lm_Ses.mailSend(lm_Msg)
		
		IF lm_Ret <> mailReturnSuccess! THEN
			 if MessageBox('$$HEX8$$1e044204470435044204200016212000$$ENDHEX$$' + ls_rep_number,  '$$HEX28$$1f043e04470442043e0432043e043504200041043e043e043104490435043d043804350420003d0430042000300434044004350441042000$$ENDHEX$$"' + ls_email + '" $$HEX13$$3d04350420003e0442043f044004300432043b0435043d043e04$$ENDHEX$$.~r$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?' , & 
								Question!, YesNo!) <> 1 then
				EXIT
			end if
		END IF
	
	end if


	ll_row = dw_list.GetSelectedRow(ll_row)
LOOP

destroy (ds_report)
lm_Ses.mailLogoff()
DESTROY lm_Ses

	

//long ll_rc
//oleobject lnv_app, lnv_item
//
//lnv_app = create oleobject
//lnv_item = create oleobject
//ll_rc = lnv_app.ConnectToNewObject("OutLook.Application")
//
//lnv_item = lnv_app.CreateItem(0)
//
//lnv_item.Body = "test"
//lnv_item.Subject = "test"
//lnv_item.Recipients.Add ("EGolovacheva@renins.com")
//lnv_item.Send()
//
//
//lnv_app.DisconnectObject ( )
//
//destroy  lnv_item
//destroy  lnv_app
//
//return 0
//


RETURN 1
end event

type cb_req from u_cb_edit within u_report_list
integer x = 448
integer y = 1840
integer width = 402
integer height = 116
integer taborder = 100
integer weight = 400
fontcharset fontcharset = russiancharset!
boolean enabled = false
string text = "      $$HEX6$$170430043f0440043e044104$$ENDHEX$$"
end type

event clicked;
long 			ll_row,ll_head_id, ll_entity_id, ll_req_id, ll_ag_id
w_sheet 		lw_sheet
long 		li_returnresult
string 		ls_rep_state, ls_agent_type, ls_individual_keeper 
decimal		ld_rep_total, ld_payed_sum
any 			la_value
string         ls_cdp_key, ls_error
n_cst_renins_security lnv_renins_security
string 		ls_rep_type
string			ls_bank_account_num
long			li_closed
int				li_req_authrize
int				li_count_dep_null
long			ll_rep_id
string 		ls_cash_flow_code
decimal 		ld_rep_sum

ll_row = dw_list.GetRow()

If ll_row < 1 then Return -1
//if left(nvl(dw_list.GetItemString(ll_row, "rep_type"), ""),1) = "A" then
//if gnv_app.ib_admin_role or gnv_app.ib_form_report then
//else
//	MessageBox('$$HEX3$$100418042104$$ENDHEX$$2','$$HEX48$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d043004200040043504340430043a044204380440043e04320430043d043804350420003e0442044704350442043004$$ENDHEX$$')
//	return
//end if	
//end if
ls_rep_state = dw_list.Object.rep_state[ll_row]
ll_head_id = dw_list.Object.rep_id[ll_row]
ls_agent_type = dw_list.Object.rep_type[ll_row]
ll_entity_id = dw_list.Object.entity_id[ll_row]
//SYBASE-2582
ls_cdp_key = dw_list.Object.cdp_key[ll_row]
ls_rep_type = dw_list.GEtItemString(ll_row, "rep_type")
ll_rep_id = dw_list.GetItemNumber(ll_row, "rep_id")
ll_req_id = NVL(dw_list.GEtItemNumber(ll_row, "req_id"), 0)
// $$HEX44$$150441043b0438042000370430043f0440043e04410420003d043004200032044b043f043b04300442044304200034043b044f0420003e04420447045104420430042000430436043504200041043e043704340430043d04$$ENDHEX$$, $$HEX18$$3f0440043e04410442043e0420003e0442043a0440043e0435043c042000350433043e04$$ENDHEX$$.
// !!! SUPRT-17561  ABogachenkov 18.05.2026  $$HEX23$$170430043a043e043c043c0435043d044204380440043e04320430043b0420003e0431044004300442043d043e04$$ENDHEX$$, $$HEX37$$3f043e0441043b043504200042043e0433043e0420003a0430043a04200022043e043b044f0420004004300441043a043e043c043c0435043d044204380440043e04320430043b042000$$ENDHEX$$28.04.2026
//if ll_req_id > 0 then
//	goto OPEN_REQUEST
//end if	

SELECT cash_flow_code INTO :ls_cash_flow_code FROM ais_report WHERE rep_id = :ll_rep_id;

if ls_rep_state = 'N'  or ls_rep_state = 'X' then    // SYBASE-3333 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 20.04.2016 $$HEX13$$1d043e0432044b04390420004104420430044204430441042000$$ENDHEX$$"$$HEX10$$3f0440043e0431043b0435043c043d044b043904$$ENDHEX$$"
	MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$","$$HEX20$$1e04420447043504420420003d04350420003f043e04340442043204350440043604340435043d04$$ENDHEX$$. $$HEX27$$21043e043704340430043d04380435042000370430043f0440043e044104300420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$.")
	Return -1
end if

if nvl(dw_list.GetItemDecimal(ll_row, "export_status"), 0) <> 0 and ls_rep_state = 'A' and ll_req_id = 0 then
	MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$","$$HEX32$$1d043504200037043004320435044004480435043d0420004d043a0441043f043e044004420420003e04420447043504420430042000320420001e0421042104$$ENDHEX$$.~r$$HEX27$$21043e043704340430043d04380435042000370430043f0440043e044104300420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$" )
	Return -1
end if


if ls_agent_type = 'S' then
	MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$","$$HEX41$$21043e043704340430043d04380435042000370430043f0440043e0441043004200034043b044f0420003f0440043e0434043004320446043e04320420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$.")
	Return -1
end if
//SYBASE-2582
 if lnv_renins_security.check_access( 'AIS_IGNORE_CDP',  ls_error)<0 and nvl(ls_cdp_key,'')=''  and ( ls_rep_type<>  'S' and ls_agent_type<>'$$HEX7$$4404380437043b04380446043e04$$ENDHEX$$' ) then
	MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$","C$$HEX25$$3e043704340430043d04380435042000370430043f0440043e04410430042000370430043f0440043504490435043d043e04$$ENDHEX$$, $$HEX10$$3d043504420420003a043b044e04470430042000$$ENDHEX$$CDP")
	Return -1
 end if	

//SYBASE-7239 $$HEX3$$2d0426041f04$$ENDHEX$$. $$HEX43$$1004320442043e043c043004420438044704350441043a043e043504200041043e043704340430043d04380435042000370430043f0440043e0441043e04320420003d043004200032044b043f043b04300442044304$$ENDHEX$$. 2021-12-12 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.
//$$HEX19$$20043504370443043b044c044204300442044b04200041043e04370432043e043d0430042000$$ENDHEX$$03.02.2022
//$$HEX50$$1f044004380420003f0435044004350432043e04340435042000410442043004420443044104300420003e044204470435044204300420003804370420001d043e0432044b0439042000320420001f043e04340442043204350440043604340435043d04$$ENDHEX$$, $$HEX35$$3d0435043e04310445043e04340438043c043e0420003f0440043e043204350440044f0442044c0420003d0430043b0438044704380435042000330430043b043a0438042000$$ENDHEX$$"$$HEX12$$12043704300438043c043e04370430044704350442044b04$$ENDHEX$$" $$HEX22$$3d04300420003a043004400442043e0447043a04350420003f043e0441044004350434043d0438043a043004$$ENDHEX$$. 
//$$HEX16$$150441043b0438042000330430043b043a04300420003504410442044c042000$$ENDHEX$$- $$HEX33$$370430043f0440043e04410420003004320442043e043c043004420438044704350441043a04380420003d043504200041043e043704340430043504420441044f04$$ENDHEX$$. 
//$$HEX14$$150441043b0438042000330430043b043a04380420003d0435044204$$ENDHEX$$, $$HEX88$$42043e0420003004320442043e043c043004420438044704350441043a043804200041043e043704340430043504420441044f042000170430043f0440043e044104200041042000420438043f043e043c0420001104350437043d0430043b04380447043d044b0439042000380420003f0435044004350432043e0434043804420441044f0420003204200041044204300442044304410420001004320442043e044004380437043e04320430043d04$$ENDHEX$$. 
//$$HEX50$$270438044204300435043c0420003f044004380437043d0430043a04200012043704300438043c043e04370430044704510442044b0420003d04300420003a043004400442043e0447043a04350420003f043e0441044004350434043d0438043a043004$$ENDHEX$$.
SELECT ed.Multiple_Points_of_sale 
INTO :li_req_authrize
FROM dbo.ais_entity_data ed
WHERE ed.date_to is Null and ed.entity_id = :ll_entity_id		//6284
USING sqlca;
IF sqlca.sqlcode <> 0 THEN
	ls_error = sqlca.sqlerrtext
	//ls_Status_Load = ls_Status_Load + "; " + ls_error
	//sqlca.of_rollback()
	//li_Ret = 1
	MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$","C$$HEX26$$3e043704340430043d04380435042000370430043f0440043e044104300420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$, $$HEX37$$1e044804380431043a04300420003f0440043e043204350440043a04380420003f044004380437043d0430043a043004200012043704300438043c043e04370430044704510442044b04$$ENDHEX$$. ~r~n" + ls_error)
	Return -1
END IF
if li_req_authrize > 0 then
	//$$HEX31$$1f044004380437043d0430043a04200012043704300438043c043e04370430044704510442044b04200043044104420430043d043e0432043b0435043d04$$ENDHEX$$. $$HEX25$$220438043f042000370430043f0440043e0441043004200034043e043b04360435043d04200031044b0442044c0420001f04$$ENDHEX$$/$$HEX1$$1204$$ENDHEX$$)
end if

//-----------------------------------------------------------------------------------------------------------------------------
//SYBASE-1500, $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$., 01.04.2013
//-----------------------------------------------------------------------------------------------------------------------------

////SYBASE-1502, $$HEX9$$12043e0440043e043d0438043d0420001004$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$., 18.02.2013
//select		count(sale_accept)
//into		:li_returnresult
//from		ais_commission
//where	ais_commission.rep_id = :ll_head_id
//			and	ais_commission.sale_accept = 3		//$$HEX20$$41043f043e0441043e04310420003f043504400435044704380441043b0435043d0438044f042000$$ENDHEX$$"$$HEX9$$4304340435044004360430043d0438043504$$ENDHEX$$", $$HEX2$$41043c04$$ENDHEX$$. $$HEX8$$3a043e043b043e043d043a0443042000$$ENDHEX$$sale_accept $$HEX2$$32042000$$ENDHEX$$d_mid_report_detail_2008
//using 		sqlca;
//
//if (li_returnresult > 0) then		//$$HEX7$$32043e0437043204400430044204$$ENDHEX$$, $$HEX53$$350441043b0438042000320420003e044204470435044204350420003504410442044c04200034043e0433043e0432043e0440043004200041043e04200041043f043e0441043e0431043e043c0420003f043504400435044704380441043b0435043d0438044f042000$$ENDHEX$$"$$HEX9$$4304340435044004360430043d0438043504$$ENDHEX$$"
//	MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$","$$HEX47$$120420003e044204470435044204200032043a043b044e04470435043d044b04200034043e0433043e0432043e04400430042000410420004304340435044004360430043d04380435043c0420003a043e043c0438044104410438043804$$ENDHEX$$, $$HEX38$$41043e043704340430043d04380435042000370430043f0440043e044104300420003d043004200032044b043f043b0430044204430420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$!")
//	return - 1								
//end if
////SYBASE-1502, $$HEX9$$12043e0440043e043d0438043d0420001004$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$., 18.02.2013


// $$HEX26$$170430043f0440043504420420003d043004200041043e043704340430043d04380435042000370430043f0440043e0441043004$$ENDHEX$$, $$HEX40$$350441043b04380420003d04350420003d0430043904340435043d043e0420003d04380420003e0434043d043e0439042000370430043f04380441043804200041042000420438043f043e043c042000$$ENDHEX$$"$$HEX10$$1d0430044704380441043b0435043d0438043504$$ENDHEX$$"
select		count(sale_accept), sum(upd_com_sum)
into		:li_returnresult, :ld_rep_total
from		ais_commission
where	ais_commission.rep_id = :ll_head_id
			and IsNull(ais_commission.sale_accept, 0) <> 3		//$$HEX32$$41043f043e0441043e04310420003f043504400435044704380441043b0435043d0438044f0420001e0422041b041804270415041d0420003e04420420002000$$ENDHEX$$"$$HEX9$$4304340435044004360430043d0438043504$$ENDHEX$$", $$HEX2$$41043c04$$ENDHEX$$. $$HEX8$$3a043e043b043e043d043a0443042000$$ENDHEX$$sale_accept $$HEX2$$32042000$$ENDHEX$$d_mid_report_detail_2008
using 		sqlca;

//$$HEX9$$1a043e043b043e043c043804350446042000$$ENDHEX$$SYBASE-16145 03.03.2025 $$HEX49$$31043504400435043c04200037043d043004470435043d0438044f042000380437042000480430043f043a04380420003e044204470435044204300420003d043004200041043b04430447043004390420003a044d04480444043b043e0443042000$$ENDHEX$$
// SYBASE-17350  $$HEX42$$170430043f0440043e04410420003d043004200032044b043f043b0430044204430420003f043e0420003c043e044204380432043004460438043e043d043d044b043c04200030043a04420430043c0420002000$$ENDHEX$$ABogachenkov 04.09.2025  $$HEX23$$30043d0430043b043e043304380447043d043e04200034043b044f0420003a044d04480444043b043e0443042000$$ENDHEX$$= 378
if ls_cash_flow_code = '379' or ls_cash_flow_code = '378' then
	li_returnresult = 1 //$$HEX23$$4704380441043b043e0420003a043e043c0438044104410438043904200041042000420438043f043e043c042000$$ENDHEX$$"$$HEX10$$3d0430044704380441043b0435043d0438043504$$ENDHEX$$" $$HEX6$$4004300432043d043e042000$$ENDHEX$$1
	ld_rep_total = nvl(dw_list.Object.rep_sum[ll_row], 0)
end if

//if (NVL(li_returnresult , 0)) then //$$HEX7$$32043e0437043204400430044204$$ENDHEX$$, $$HEX53$$350441043b0438042000320420003e044204470435044204350420003504410442044c04200034043e0433043e0432043e0440043004200041043e04200041043f043e0441043e0431043e043c0420003f043504400435044704380441043b0435043d0438044f042000$$ENDHEX$$"$$HEX9$$4304340435044004360430043d0438043504$$ENDHEX$$"
if (NVL(li_returnresult , 0) <= 0) then	
	MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$",'$$HEX58$$120420003e044204470435044204350420003e04420441044304420441044204320443044e044204200034043e0433043e0432043e0440044b04200041043e04200041043f043e0441043e0431043e043c0420003f043504400435044704380441043b0435043d0438044f0420001a0412042000$$ENDHEX$$"$$HEX10$$1d0430044704380441043b0435043d0438043504$$ENDHEX$$", $$HEX38$$41043e043704340430043d04380435042000370430043f0440043e044104300420003d043004200032044b043f043b0430044204430420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$!')
	return - 1								
end if

// $$HEX26$$170430043f0440043504420420003d043004200041043e043704340430043d04380435042000370430043f0440043e0441043004$$ENDHEX$$, $$HEX50$$350441043b04380420003d0430043904340435043d043e04200045043e0442044f04200031044b0420003e0434043d04300420003a043e043c0438044104410438044f042000410420003f044304410442044b043c0420003f043e043b0435043c042000$$ENDHEX$$insure_kind $$HEX17$$38043b04380420003d04350420003e043f0440043504340435043b0451043d042000$$ENDHEX$$department_code.
select count(1)
into :li_count_dep_null
from 	ais_commission c
left join ais_insure_kind ik on ik.insure_kind = c.insure_kind
where c.rep_id = :ll_head_id
and ik.department_code is Null
group by ik.department_code
using 		sqlca;
if (NVL(li_count_dep_null, 0) > 0) then
	MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$",'$$HEX22$$120420003e044204470435044204350420003504410442044c0420003a043e043c0438044104410438043804$$ENDHEX$$, $$HEX41$$34043b044f0420003a043e0442043e0440044b04450420003d04350420003e043f0440043504340435043b0435043d043004200041044204300442044c044f04200031044e04340436043504420430042000$$ENDHEX$$(Cost Center), $$HEX38$$41043e043704340430043d04380435042000370430043f0440043e044104300420003d043004200032044b043f043b0430044204430420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$!')
	return - 1								
end if

//SYBASE-1500, $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$., 01.04.2013


//ld_rep_total = nvl(dw_list.Object.rep_sum[ll_row], 0)    // $$HEX15$$170430043a043e043c043c0435043d0442043004400435043d043e042000$$ENDHEX$$SYBASE-1500, $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$., 01.04.2013, $$HEX28$$410443043c043c04300420003e043f0440043504340435043b044f043504420441044f04200032042000370430043f0440043e0441043504$$ENDHEX$$
ld_payed_sum = nvl(dw_list.Object.paym_sum[ll_row], 0)

//SUPRT-6852 Gurin	31-07-2023 AIS $$HEX37$$170430043f0440043e04410420003f043e04200030043a04420430043c0420003f043e0441044004350434043d0438043a043004200041042000420438043f043e043c04200024041b04$$ENDHEX$$. 
//$$HEX85$$14043b044f0420003004330435043d0442043e04320420003804200034043b044f0420003004330435043d0442043e043204200041043e043d04410443043b044c04420430043d0442043e0432042000370430043f04400435044904300435043c04200041043e043704340430043d04380435042000370430043f0440043e044104300420003d043004200032044b043f043b04300442044304200034043b044f04200024041b042000$$ENDHEX$$($$HEX56$$420438043f0420003f043e0441044004350434043d0438043a043004200024041b04200038043b043804200018041f0420003e043f0440043504340435043b044f0435043c0420003f043e04200034043e0433043e0432043e04400443042000320420003e0442044704510442043504$$ENDHEX$$). 
//IF ls_agent_type='A' then
IF ls_agent_type='A' OR ls_agent_type='AS' then				//$$HEX27$$150441043b04380420003f043e0441044004350434043d0438043a042000320420003e04420447045104420435042000240438043704$$ENDHEX$$. $$HEX4$$3b04380446043e04$$ENDHEX$$, $$HEX14$$3d04300434043e0420003f0440043e04320435044004380442044c04$$ENDHEX$$, $$HEX29$$470442043e04200034043e0440043e0432043e0440042000320420003e044204470451044204350420001d04150420003d043004200018041f04$$ENDHEX$$, $$HEX32$$42043e043304340430042000370430043f04400435044904300435043c04200041043e043704340430043d04380435042000370430043f0440043e0441043004$$ENDHEX$$.
	ll_ag_id = dw_list.GetItemDecimal(ll_row, "ag_id")
	//agent
	if isNull(ll_ag_id) then
		MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$","$$HEX44$$120420003e044204470451044204350420001004330435043d044204300420003d043504200043043a043004370430043d04200034043e0433043e0432043e04400420003f043e0441044004350434043d0438043a043004$$ENDHEX$$, $$HEX25$$41043e0437043404300442044c042000370430043f0440043e04410420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$!")
		Return -1
	end if
	SELECT 
		IsNull(ag.individual_keeper, 'N'),
		SUBSTRING(bd.bank_account_num,1,5)	as	bank_account_num,
		isnull(bd.closed,0) as closed
	INTO 
		:ls_individual_keeper,
		:ls_bank_account_num,
		:li_closed
	FROM 
		ais_entity_basis ag
	LEFT JOIN mis.dbo.banking_detail bd ON ag.bank_id   =   bd.bank_id
	WHERE 
			ag.mis_ag_id = :ll_ag_id
	using sqlca;

	if sqlca.sqlcode < 0 then
		MessageBox("$$HEX6$$1e044804380431043a043004$$ENDHEX$$", "$$HEX41$$1e044804380431043a04300420003f044004380420003f043e043b044304470435043d0438043804200038043d0444043e0440043c04300446043804380420003e04310420003004330435043d0442043504$$ENDHEX$$~n~rCode=" + string(sqlca.sqlcode) + "~n~rText=" + sqlca.sqlerrtext)
		return -1
	END IF
	
	if sqlca.sqlcode = 0 and (isNull(ls_individual_keeper ) or ls_individual_keeper  = "N") and nvl(dw_list.GetItemDecimal(ll_row, "req_id"), 0) <= 0   then
		MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$","$$HEX10$$14043b044f0420003004330435043d0442043004$$ENDHEX$$-$$HEX16$$44043804370438044704350441043a043e0433043e0420003b04380446043004$$ENDHEX$$, $$HEX17$$3d04350420004f0432043b044f044e044904350433043e0441044f04200018041f04$$ENDHEX$$, $$HEX19$$370430043f0440043e04410420003d043504200041043e043704340430043504420441044f04$$ENDHEX$$")
		Return -1
	end if
	
	IF li_closed>0 THEN
		MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$","$$HEX18$$200435043a043204380437043804420420003d04350430043a0442043804320435043d04$$ENDHEX$$. $$HEX21$$21043e044504400430043d0435043d043804350420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$.~r~n$$HEX26$$12044b04310435044004380442043504200034044004430433043e043904200030043a044204380432043d044b04390420002004$$ENDHEX$$/$$HEX4$$2104470451044204$$ENDHEX$$.")
		Return -1	
	END IF
	
	if lnv_renins_security.check_access( 'AIS_REQUEST_ADMIN',  ls_error)<0 Then 
		//$$HEX27$$1f043e043b044c0437043e0432043004420435043b043804200031043504370420003f043004400430043c0435044204400430042000$$ENDHEX$$'AIS_REQUEST_ADMIN' $$HEX38$$3d04350420003c043e04330443044204200041043e043704340430043204300442044c042000370430043f0440043e0441044b0420003d043004200041044704350442043004200024041b04$$ENDHEX$$.
		IF (ls_bank_account_num='40817') AND nvl(dw_list.GetItemDecimal(ll_row, "req_id"), 0) <= 0 THEN
			MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$","$$HEX10$$14043b044f0420003004330435043d0442043004$$ENDHEX$$-$$HEX16$$44043804370438044704350441043a043e0433043e0420003b04380446043004$$ENDHEX$$, $$HEX19$$370430043f0440043e04410420003d043504200041043e043704340430043504420441044f04$$ENDHEX$$")
			Return -1
		END IF 
	
		IF (	ls_bank_account_num='40803' OR &
				ls_bank_account_num='40806' OR &
				ls_bank_account_num='40809' OR &
				ls_bank_account_num='40812' OR &
				ls_bank_account_num='40813' OR &
				ls_bank_account_num='40814' OR &
				ls_bank_account_num='40815' OR &
				ls_bank_account_num='40820') AND nvl(dw_list.GetItemDecimal(ll_row, "req_id"), 0) <= 0 THEN
			MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$","$$HEX10$$14043b044f0420003004330435043d0442043004$$ENDHEX$$-$$HEX28$$44043804370438044704350441043a043e0433043e0420003b0438044604300420003d0435044004350437043804340435043d0442043004$$ENDHEX$$, $$HEX19$$370430043f0440043e04410420003d043504200041043e043704340430043504420441044f04$$ENDHEX$$")
			Return -1
		END IF 
	END IF
end if

// SYBASE-17350  $$HEX42$$170430043f0440043e04410420003d043004200032044b043f043b0430044204430420003f043e0420003c043e044204380432043004460438043e043d043d044b043c04200030043a04420430043c0420002000$$ENDHEX$$ABogachenkov 04.09.2025  $$HEX16$$14043e0431043004320438043b0420003a044d04480444043b043e0443042000$$ENDHEX$$= 378
if ls_cash_flow_code = '379' or ls_cash_flow_code = '378' then
	select rep_sum into :ld_rep_total from ais_report where rep_id = :ll_head_id;
end if

//OPEN_REQUEST:
dw_list.inv_parmlinkage.of_setdetailwindow("w_ais_request_card","s")

dw_list.inv_parmlinkage.of_setselectwindow( "w_ais_request_select", "w" )		//$$HEX21$$1e043a043d043e04200041043f04380441043e043a0430042000370430043f0440043e0441043e043204$$ENDHEX$$, $$HEX24$$430436043504200041043e043704340430043d043d044b044504200034043b044f0420003e0442044704510442043004$$ENDHEX$$.
dw_list.inv_parmlinkage.of_setparmvalue("return_req_id",-1)
dw_list.inv_parmlinkage.of_setparmvalue("rep_sum", ld_rep_total )
dw_list.inv_parmlinkage.of_setparmvalue("payed_sum", ld_payed_sum)
dw_list.inv_parmlinkage.of_openselectwindow()

//$$HEX69$$18043704200041043f04380441043a0430042000370430043f0440043e0441043e04320420003f043e0420003e0442044704510442044304200032044b04310438044004300435043c0420003e04340438043d04200038043b04380420003f044b04420430043504380441044f04200041043e0437043404300442044c0420003d043e0432044b043904$$ENDHEX$$.	
IF dw_list.inv_parmlinkage.of_getparmvalue("return_req_id",la_value) = 1 THEN
	ll_req_id = Long(la_value)
	IF nvl(ll_req_id, 0) > 0 THEN		//$$HEX30$$150441043b0438042000370430043f0440043e04410420003f043e0420003e0442044704510442044304200043043604350420003504410442044c04$$ENDHEX$$, $$HEX11$$3e0442043a0440043e0435043c042000350433043e04$$ENDHEX$$.
		dw_list.inv_parmlinkage.of_setparmvalue("req_id",ll_req_id)
		dw_list.Post Event pfc_editrow()
	ELSEIF nvl(ll_req_id, 0) = -1 THEN		//$$HEX26$$150441043b0438042000370430043f0440043e044104300420003f043e0420003e044204470451044204430420003d0435044204$$ENDHEX$$, $$HEX14$$41043e04370434043004340438043c0420003d043e0432044b043904$$ENDHEX$$.
		SetNull(ll_req_id)
		dw_list.inv_parmlinkage.of_setparmvalue("req_id",ll_req_id)
		dw_list.Post Event pfc_addrow()		
	END IF
END IF

//
//if ld_rep_total <= ld_payed_sum then
//	dw_list.Post Event pfc_editrow()
//elseif ld_payed_sum > 0 then
//	if 2 = MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX29$$1e0442043a0440044b0442044c042000410443044904350441044204320443044e044904380439042000400435043a0432043504410442042000$$ENDHEX$$- YES.~r$$HEX43$$21043e0437043404300442044c0420003d043e0432044b0439042000400435043a04320435044104420420003d04300420003d04350434043e044104420430044e04490443044e042000410443043c043c0443042000$$ENDHEX$$- NO.", Question!, YesNo!) then
//		dw_list.Post Event pfc_addrow()		
//	else
//		dw_list.Post Event pfc_editrow()
//	end if
//elseif nvl(dw_list.GetItemDecimal(ll_row, "req_id"), 0) > 0  then
//		dw_list.Post Event pfc_editrow()
//else
//	dw_list.Post Event pfc_addrow()
//end if



end event

event constructor;call super::constructor;this.idw_parent = dw_list
end event

type cb_view from u_cb_edit within u_report_list
integer x = 32
integer y = 1840
integer width = 402
integer height = 116
integer taborder = 80
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "     $$HEX7$$1e0442043a0440044b0442044c04$$ENDHEX$$"
end type

event clicked;dw_list.inv_parmlinkage.of_setdetailwindow("w_middleman_report_card","s")
return super::event clicked()

end event

event constructor;call super::constructor;this.idw_parent = dw_list
end event

type dw_list from u_dw within u_report_list
event ue_show_cb_agr ( long arow )
event type integer ue_change_rep_state ( string as_rep_com_type,  string as_current_rep_state,  string as_new_rep_state )
integer x = 50
integer y = 796
integer width = 4928
integer height = 1032
integer taborder = 90
string dataobject = "d_report_list_m"
boolean hscrollbar = true
boolean ib_save_layout = true
end type

event ue_show_cb_agr(long arow);// SYBASE-17221  $$HEX29$$14043e044004300431043e0442043a043004200038043d044204350440044404350439044104300420003e0442044704350442043e0432042000$$ENDHEX$$($$HEX18$$3c043e044204380432043004460438043e043d043d044b043504200030043a0442044b04$$ENDHEX$$) ABogachenkov 24.07.2025
if arow <= 0 then arow = this.getRow ()

if arow > 0 and arow <= this.rowCount () then
	cb_show_agr.visible = (pos ('MQY', this.object.rep_com_type[arow]) > 0)
else
	cb_show_agr.visible = false
end if
p_9.visible = cb_show_agr.visible

end event

event type integer ue_change_rep_state(string as_rep_com_type, string as_current_rep_state, string as_new_rep_state);long ll_selectedrows[] 
long ll_row, ll_idx
dec ld_rep_id
int li_sign_elec = 0
string ls_current_rep_state
string ls_new_rep_state
int li_ret = 0
boolean lb_custom_start
string ls_action
long ll_Rows_OK = 0, ll_Rows_bad = 0
string ls_rep_com_type

If this.rowcount() < 1 Then Return li_ret

ls_action = ddlb_action.text
If MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", '$$HEX43$$12044b0420003404350439044104420432043804420435043b044c043d043e04200045043e044204380442043504200032044b043f043e043b043d04380442044c042000340435043904410442043204380435042000$$ENDHEX$$"' + Upper(ls_action) + '"', Question!, YesNo!) <> 1 then return 0

this.SetRedraw(false)

choose case as_rep_com_type
	case 'R' // $$HEX15$$10043a04420420004004300437043d043e0433043b043004410438043904$$ENDHEX$$
		If as_current_rep_state = 'N' /*$$HEX5$$1d043e0432044b043904$$ENDHEX$$*/ and as_new_rep_state = 'D' /*$$HEX8$$1f043e0434043f043804410430043d04$$ENDHEX$$*/Then
			ls_new_rep_state = as_new_rep_state
		Else	
			Return li_ret
		End If	
	case else
		Return li_ret
end choose

//
lb_custom_start = gnv_app.ib_custom_start

//
this.inv_rowselect.of_selectedcount(ref ll_selectedrows) 
//$$HEX39$$150441043b04380420004104420440043e043a043004200020003d043504200032044b043104400430043d04300420003104350440043504420441044f042000420435043a044304490430044f04$$ENDHEX$$
If UpperBound(ll_selectedrows) = 0 Then ll_selectedrows[1] = this.GetRow()

FOR ll_idx = 1 TO UpperBound(ll_selectedrows)
	 ll_row = ll_selectedrows[ll_idx]
	 ld_rep_id = dec(this.object.rep_id[ll_row])
	 ls_rep_com_type = string(this.object.rep_com_type[ll_row])
	 //$$HEX20$$1f0440043e043204350440043a04300420003d0430042000420438043f04200010043a0442043004$$ENDHEX$$
	 If ls_rep_com_type <> as_rep_com_type Then
		this.object.oper_info[ll_row] = '$$HEX40$$220438043f0420003e044204470435044204300420003d04350420004f0432043b044f043504420441044f04200010043a0442043e043c0420004004300437043d043e0433043b043004410438043904$$ENDHEX$$;' + this.object.oper_info[ll_row]
		this.selectrow(ll_row, false)
		ll_Rows_bad++
	 	CONTINUE
	 End If
	 li_sign_elec = int(this.object.sign_elec[ll_row])
	 //$$HEX25$$1f0440043e043204350440043a04300420003d0430042000310443043c04300436043d044b043904200030043a0442042000$$ENDHEX$$sign_elec = 0
	 If li_sign_elec <> 0 Then
		this.object.oper_info[ll_row] = '$$HEX15$$10043a04420420003d0435042000310443043c04300436043d044b043904$$ENDHEX$$;' + this.object.oper_info[ll_row]
		this.selectrow(ll_row, false)
		ll_Rows_bad++
	 	CONTINUE
	 End If
	 ls_current_rep_state = string(this.object.rep_state[ll_row])
	 //$$HEX32$$1f0440043e043204350440043a04300420003d043004200030043a044204200032042000410442043004420443044104350420003d043e0432044b0439042000$$ENDHEX$$rep_state = 'N'
	 If ls_current_rep_state <> as_current_rep_state Then
		this.object.oper_info[ll_row] = '$$HEX22$$10043a04420420003d043504200032042000410442043004420443044104350420001d043e0432044b043904$$ENDHEX$$;' + this.object.oper_info[ll_row]
		this.selectrow(ll_row, false)
		ll_Rows_bad++
	 	CONTINUE
	 End If

//$$HEX17$$180437043c0435043d0435043d043804350420004104420430044204430441043004$$ENDHEX$$
update ais_report set rep_state = :ls_new_rep_state where rep_id = :ld_rep_id;
If sqlca.sqlcode = 0 Then 
	sqlca.of_commit()
	this.object.rep_state[ll_row] = ls_new_rep_state
	this.object.oper_info[ll_row] = '$$HEX23$$210442043004420443044104200030043a04420430042000380437043c0435043d0435043d0420003d0430042000$$ENDHEX$$' + this.Describe("Evaluate('LookUpDisplay(rep_state)', " + String(ll_row) + ")") + '; ' + this.object.oper_info[ll_row]
	li_ret = 0
	ll_Rows_OK++
	this.selectrow(ll_row, false)
Else	
	this.object.oper_info[ll_row] = '$$HEX30$$1e044804380431043a0430042000380437043c0435043d0435043d0438044f0420004104420430044204430441043004200030043a04420430042000$$ENDHEX$$' + sqlca.sqlerrtext + '; ' + this.object.oper_info[ll_row]
	sqlca.of_rollback()
	li_ret = -1
	ll_Rows_bad++
	this.selectrow(ll_row, false)
	CONTINUE
End If	

NEXT	

this.ResetUpdate()

this.SetRedraw(true)

If lb_custom_start = false Then 
		MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$.", "$$HEX9$$140435043904410442043204380435042000$$ENDHEX$$'" + ls_action + "' $$HEX9$$37043004320435044004480435043d043e04$$ENDHEX$$!~r~n" + &
													"~r~n$$HEX28$$10043a0442043e04320420003e0431044004300431043e04420430043d043e042000430441043f04350448043d043e042000200020002000$$ENDHEX$$= " + string(ll_Rows_OK) + &
													"~r~n$$HEX28$$10043a0442043e04320420003e0431044004300431043e04420430043d043e042000410420003e044804380431043a043e04390420002000$$ENDHEX$$= " + string(ll_Rows_bad))
		Else
																
			inv_log.uf_writelog	(string(datetime(Today()),'dd-mm-yy hh:mm:ss') + ' ' + "$$HEX9$$140435043904410442043204380435042000$$ENDHEX$$'" + ls_action + "' $$HEX9$$37043004320435044004480435043d043e04$$ENDHEX$$!~r~n" + &
													"~r~n$$HEX28$$10043a0442043e04320420003e0431044004300431043e04420430043d043e042000430441043f04350448043d043e042000200020002000$$ENDHEX$$= " + string(ll_Rows_OK) + &
													"~r~n$$HEX28$$10043a0442043e04320420003e0431044004300431043e04420430043d043e042000410420003e044804380431043a043e04390420002000$$ENDHEX$$= " + string(ll_Rows_bad)	)						
		End If




Return li_ret




end event

event ue_rmb_action ( integer ai_rmb_action );
long	ll_row, ll_rep_id
decimal{0} ldec_reestr_id
string	ls_param
window lw_oss, lw_parent

choose case ai_rmb_action
	case  1 
	ll_row = this.GetRow()
	if ll_row > 0 then ll_rep_id = this.GetItemDecimal(ll_row, "rep_id")
	this.SetSort("agent_type A,com_pay_type_id A,dep_full_name A,middleman_name A,create_date A")
	this.Sort()
	
	if ll_row > 0 then
		ll_row = this.Find("rep_id = " + string(ll_rep_id), 1, this.Rowcount())
		if ll_row > 0 then this.ScrollToRow(ll_row)
	end if
	
case 2 
	ll_row = this.GetRow()
	if ll_row > 0 then 
		ll_rep_id = this.GetItemDecimal(ll_row, "rep_id")
		ls_param = string(ll_rep_id, "0000000000") + "REPORT"
		this.of_getparentwindow(lw_parent)
		OpenWithParm(lw_oss, ls_param, "w_oss_export", lw_parent)
		
	end if
	
case 3 
	ll_row = this.GetRow()
	if ll_row > 0 then 
		ll_rep_id = this.GetItemDecimal(ll_row, "rep_id")
		OpenWithParm(lw_oss, ll_rep_id, "w_manager_com_check")
	end if
	
case 4
	//MessageBox('','')
		ll_row = this.GetRow()
	if ll_row > 0 then 
		ldec_reestr_id = nvl(this.GetItemDecimal(ll_row, "reestr_id"),0)
		
		this.inv_parmlinkage.of_setdetailwindow("w_report_reestr_card","s")
		this.inv_parmlinkage.of_opendetailwindow( )
		this.inv_parmlinkage.of_setdetailwindow("w_middleman_report_card","s")
	end if
	
case 5 
	ll_row = this.GetRow()
	if ll_row > 0 then 
		ll_rep_id = this.GetItemDecimal(ll_row, "rep_id")
		this.of_getparentwindow(lw_parent)
		OpenWithParm(lw_oss, ll_rep_id, "w_send_history", lw_parent)
	end if

end choose


end event

event buttonclicked;call super::buttonclicked;
if row <= 0 then return 0

if dwo.name= 'b_men' then
	
	this.inv_parmlinkage.of_setparmvalue("rep_id", this.GetItemDecimal(row, "rep_id"))
	this.inv_parmlinkage.of_setdetailwindow("w_manager_list_rep","s")
	this.post event pfc_editrow()

end if

return 0
end event

event clicked;call super::clicked;
long	ll_row
decimal{0} rep_id
ulong	ll_wnd
long	ll_null, ll_res

if row <= 0 then return 0

if dwo.name= 'b_men' then
	rep_id = this.GetItemDecimal(row, "rep_id")
	
	this.inv_parmlinkage.of_setparmvalue("rep_id", rep_id)
	this.inv_parmlinkage.of_setdetailwindow("w_manager_list_rep","s")
	
	this.post event pfc_editrow()
	
end if

return 0
end event

event constructor;call super::constructor;of_setparmlinkage( true )
inv_parmlinkage.of_setlinkagetype( "list" )

of_setrowmanager( true )

this.of_SetSort(TRUE)
inv_sort.of_SetColumnHeader(TRUE)

this.of_SetRowSelect(TRUE)
inv_rowselect.of_SetStyle(2)


// Retrieve arguments

//1  @dep_id = -1,
//2  @entity_id = -1,
//3  @system = '%',             -- $$HEX27$$41043f04380441043e043a042000410438044104420435043c042000470435044004350437042000370430043f044f04420443044e04$$ENDHEX$$
//4  @date_from = '2020-02-20',
//5  @date_to = '2020-02-20',
//6  @rep_com_type = '%',    --'A0',      -- $$HEX18$$41043f04380441043e043a042000420438043f043e043204200030043a0442043e043204$$ENDHEX$$-$$HEX22$$3e0442044704350442043e0432042000470435044004350437042000370430043f044f04420443044e042000$$ENDHEX$$%
//7  @our_subj_id = -1,
//8  @rep_number = '%',
//9  @rep_state = '%',          -- $$HEX21$$41043f04380441043e043a0420004104420430044204430441043e043204200030043a0442043e043204$$ENDHEX$$-$$HEX21$$3e0442044704350442043e0432042000470435044004350437042000370430043f044f04420443044e04$$ENDHEX$$
//10 @b2b = -1,
//11 @com_pay_type_id = -1,
//12 @reestr_flag = -1,
//13 @dep_ex = 0,
//14 @req_flag = -1,
//15 @act_number = '%',
//16 @recep_name ='%',         -- $$HEX7$$41043f04380441043e043a042000$$ENDHEX$$8-$$HEX2$$3c043804$$ENDHEX$$-$$HEX30$$37043d04300447043d044b04450420003a043e0434043e04320420001a041f042000470435044004350437042000370430043f044f04420443044e04$$ENDHEX$$
//17 @not_send = -1, --0,
//18 @com_calc_type_id = -1,            -- $$HEX22$$41043f043e0441043e04310420003f043504400435044704380441043b0435043d0438044f0420001a041204$$ENDHEX$$. $$HEX8$$17043d043004470435043d0438043504$$ENDHEX$$: -1 - $$HEX5$$3b044e0431043e043904$$ENDHEX$$, 0 - $$HEX10$$3d0430044704380441043b0435043d0438043504$$ENDHEX$$, 3 - $$HEX9$$4304340435044004360430043d0438043504$$ENDHEX$$
//19 @mid_type = '%',            -- $$HEX14$$420438043f0420003f043e0441044004350434043d0438043a043004$$ENDHEX$$: '%' - $$HEX5$$3b044e0431043e043904$$ENDHEX$$, 'P' - $$HEX2$$24041b04$$ENDHEX$$, 'Y' - $$HEX5$$1f0411041e042e041b04$$ENDHEX$$, 'C' - $$HEX2$$2e041b04$$ENDHEX$$
//20 @cdp_flag = -1,                    -- $$HEX16$$3f044004380437043d0430043a0420003d0430043b043804470438044f042000$$ENDHEX$$CDP-key: -1 - $$HEX3$$320441043504$$ENDHEX$$, 0 - $$HEX4$$3d04350442042000$$ENDHEX$$CDP, 1 - $$HEX5$$3504410442044c042000$$ENDHEX$$CDP, 2 - $$HEX26$$380441043a04300442044c04200042043e043b044c043a043e0420003f043e04200037043d043004470435043d0438044e042000$$ENDHEX$$@cdp
//21 @cdp = '%',                -- $$HEX9$$37043d043004470435043d04380435042000$$ENDHEX$$CDP
//22 @manager_name = '%',
//23 @agent_recep_name ='%',   -- $$HEX7$$41043f04380441043e043a042000$$ENDHEX$$8-$$HEX2$$3c043804$$ENDHEX$$-$$HEX43$$37043d04300447043d044b04450420003a043e0434043e04320420001a041f0420003f043e0441044004350434043d0438043a0430042000470435044004350437042000370430043f044f04420443044e0420002000$$ENDHEX$$
//24 @ag_state = '%',           -- $$HEX50$$41043f04380441043e043a0420004104420430044204430441043e043204200034043e0433043e0432043e0440043e04320420003f043e0441044004350434043d0438043a0430042000470435044004350437042000370430043f044f04420443044e04$$ENDHEX$$
//25 @paymodgrp_id = '%',       -- $$HEX47$$41043f04380441043e043a0420003204380434043e0432042000370430043f0440043e0441043e04320420003d043004200032044b043f043b043004420443042000470435044004350437042000370430043f044f04420443044e043104$$ENDHEX$$
//26 @flag_not_actual = '%',     -- $$HEX17$$41044204300442044304410420003f043e0441044004350434043d0438043a043004$$ENDHEX$$: '%' - $$HEX5$$3b044e0431043e043904$$ENDHEX$$, 'N' - $$HEX11$$34043504390441044204320443044e04490438043904$$ENDHEX$$, 'Y' - $$HEX14$$3d043504200034043504390441044204320443044e04490438043904$$ENDHEX$$
//27 @reestr_name = '%',     -- $$HEX29$$1d04300438043c0435043d043e04320430043d043804350420004004350435044104420440043004200034043b044f0420002404230420002000$$ENDHEX$$-- SYBASE-4010
//28 @sign_elec = -1                    -- $$HEX48$$3f044004380437043d0430043a04200032043e0437043c043e0436043d043e0441044204380420004d043b0435043a04420440043e043d043d043e0433043e0420003f043e0434043f043804410430043d0438044f04200010043a0442043004$$ENDHEX$$: -1 - $$HEX3$$320441043504$$ENDHEX$$, 0 - $$HEX6$$3d043504420420002d041f04$$ENDHEX$$, 1 - $$HEX7$$3504410442044c0420002d041f04$$ENDHEX$$
//29 @rep_id_yes numeric(10, 0) = -1		--$$HEX21$$34043b044f0420003f043e04380441043a04300420003e044204470451044204300420003f043e042000$$ENDHEX$$rep_id
//30 @filial_list varchar(1024) ='-1'         -- $$HEX7$$41043f04380441043e043a042000$$ENDHEX$$id $$HEX24$$440438043b04380430043b043e0432042000470435044004350437042000370430043f044f04420443044e0420002000$$ENDHEX$$

//this.inv_parmlinkage.of_setparm("com_type","A","retrieve") // SYBASE-3906 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 10.01.2017 $$HEX8$$1d04350420003d044304360435043d04$$ENDHEX$$
this.inv_parmlinkage.of_setparm("dep_id", -1,"retrieve")
this.inv_parmlinkage.of_setparm("entity_id",-1,"retrieve")
//this.inv_parmlinkage.of_setparm("period_id",-1,"retrieve")		// SYBASE-3906 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 10.01.2017 $$HEX8$$1d04350420003d044304360435043d04$$ENDHEX$$
this.inv_parmlinkage.of_setparm("syst_name","%","retrieve")  // SYBASE-3906 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 10.01.2017 $$HEX5$$11044b043b043e042000$$ENDHEX$$system
this.inv_parmlinkage.of_setparm("date_from", Datetime(Today()),"retrieve")
this.inv_parmlinkage.of_setparm("date_to", Datetime(Today()),"retrieve")
//this.inv_parmlinkage.of_setparm("exclude_system", 0,"retrieve")// SYBASE-3906 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 10.01.2017 $$HEX8$$1d04350420003d044304360435043d04$$ENDHEX$$
this.inv_parmlinkage.of_setparm("rep_com_type", "%","retrieve")
this.inv_parmlinkage.of_setparm("our_subj_id", gd_our_subj_id,"retrieve")
this.inv_parmlinkage.of_setparm("rep_number", "%","retrieve")
this.inv_parmlinkage.of_setparm("rep_state", "%","retrieve")
this.inv_parmlinkage.of_setparm("b2b", -1,"retrieve")
this.inv_parmlinkage.of_setparm("com_pay_type_id", -1,"retrieve")
this.inv_parmlinkage.of_setparm("reestr_flag", -1,"retrieve")
this.inv_parmlinkage.of_setparm("dep_ex",0,"retrieve")
this.inv_parmlinkage.of_setparm("request_flag",0,"retrieve")
this.inv_parmlinkage.of_setparm("act_number", "%","retrieve")
 //$$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 19.01.2012 $$HEX1$$3304$$ENDHEX$$. Sybase-712 $$HEX12$$1a0430043d0430043b0420003f0440043e04340430043604$$ENDHEX$$
this.inv_parmlinkage.of_setparm("recep_name","%","retrieve")
//Sybase-3007 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 17.09.2015 $$HEX1$$3304$$ENDHEX$$.
//this.inv_parmlinkage.of_setparm("req_id",-1,"dw")
this.inv_parmlinkage.of_setparm("department_code","%","dw")
//this.inv_parmlinkage.of_setparm("cash_flow_code","%","dw")
//$$HEX21$$1e04470435043d044c0420003204300436043d044b04390420003f043004400430043c04350442044004$$ENDHEX$$, $$HEX36$$3f043e0420003d0435043c04430420003e0442043a0440044b04320430044e04420441044f0420003a043004400442043e0447043a04380420003e0442044704510442043e043204$$ENDHEX$$, $$HEX28$$370430043f0440043e0441043e04320420003d043004200032044b043f043b043004420443042000380420003f0440043e04470435043504$$ENDHEX$$.
//this.inv_parmlinkage.of_setparm("rep_id",-1,"dw,find")		//$$HEX6$$1e043f04460438044f042000$$ENDHEX$$find $$HEX11$$3d04350420004004300431043e044204300435044204$$ENDHEX$$. $$HEX18$$1504510420003d04300434043e0420003f0438044104300442044c042000420430043a04$$ENDHEX$$: this.inv_parmlinkage.of_setlinkage("slave_name3", " master_name3", "find")
this.inv_parmlinkage.of_setparm("rep_id",-1,"dw,find")

this.inv_parmlinkage.of_setparm("reestr_id",-1,"dw")

this.inv_parmlinkage.of_setparm("not_send",0,"retrieve")
// SYBASE-3175 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 27.11.2015 $$HEX20$$21043f043e0441043e04310420003d0430044704380441043b0435043d0438044f0420001a041204$$ENDHEX$$, CDP$$HEX16$$2e042000420438043f0420003f043e0441044004350434043d0438043a043004$$ENDHEX$$
this.inv_parmlinkage.of_setparm("com_calc_type_id",-1,"retrieve")
this.inv_parmlinkage.of_setparm("mid_type", '%',"retrieve")
this.inv_parmlinkage.of_setparm("cdp_flag",-1,"retrieve")
this.inv_parmlinkage.of_setparm("cdp",'%',"retrieve")
//this.inv_parmlinkage.of_setparm("recep_id",-1,"retrieve") 						// SYBASE-3906 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 10.01.2017 $$HEX8$$1d04350420003d044304360435043d04$$ENDHEX$$
this.inv_parmlinkage.of_setparm("manager_name",'%',"retrieve")

// SYBASE-3906 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 10.01.2017 $$HEX13$$1d043e0432044b0435042000430441043b043e04320438044f04$$ENDHEX$$
this.inv_parmlinkage.of_setparm("agent_recep_name", "%","retrieve")
this.inv_parmlinkage.of_setparm("ag_state", "%","retrieve")
this.inv_parmlinkage.of_setparm("paymodgrp_id", "%","retrieve")
this.inv_parmlinkage.of_setparm("flag_not_actual", "%","retrieve")

// SYBASE-4010 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 27.03.2017  $$HEX27$$1d04300438043c0435043d043e04320430043d043804350420004004350435044104420440043004200034043b044f04200024042304$$ENDHEX$$
this.inv_parmlinkage.of_setparm("reestr_name", "%","retrieve")

// SYBASE-6055 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2020-03-02 $$HEX8$$10043a0442042000410420002d041f04$$ENDHEX$$. 
this.inv_parmlinkage.of_setparm("sign_elec", -1,"retrieve")
//2020-08-20 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.  $$HEX29$$1f044004380448043b043e0441044c04200034043e04310430043204380442044c0420003d043e0432043e04350420003f043e043b0435042000$$ENDHEX$$rep_id_yes $$HEX20$$47043804410442043e04200034043b044f0420003f043e04380441043a04300420003f043e042000$$ENDHEX$$rep_id. 
//$$HEX19$$150441043b0438042000340435043b04300442044c0420004d0442043e0420003f043e042000$$ENDHEX$$rep_id, $$HEX79$$42043e04200032042000370430043f0440043e0441043004450420003d043004200032044b043f043b0430044204430420003f043e0441043b0435042000400435044204400438043204300420003f0440043e043f043004340430044e044204200034044004430433043804350420003e0442044704510442044b0420003f043e0441043b043504200041043e044504400430043d0435043d0438044f04$$ENDHEX$$/$$HEX16$$41043e043704340430043d0438044f042000370430043f0440043e0441043004$$ENDHEX$$.
this.inv_parmlinkage.of_setparm("rep_id_yes",-1,"retrieve")

//$$HEX16$$14043e0431043004320438043c0420003f043004400430043c04350442044004$$ENDHEX$$
//this.inv_parmlinkage.of_setparm("is_our_subj_all", is_id_filial,"retrieve")
//SYBASE-7453 $$HEX3$$100418042104$$ENDHEX$$. $$HEX3$$2d0426041f04$$ENDHEX$$. $$HEX23$$14043e043f043e043b043d0435043d043804350420003f043e04200040043504350441044204400430043c042000$$ENDHEX$$+ $$HEX8$$1f0440043e043204350440043a043804$$ENDHEX$$. 2021-09-27 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX45$$2304310438044004300435043c04200032043d04350448043d044e044e0420003204400435043c0435043d043d0443044e0420004204300431043b0438044604430420003f043e042000440438043b04380430043b0430043c04$$ENDHEX$$.
this.inv_parmlinkage.of_setparm("filial_list",'-1',"retrieve")

this.inv_parmlinkage.of_setparm("login",'%',"retrieve")
this.inv_parmlinkage.of_setparm("generate_date_from", Datetime(Today()),"retrieve")
this.inv_parmlinkage.of_setparm("generate_date_to", Datetime(Today()),"retrieve")

//28.02.2025. SYBASE-16145. $$HEX8$$1a043e043b043e043c04380435044604$$ENDHEX$$, $$HEX15$$34043e0431043004320438043b042000440438043b044c04420440042000$$ENDHEX$$cash_flow_code
this.inv_parmlinkage.of_setparm("cash_flow_code",'-1',"retrieve")
//16.09.2025  SYBASE-17782. $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$., $$HEX15$$34043e0431043004320438043b042000440438043b044c04420440042000$$ENDHEX$$cash_flow_code
this.inv_parmlinkage.of_setparm("boss_state",99,"retrieve")
//07.05.2026 - $$HEX1$$1404$$ENDHEX$$. $$HEX1$$1204$$ENDHEX$$. $$HEX8$$1a043e043b043e043c04380435044604$$ENDHEX$$. $$HEX15$$14043e0431043004320438043b042000440438043b044c04420440042000$$ENDHEX$$"$$HEX9$$420438043f04200041044704350442043004$$ENDHEX$$" (SYBASE-18597)
this.inv_parmlinkage.of_setparm("bill_type_filter_id",1,"retrieve")
//
this.inv_parmlinkage.of_setparm("not_fill_ag_id",1,"retrieve")

//2020-12-09 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX20$$1f0440043e043104430435043c04200034043e04310430043204380442044c0420004d0442043e04$$ENDHEX$$, 
//$$HEX60$$470442043e0431044b0420003a044304400441043e04400420003f043e0441043b0435042000400435044204400438043204300420003f043e0437043804460438043e043d04380440043e04320430043b0441044f0420003d04300420003d04430436043d0443044e0420004104420440043e043a044304$$ENDHEX$$, $$HEX14$$300420003d04350420003d04300420003f0435044004320443044e04$$ENDHEX$$.
this.inv_parmlinkage.of_setlinkage("rep_id", "rep_id", "dw,find")

this.inv_parmlinkage.of_setdetailwindow("w_middleman_report_card","s")


inv_parmlinkage.of_setretrieveforreselect(TRUE)
//SYBASE-13904
int ll_res
ll_res = 1		//$$HEX20$$1f043e04200043043c043e043b04470430043d0438044e042000410442043004320438043c042000$$ENDHEX$$1 - $$HEX9$$40043004370440043504480435043d043e04$$ENDHEX$$.
//ll_ret = sqlca.usp_check_user_special_right("Error_cdp")	//$$HEX47$$150441043b0438042000430420003f043e043b044c0437043e0432043004420435043b044f04200043044104420430043d043e0432043b0435043d042000370430043f0440043504420420003d0430042000400435044104430440044104$$ENDHEX$$, $$HEX21$$3f0440043e0446043504340443044004300420003204350440043d045104420420003d043e043b044c04$$ENDHEX$$.
ll_res = sqlca.usp_check_user_special_right("cdp")	//$$HEX47$$150441043b0438042000430420003f043e043b044c0437043e0432043004420435043b044f04200043044104420430043d043e0432043b0435043d042000370430043f0440043504420420003d0430042000400435044104430440044104$$ENDHEX$$, $$HEX21$$3f0440043e0446043504340443044004300420003204350440043d045104420420003d043e043b044c04$$ENDHEX$$.

if ll_res = 0 then
	this.Object.cdp_key.Visible = false
	this.Object.cdp_key_t.Visible = false
end if


//
//this.ib_save_layout = TRUE
//this.of_read_layout()
end event

event pfc_selectall;return this.SelectRow(0, TRUE)
end event

event pfc_prermbmenu;call super::pfc_prermbmenu;long crow

am_dw.m_table.m_selectall.enabled = TRUE
am_dw.m_table.m_addrow.enabled = false
am_dw.m_table.m_delete.enabled = false

am_dw.m_table.m_useraction1.Text = "$$HEX26$$1e04420441043e0440044204380440043e043204300442044c0420003f043e04200043043c043e043b04470430043d0438044e04$$ENDHEX$$"
am_dw.m_table.m_useraction1.visible = TRUE
am_dw.m_table.m_useraction1.enabled = TRUE


if (gnv_app.ib_admin_role   or  gnv_app.ib_operator_role ) then
	am_dw.m_table.m_useraction2.Text = "OSS $$HEX6$$410442043004420443044104$$ENDHEX$$"
	am_dw.m_table.m_useraction2.visible = TRUE
	am_dw.m_table.m_useraction2.enabled = TRUE
end if

am_dw.m_table.m_useraction3.Text = "$$HEX21$$1c043e044204380432043004460438044f0420003c0435043d04350434043604350440043e0432042000$$ENDHEX$$($$HEX8$$3f0440043e043204350440043a043004$$ENDHEX$$)"
am_dw.m_table.m_useraction3.visible = TRUE
am_dw.m_table.m_useraction3.enabled = TRUE

if (gnv_app.ib_admin_role   or  gnv_app.ib_form_report ) then
	am_dw.m_table.m_useraction4.Text = "$$HEX21$$1e0442043a0440044b0442044c042000400435043504410442044004200034043b044f04200024042304$$ENDHEX$$"
	am_dw.m_table.m_useraction4.visible = TRUE
	am_dw.m_table.m_useraction4.enabled = TRUE
end if

//PolusVl 06.05.2016 Sybase-3231
am_dw.m_table.m_useraction5.Text = "$$HEX18$$1e044804380431043a04380420003804200020003e0442043f044004300432043a043804$$ENDHEX$$"
am_dw.m_table.m_useraction5.visible = TRUE
am_dw.m_table.m_useraction5.enabled = TRUE


end event

event ue_return;call super::ue_return;long ll_row
decimal{0}	ld_rep_id
any	la_return_type
datastore	lds_return
	
ll_row = GetSelectedRow(0)
if ll_row < 1 then ll_row = getrow()
IF ll_row < 1 THEN RETURN 1

IF this.inv_parmlinkage.inv_masterlinkage.of_setparmvalue("rep_id", this.GetItemDecimal(ll_row, "rep_id")) <> 1 THEN RETURN -1
IF this.inv_parmlinkage.inv_masterlinkage.of_setparmvalue("rep_number", this.GetItemString(ll_row, "rep_number")) <> 1 THEN RETURN -1

lds_return = create datastore
lds_return.DataObject = dw_list.DataObject

DO WHILE (ll_row > 0)
	dw_list.RowsCopy(ll_row, ll_row, Primary!, lds_return,  lds_return.rowcount() +1, Primary!)
	ll_row = GetSelectedRow(ll_row)
LOOP

IF this.inv_parmlinkage.inv_masterlinkage.of_setparmvalue("rep_ds", lds_return) <> 1 THEN RETURN -1

RETURN 1

end event

event retrievestart;call super::retrievestart;//uf_create_multi()
sqlca.autocommit = TRUE

//SYBASE-17479 20250905 Gronskiy
If gnv_app.ib_custom_start Then  Return 2
end event

event retrieveend;call super::retrieveend;if sqlca.autocommit = true then
	commit;
	sqlca.autocommit = false
end if	

// SYBASE-17221  $$HEX29$$14043e044004300431043e0442043a043004200038043d044204350440044404350439044104300420003e0442044704350442043e0432042000$$ENDHEX$$($$HEX18$$3c043e044204380432043004460438043e043d043d044b043504200030043a0442044b04$$ENDHEX$$) ABogachenkov 24.07.2025
this.event post ue_show_cb_agr (0)

end event

event doubleclicked;call super::doubleclicked;string ls_coll, ls_null, ls_path, ls_file, ls_full_name
long ll_rc
if row>0 then
	choose case lower(dwo.name)
		case 'send_path'
				SetNull(ls_Null)
				ls_path = nvl(dwo.Primary[row],'')
				if ls_path <>'' then 
					ll_rc = ShellExecute( Handle( This ), "open", &
					ls_path, ls_Null, ls_Null, 1) 
				end if
		case 'rep_full_name'
			SetNull(ls_Null)
			ls_path  = nvl(this.object.send_path[row],'')
			ls_file = nvl(dwo.Primary[row],'')
				if ls_path <>'' and ls_file<>'' then 
					ls_full_name = ls_path
					if right(ls_full_name,1)<>'\' then ls_full_name +='\'
					ls_full_name +=ls_file + '.pdf'
					ll_rc = ShellExecute( Handle( This ), "open", &
					ls_full_name, ls_Null, ls_Null, 1) 
				end if
		case else
			if ib_select_mode  = FALSE THEN cb_view.post event clicked()
		end choose
end if	




//this.post event pfc_editrow()
end event

event dberror;string  ls_message
integer ipos
	
if ib_auto then
	//$$HEX48$$150441043b0438042000380434045104420420003e0431044004300431043e0442043a043004200030043a04420430042000320420003004320442043e043c043004420438044704350441043a043e043c04200040043504360438043c043504$$ENDHEX$$, $$HEX25$$32044b043f043e043b043d044f0435043c04200042043e043b044c043a043e0420004d0442043e04420420003a043e043404$$ENDHEX$$, $$HEX16$$31043504370420003a043e043404300420003f044004350434043a043e043204$$ENDHEX$$.

//Event ID: pbm_dwndberror
//Argument  Description
// 
//sqldbcode Long by value. A database-specific error code. 
//See your DBMS documentation for information on the meaning of the code.

//When there is no error code from the DBMS, sqldbcode contains one of these values:
//-1 $$HEX2$$13202000$$ENDHEX$$Cannot connect to the database because of missing values in the transaction object.
//-2 $$HEX2$$13202000$$ENDHEX$$Cannot connect to the database.
//-3 $$HEX2$$13202000$$ENDHEX$$The key specified in an Update or Retrieve no longer matches an existing row. This can happen when another user has changed the row after you retrieved it.
//-4 $$HEX2$$13202000$$ENDHEX$$Writing a blob to the database failed.
 
//sqlerrtext String by value. A database-specific error message.
//sqlsyntax String by value. The full text of the SQL statement being sent to the DBMS when the error occurred.
//buffer DWBuffer by value. The buffer containing the row involved in the database activity that caused the error. For a list of valid values, see DWBuffer.
//row Long by value. The number of the row involved in the database activity that caused the error (the row being updated, selected, inserted, or deleted). 
is_dberror = "Database error code:  " + String (sqldbcode) + "; Database error message:" + sqlerrtext
	
//Return Values
//Set the return code to affect the outcome of the event:
//0 Display the error message and trigger the Transaction object's DBError event if it is defined.
//1 Do not display the error message, and trigger the Transaction object's DBError event if it is defined.
//2 Display the error message and ignore the Transaction object's DBError event whether it is defined or not.
//3 Do not display the error message and ignore the Transaction object's DBError event whether it is defined or not.
	
	return 1 
else
	// SYBASE-14307 $$HEX47$$14043e04310430043204380442044c0420003e043304400430043d043804470435043d043804350420003d043004200032043e0437043c043e0436043d044b04390420003404380430043f04300437043e043d0420003404300442042000$$ENDHEX$$($$HEX9$$3d043504200031043e043b04350435042000$$ENDHEX$$3-$$HEX5$$450420003b0435044204$$ENDHEX$$) ABogachenkov 28.05.2024
	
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
end if

end event

event rowfocuschanged;call super::rowfocuschanged;if cbx_debug.visible = false then
	if currentrow>0 then
		if not isnull(dw_list.object.prior_rep_id[currentrow]) then
//			cb_action.enabled = false //mol070526
		else
			cb_action.enabled = not gnv_app.ib_cb_audit //TRUE SYBASE-19378
		end if
	end if
end if

// SYBASE-17221  $$HEX29$$14043e044004300431043e0442043a043004200038043d044204350440044404350439044104300420003e0442044704350442043e0432042000$$ENDHEX$$($$HEX18$$3c043e044204380432043004460438043e043d043d044b043504200030043a0442044b04$$ENDHEX$$) ABogachenkov 18.07.2025
this.event post ue_show_cb_agr (currentrow)

end event

type cb_return from u_cb_return within u_report_list
boolean visible = false
integer x = 3419
integer y = 1844
integer width = 347
integer height = 116
integer taborder = 70
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "     $$HEX7$$12044b0431044004300442044c04$$ENDHEX$$"
end type

event constructor;call super::constructor;idw_parent = dw_list
end event

type cb_action from u_cb within u_report_list
event type boolean ue_check_boss ( long al_row,  ref string as_msg,  boolean ab_msg )
integer x = 3003
integer y = 1840
integer width = 402
integer height = 116
integer taborder = 130
integer weight = 400
fontcharset fontcharset = russiancharset!
boolean underline = true
boolean enabled = false
string text = "     $$HEX9$$12044b043f043e043b043d04380442044c04$$ENDHEX$$"
end type

event type boolean ue_check_boss(long al_row, ref string as_msg, boolean ab_msg);// $$HEX45$$14043e043104300432043b0435043d04300420003f0440043e043204350440043a043004200030043d0430043b043e043304380447043d043e04390420003f0440043e043204350440043a04380420003e043a043d0430042000$$ENDHEX$$'w_report_reestr_card', $$HEX7$$3a043d043e043f043a0438042000$$ENDHEX$$cb_add event Clicked - "$$HEX24$$11043b043e043a04380440043e0432043a04300420003d043004200032044b043f043b0430044204430420001a041204$$ENDHEX$$"
Long llRow, ll_row, ll_reestr_type_id, ll_r, ll_rep_id 
String ls_mid_name, ls_rep_number, ls_info
integer li_online_agent,  li_edo 
datastore lds_deduction  
decimal ld_deduction_sum, ld_report_sum
// SUPRT-18340 $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.  14.07.2026  


	ll_reestr_type_id = dw_list.object.reestr_type_id[ al_Row ]
	as_Msg = ''
	
	
	IF Not ( ll_reestr_type_id = 1 OR ll_reestr_type_id = 4 OR ll_reestr_type_id = 6 ) THEN Return True
	
	ll_rep_id =	dw_list.object.rep_id[ al_Row ]		
	
	lds_deduction = CREATE datastore
	lds_deduction.DAtaObject = 'ds_entity_deduction_check'
	lds_deduction.SetTransObject(sqlca)
	
	lds_deduction.retrieve(ll_rep_id, dw_list.object.external_date [ al_Row ], -1)
	
	IF lds_deduction.rowcount() = 0 THEN 
		Destroy lds_deduction
		Return True
	End if
		
	ls_rep_number =	dw_list.object.rep_number[ al_Row ]
	ls_mid_name 	=	NVL(dw_list.object.middleman_name[al_Row] , "$$HEX8$$1e044204470435044204200016212000$$ENDHEX$$" + ls_rep_number)
	
	
																						// $$HEX14$$31043b043e043a04380440043e0432043a0430042000130420042104$$ENDHEX$$: $$HEX29$$32044b043f043b0430044204300420003f043e043b043d043e04410442044c044e04200031043b043e043a043804400443043504420441044f04$$ENDHEX$$
	IF lds_deduction.object.deduction_type[1] = 2 THEN 
		ls_info = ls_info + ls_mid_name+ ". $$HEX58$$1e0431043d04300440044304360435043d043004200031043b043e043a04380440043e0432043a043004200013042004210420003d043004200032044b043f043b0430044204430420001a0412042000340430043d043d043e043c04430420003f043e0441044004350434043d0438043a044304$$ENDHEX$$~r"
		if ab_Msg then MessageBox("$$HEX24$$12044b0432043e04340420003204200011041e042104210420003d04350432043e0437043c043e04360435043d042000$$ENDHEX$$!", ls_info)
		as_Msg = "$$HEX24$$12044b0432043e04340420003204200011041e042104210420003d04350432043e0437043c043e04360435043d042000$$ENDHEX$$! " + ls_info
		Destroy lds_deduction
		Return False
	ELSEIF lds_deduction.object.deduction_type[1] = 1 THEN 			// $$HEX59$$43043f0440043004490435043d043d0430044f0420003f0440043e043204350440043a04300420003d043004200031043b043e043a04380440043e0432043a044304200020003f043e042000380441043f043e043b043d043804420435043b044c043d044b043c0420003b0438044104420430043c04$$ENDHEX$$. $$HEX7$$1f043e043b043d0430044f042000$$ENDHEX$$- $$HEX16$$3f0440043e043204350440043a0430042000320420003e043a043d0435042000$$ENDHEX$$'w_report_reestr_card', $$HEX7$$3a043d043e043f043a0438042000$$ENDHEX$$cb_add event Clicked
		ls_info = ls_info + ls_mid_name+ ". $$HEX47$$1e0431043d04300440044304360435043d043004200031043b043e043a04380440043e0432043a04300420003f043e042000380441043f043e043b043d043804420435043b044c043d044b043c0420003b0438044104420430043c042000$$ENDHEX$$($$HEX2$$18041b04$$ENDHEX$$) $$HEX16$$4d0442043e0433043e0420003f043e0441044004350434043d0438043a043004$$ENDHEX$$~r"
		if ab_Msg then MessageBox("$$HEX24$$12044b0432043e04340420003204200011041e042104210420003d04350432043e0437043c043e04360435043d042000$$ENDHEX$$!", ls_info)
		as_Msg = "$$HEX24$$12044b0432043e04340420003204200011041e042104210420003d04350432043e0437043c043e04360435043d042000$$ENDHEX$$! " + ls_info
		Destroy lds_deduction
		Return False
	END IF
		
Return True
end event

event clicked;// ************************************************
// Modified: 	03.06.2021	by: Gronskiy 
//     What: 	SYBASE-8168 $$HEX25$$20043504340430043a044204380440043e04320430043d0438043504200030043a04420430042000140412041e0423042000$$ENDHEX$$($$HEX17$$3d04430436043d043e04200032044b0432043e043404380442044c04200032042000$$ENDHEX$$Excel $$HEX4$$38043b0438042000$$ENDHEX$$PDF)
// ************************************************
//Modified: 	08.06.2021	by: Gronskiy
//     What: 	SYBASE-8431 $$HEX42$$14043e044004300431043e0442043a043004200032044b0433044004430437043a043804200030043a0442043e0432042000380420001404210420003f043e0420003a043004420430043b043e04330430043c04$$ENDHEX$$
// ************************************************
// SYBASE-14808  ABogachenkov 07.11.2024  $$HEX60$$1e0442043f044004300432043a04300420003804200041043e044504400430043d0435043d04380435042000320420003f0430043f043a04430420003e0442044704350442043e04320420003f043e04200048044204300442043d044b043c0420003f0440043e04340430043204460430043c0420002000$$ENDHEX$$
// 				$$HEX18$$14043e043104300432043b0435043d044b04200034043504390441044204320438044f04$$ENDHEX$$: $$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$, $$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$
// SYBASE-15837  ABogachenkov	24.12.2024	$$HEX47$$2804300431043b043e043d044b0420003f043804410435043c04200034043b044f0420003e0442043f044004300432043a04380420003e0442044704350442043e04320420003f043e0420003f0440043e04340430043204460430043c04$$ENDHEX$$
// SYBASE-15840  ABogachenkov	26.12.2024	$$HEX58$$1e0442043f044004300432043a04300420003e0434043d043e0433043e0420003f04380441044c043c0430042000410420003d04350441043a043e043b044c043a0438043c04380420003e04420447043504420430043c04380420003f043e0420003f0440043e04340430043204460430043c04$$ENDHEX$$
// SYBASE-17221  ABogachenkov 23.07.2025  $$HEX58$$14043e044004300431043e0442043a043004200038043d044204350440044404350439044104300420003e0442044704350442043e043204200034043b044f0420004304470435044204300420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e043204$$ENDHEX$$
//             $$HEX18$$14043e043104300432043b0435043d043e04200034043504390441044204320438043504$$ENDHEX$$: $$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$
// SYBASE-17698  ABogachenkov 19.08.2025  $$HEX33$$1e0442043f044004300432043a04300420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e0432042000320420001b041a04$$ENDHEX$$
// SYBASE-17776  $$HEX37$$1e0442043f044004300432043a04300420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e04320420003204200014043804300434043e043a04$$ENDHEX$$
//
boolean lb_test_eds=false			// $$HEX63$$170430043c0435043d04300420003a043004420430043b043e0433043004200034043b044f0420003f0440043e043204350440043a043804200041043e044504400430043d0435043d0438044f04200030043a0442043e04320420003f044004380420004204350441044204380440043e04320430043d04380438042000$$ENDHEX$$($$HEX21$$370430043a043e043c043c0435043d044204380440043e04320430043d043e0420003d04380436043504$$ENDHEX$$)
//
// SYBASE-16986  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 		15.07.2025  $$HEX54$$1004320442043e043c043004420438044704350441043a043e043504200044043e0440043c04380440043e04320430043d04380435042000370430043f0440043e0441043e043204200034043b044f04200030043a0442043e043204200014043804300434043e043a042000$$ENDHEX$$($$HEX11$$3a043e043d04410443043b044c04420430043d044204$$ENDHEX$$)
// SYBASE-17849  ABogachenkov 02.09.2025  $$HEX37$$20043004410444043e0440043c04380440043e04320430043d043804350420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e04320420002000$$ENDHEX$$
// SYBASE-17350  ABogachenkov 04.09.2025  $$HEX42$$170430043f0440043e04410420003d043004200032044b043f043b0430044204430420003f043e0420003c043e044204380432043004460438043e043d043d044b043c04200030043a04420430043c0420002000$$ENDHEX$$
// SYBASE-17533  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 	   04.09.2025  $$HEX40$$180441043a043b044e04470435043d043804350420003e044204470435044204300420003804370420004204300431043b04380446044b04200032044b043f043b043004420420002404230420002000$$ENDHEX$$
//	SYBASE-17479  Gronskiy     09.09.2025 $$HEX47$$1004320442043e043c043004420438044704350441043a0430044f0420003e0442043f044004300432043a043004200030043a0442043e04320420002d0426041f0420004104200040043e043b044c044e0420001004330435043d044204$$ENDHEX$$
// SYBASE-17782  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 	   17.09.2025  $$HEX46$$1e0442043e04310440043004360435043d0438043504200038043d0444043e0440043c04300446043804380420003804370420004204300431043b04380446044b04200011041e04210421042000320420003e043a043d043e042000$$ENDHEX$$"$$HEX6$$1e0442044704350442044b04$$ENDHEX$$"
// SYBASE-18977  ABogachenkov 13.04.2026  $$HEX32$$10043d043d0443043b04380440043e04320430043d043804350420003e0442044704350442043e04320420003204200014043804300434043e043a0420002000$$ENDHEX$$
// ************************************************
long		ll_rep_id, ll_last_row, ll_next_row, ll_cnt, ll_access
long		ll_export_status, ll_export_error_status, ll_export_read_status, ll_export_ok_status, ll_export_status_cur
long		ll_com_pay, ll_flag_official
integer	li_rep_trans, li_count, li_edit_request_count, li_pay_request_count, li_res, li_cnt
string		ls_cdp_key, ls_send_path, ls_rep_full_name,  ls_rep_name,  ls_send_state, ls_mess, ls_err
string		ls_error, ls_action, ls_name, ls_rep_com_type, ls_state, ls_rep_type, ls_request_state, ls_request_edit_state
string     	ls_cash_flow_code_dvou
datetime	ldt_create_date, ldt_pay_date
boolean	lb_retrieve, lb_update,lb_need_request
n_cst_golden	lnv_golden
boolean	lb_osago
long		ll_RC
integer	li_Ret
string	ls_Status_Load		//$$HEX26$$20043504370443043b044c04420430044204200032044b0433044004430437043a04380420003e04420447043504420430042104$$ENDHEX$$
integer	li_copy_count		//$$HEX34$$1a043e043b043804470435044104420432043e0420003a043e043f043804390420003f044004380420003f043504470430044204380420003e0442044704350442043004$$ENDHEX$$.		
																					//$$HEX7$$120420003e043a043d0435042000$$ENDHEX$$"$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$" $$HEX22$$470438044204300435043c04200037043d043004470435043d0438043504200020003f043e043b044f042000$$ENDHEX$$"$$HEX15$$1a043e043f043804390420003d04300420003f0435044704300442044c04$$ENDHEX$$" (em_copy.Text) $$HEX13$$320420003f043504400435043c0435043d043d0443044e042000$$ENDHEX$$li_copy_count.
																					//$$HEX44$$2d0442043e0420003f043e043b0435042000370430043f043e043b043d044f043504420441044f04200037043d043004470435043d04380435043c0420003f043e04200043043c043e043b04470430043d0438044e042000$$ENDHEX$$= 2, $$HEX45$$3f043e043b044c0437043e0432043004420435043b044c0420003c043e043604350442042000350433043e0420003c0435043d044f0442044c042000320420003404380430043f04300437043e043d04350420003e0442042000$$ENDHEX$$1 $$HEX3$$34043e042000$$ENDHEX$$10 ($$HEX13$$410432043e04390441043204300420003f043e043b044f042000$$ENDHEX$$em_copy).
																					// $$HEX12$$14043b044f0420003e043f04350440044604380438042000$$ENDHEX$$ls_action = "$$HEX15$$1f043504470430044204300442044c0420003e0442044704350442044b04$$ENDHEX$$" $$HEX19$$470438044204300435043c0420004d0442043e04200037043d043004470430043d0438043504$$ENDHEX$$: li_copy_count = Integer(em_copy.Text)		
																					//$$HEX5$$1204300436043d043e04$$ENDHEX$$! $$HEX29$$14043b044f04200034044004430433043804450420003e043f0435044004300446043804390420003804370420003e043a043d04300420002000$$ENDHEX$$"$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$" $$HEX26$$4704380441043b043e0420003a043e043f043804390420003d0435042000380433044004300435044204200040043e043b043804$$ENDHEX$$, $$HEX19$$3f043e044d0442043e043c0443042000410442043004320438043c0420003d043e043b044c04$$ENDHEX$$! (li_copy_count = 0).
																					//$$HEX9$$17043d043004470435043d04380435042000$$ENDHEX$$(li_copy_count = -1) $$HEX58$$310443043404350442042000380441043f043e043b044c0437043e043204300442044c0441044f0420003f0440043804200032044b0437043e04320435042000440443043d043a0446043804380420003804370420003a043004400442043e0447043a04380420003e0442044704350442043004$$ENDHEX$$! 
						
//SYBASE-3334 PolusVl 04.04.2016
decimal 		ld_req_id, ld_entity_id	
string	   		ls_order_number, ls_cash_flow_code, ls_external_number, ls_tema, ls_errors, ls_cdp, ls_entity_name
datetime 	ldt_req_date
//SYBASE-3334 PolusVl 04.05.2016
int		  		li_attach, li_row_att, li_cntr
datastore	lds_attachment

decimal{0} 	ldec_id_dover
long 			ll_check_dover_date

n_cst_renins_security lnv_sec  
n_cst_progressbar	luo_progr

string 		ls_agent_type
long 			ll_SHRResult
string		ls_path, ls_path_create_exel
string		ls_path_1, ls_path_2, ls_file_name

// SYBASE-14808	ABogachenkov 07.11.2024
string      ls_text, ls_date4mail, ls_date_in_letter, ls_rep_number='', ls_ask_remember='', ls_email_all, ls_recipients	
string      lsa_null[]
string      lsa_sel_email[], lsa_files4email[], ls_renins_email='send_KV_ais@renins.com', &
				ls_mail_subject, ls_mail_body, ls_mail_subject_tmpl, ls_mail_body_tmpl, ls_send_state_new, ls_one_email_subject
boolean		lb_noask=false, lb_repeat=false
long        i, j, ll_lpos, ll_mailtype, ll_one_email, ll_reports_sent=0, ll_sending_err=0
str_one_email lstr_1e[]
n_cst_string lnv_string

long	ll_row, ll_rowcount	// $$HEX14$$2704380441043b043e0420004104420440043e043a04200032042000$$ENDHEX$$DW.
//$$HEX27$$1d043e043c043504400420003e043104400430043104300442044b043204300435043c043e04390420004104420440043e043a043804$$ENDHEX$$, $$HEX11$$2704380441043b043e0420004104420440043e043a04$$ENDHEX$$: $$HEX10$$12044b04340435043b0435043d043d044b044504$$ENDHEX$$, $$HEX20$$1e0431044004300431043e04420430043d043d044b0445042000430441043f04350448043d043e04$$ENDHEX$$, $$HEX22$$1e0431044004300431043e04420430043d043d044b0445042000410420003e044804380431043a043e043904$$ENDHEX$$.
long	ll_Current_row, ll_Selected, ll_Rows_OK, ll_Rows_bad

string 			ls_dst_path
string 			ls_subfolder
string 			ls_dst_path_eds
string 			ls_state_new		//$$HEX29$$1d043e0432043e043504200037043d043004470435043d0438044f042000410442043004420443044104300420003e0442044704510442043004$$ENDHEX$$
constant long 	CSIDL_PERSONAL=5
string 			ls_name_dir
//string 	ls_send_state	//$$HEX18$$21044204300442044304410420003e0442043f044004300432043a043804200032042000$$ENDHEX$$PDF/Excel

//SYBASE-5132 $$HEX31$$120441044204300432043a04300420003a043e0434043004200034043b044f04200040043504360438043c04300420003e0442043b04300434043a043804$$ENDHEX$$. $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2018-12-12
boolean		lb_debug
string 		ls_User_Login
long			ll_page_count
int				li_printed_count
long			ll_sign_elec, ll_sign_elec_test, ll_ed_sign, ll_sign_elec_test2
string 		ls_info
decimal 		ld_mis_ag_id, ld_ag_id, ld_subj_id	
datetime 	ldt_send_to_EDS
string			ls_send_to_EDS
string 		ls_AGENT_EMAIL
string			ls_SNILS
// SYBASE-14808  ABogachenkov  $$HEX23$$32044b043d0435044104200037043d043004470435043d043804350420004804300431043b043e043d0430042000$$ENDHEX$$ls_Match $$HEX4$$41044e0434043004$$ENDHEX$$, $$HEX1$$4204$$ENDHEX$$.$$HEX1$$3a04$$ENDHEX$$. $$HEX32$$380441043f043e043b044c04370443043504420441044f042000320420003d04350441043a043e043b044c043a043804450420003c0435044104420430044504$$ENDHEX$$
string		ls_Match = "^[A-Za-z0-9\.!#\$%&'\*\+\-/=\^\_`{|}~]*[^\.]@[^\-][A-Za-z0-9\-\.]*[^\-]\.[A-Za-z][A-Za-z]+$"
int				li_export_status_OSS
int				li_export_status_OSS_change
dwItemStatus 	l_status
int				li_start, li_end

string ls_recep_name
string ls_manager_name
string ls_file_type

//<!-- SYBASE-8431
decimal ld_our_subj_id 
string ls_param_name
//-->

decimal	ld_rep_sum	//SYBASE-1500 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 02.04.2013
decimal	ld_rep_com_sum	//SYBASE-7453 $$HEX31$$10041804210420002d0426041f04200014043e043f043e043b043d0435043d043804350420003f043e04200040043504350441044204400430043c042000$$ENDHEX$$+ $$HEX8$$1f0440043e043204350440043a043804$$ENDHEX$$. $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 16.08.2021.
string		ls_login
string		ls_Null

string		ls_state_cur
boolean	lb_AutoCommit
int			li_reestr_type_id
string		ls_msg				//$$HEX25$$1f043504400435043c0435043d043d0430044f04200034043b044f0420003f0440043e04460435043404430440044b042000$$ENDHEX$$usp_mis_request_ins_auto, usp_add_report_to_reestr
decimal	ld_reestr_id_out	//$$HEX25$$1f043504400435043c0435043d043d0430044f04200034043b044f0420003f0440043e04460435043404430440044b042000$$ENDHEX$$usp_add_report_to_reestr
int			li_debug				//$$HEX25$$1f043504400435043c0435043d043d0430044f04200034043b044f0420003f0440043e04460435043404430440044b042000$$ENDHEX$$usp_add_report_to_reestr 
int			li_req_authrize
datetime ldt_treas_date

//SYBASE-13497 $$HEX11$$1c043e043b043e0447043d0438043a043e0432042000$$ENDHEX$$12.01.23 
long ll_be_sign_elec
string ls_flag_esp
//S-13698 $$HEX10$$1c043e043b043e0447043d0438043a043e043204$$ENDHEX$$
string ls_avalible
// SYBASE-15331 $$HEX32$$12044b0433044004430437043a043004200030043a0442043e04320420003204200014043804300434043e043a04200014043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 17-02-2025
boolean lb_diadoc, lb_LK
datetime ldt_now
decimal ldc_null


lb_need_request = false
int li_err = 0
// SYBASE-16986 $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.  $$HEX53$$1004320442043e043c043004420438044704350441043a043e043504200044043e0440043c04380440043e04320430043d04380435042000370430043f0440043e0441043e043204200034043b044f04200030043a0442043e043204200014043804300434043e043a04$$ENDHEX$$
String sReestr_type_Name, sReestr_type_Comment
// SYBASE-17533 $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.  15.08.2025 $$HEX10$$2004300437044004300431043e0442043a043004$$ENDHEX$$. $$HEX38$$180441043a043b044e04470435043d043804350420003e044204470435044204300420003804370420004204300431043b04380446044b04200032044b043f043b0430044204200024042304$$ENDHEX$$
Boolean b_Ok 
Long li_Boss_status,  li_Boss_Req				// SYBASE-18912  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.   27.05.2026
String sSQL, sReturnAction, sProcess 
boolean lb_custom_start //SYBASE-17479

//SYBASE-17479
lb_custom_start = gnv_app.ib_custom_start 
inv_log.is_logfilename = ddlb_action.text + '.log'

setnull(ldc_null)
setnull(ls_null)


choose case ddlb_action.Text
	case '$$HEX22$$1f04350440043504320435044104420438042000100420042000320420004104420430044204430441042000$$ENDHEX$$"$$HEX8$$1f043e0434043f043804410430043d04$$ENDHEX$$"' //SYBASE-19852 20261020 Gronskiy	
		li_res = dw_list.event ue_change_rep_state('R','N', 'D')
		return li_res
	case '$$HEX16$$10043a0442044b0420004004300437043d043e0433043b043004410438044f04$$ENDHEX$$'
		//Sybase-18631 mol
		//if ddlb_action.Text =  '$$HEX16$$10043a0442044b0420004004300437043d043e0433043b043004410438044f04$$ENDHEX$$' then
			int res_ar
			decimal ld_id
			window			lw_sheet
			res_ar = check_ar()
			Choose Case res_ar
				Case 0
					open(w_show_can_ar)
					return 1
				Case 1
					if dw_list.rowcount() > 0 and dw_list.getrow() > 0 then
						ll_row = dw_list.GetSelectedRow(0)
						if ll_row <= 0 then ll_row = dw_list.GetRow()
						if ll_row <= 0 then return 0
		//				if dw_list.object.is_prior[dw_list.getrow()] = 1 then
							ll_rep_id = dw_list.GetItemDecimal(ll_row, "rep_id")	
							OpensheetWithParm (lw_sheet, ll_rep_id, "w_ins_ar",w_frame_ag, 0, original!)
		//					OpenWithParm(w_ins_ar, ll_rep_id) //, w_middleman_report)
		
		//				end if
					end if
		//			messagebox('','New')
					return 1
				Case 2
					if dw_list.rowcount() > 0 and dw_list.getrow() > 0 then
						ll_row = dw_list.GetSelectedRow(0)
						if ll_row <= 0 then ll_row = dw_list.GetRow()
						if ll_row <= 0 then return 0
		//				if dw_list.object.is_prior[dw_list.getrow()] = 1 then
							ll_rep_id = dw_list.GetItemDecimal(ll_row, "rep_id")	
							OpensheetWithParm (lw_sheet, ll_rep_id, "w_ins_ar",w_frame_ag, 0, original!)
		//					OpenWithParm(w_ins_ar, ll_rep_id, w_middleman_report)
		//				end if
					end if
		//			messagebox('','Exists')
					return 1			
			End Choose 
				
		//end if
		//end of Sy-18631
		
	case '$$HEX27$$10043d043d0443043b04380440043e043204300442044c0420003e04420447043504420420003204200014043804300434043e043a04$$ENDHEX$$'
		// SYBASE-18977  ABogachenkov 16.04.2026  $$HEX30$$10043d043d0443043b04380440043e04320430043d043804350420003e0442044704350442043e04320420003204200014043804300434043e043a04$$ENDHEX$$
		ll_rc = parent.uf_diadoc_cancellation ()
		dw_list.setFocus ()
		
		return ll_rc
		
	case '$$HEX14$$1f043e0434043e0431044004300442044c0420003f043b0430043d04$$ENDHEX$$'
		// SYBASE-19185 ABogachenkov 15.05.2026  $$HEX28$$1f043e0434043e0431044004300442044c042000410443043c043c04430420003f043b0430043d043004200034043b044f0420001c041004$$ENDHEX$$
		ll_rc = parent.uf_Adjust_plan_amount ()
		dw_list.setFocus ()
		
		return ll_rc

	case else
		//
end choose
																	//2020-10-27 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX74$$180437043c0435043d0438043b0420003a043e04340420003f0440043e043204350440043a04380420003d0430043b043804470438044f042000370430043f04380441043504390420003804200032044b04340435043b0435043d043d044b0445042000370430043f04380441043504390420003204200041043f04380441043a04350420003e0442044704510442043e043204$$ENDHEX$$.
																	//$$HEX44$$1f044004380420003e0442044104430442044104320438043804200032044b04340435043b0435043d043d044b0445042000370430043f04380441043504390420003f043504400435043c0435043d043d0430044f042000$$ENDHEX$$ll_Selected = 0
																	//$$HEX12$$380420003d04300420004104420440043e043a0435042000$$ENDHEX$$360
																	//luo_progr.of_open('$$HEX10$$1f043e04360430043b0443043904410442043004$$ENDHEX$$, $$HEX9$$3f043e0434043e0436043404380442043504$$ENDHEX$$...' , '$$HEX12$$12044b043f043e043b043d044f043504420441044f042000$$ENDHEX$$"'+ls_action+'"'  , ll_Selected, True)
																	//$$HEX18$$3f0440043e043304400430043c043c04300420003704300432043804410430043b043004$$ENDHEX$$.
																	//$$HEX16$$2d0442043e0420003f043e043a04300420003f04400438043a0440043e044e04$$ENDHEX$$...
																	
																	////<!-- Gronskiy 20201026 $$HEX29$$180441043f044004300432043b0435043d043804350420003e044804380431043a04380420003f043e042000370430044f0432043a0435042000$$ENDHEX$$10165023 $$HEX9$$142020001e044804380431043a0430042000$$ENDHEX$$AIS
																	//long ll_selectedrows[] 
																	//dw_list.inv_rowselect.of_selectedcount(ref ll_selectedrows) 
																	//If UpperBound(ll_selectedrows) = 0 Then 
																	//MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX34$$1d043504200032044b043104400430043d044b042000370430043f0438044104380420003204200041043f04380441043a04350420003e0442044704510442043e043204$$ENDHEX$$.") 
																	//Return 
																	//End If 
																	////--> 

																	////<!-- Gronskiy 20201026 $$HEX29$$180441043f044004300432043b0435043d043804350420003e044804380431043a04380420003f043e042000370430044f0432043a0435042000$$ENDHEX$$10165023 $$HEX9$$142020001e044804380431043a0430042000$$ENDHEX$$AIS
																	//long ll_selectedrows[] 
																	//dw_list.inv_rowselect.of_selectedcount(ref ll_selectedrows) 
																	//If UpperBound(ll_selectedrows) = 0 Then 
																	//MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX34$$1d043504200032044b043104400430043d044b042000370430043f0438044104380420003204200041043f04380441043a04350420003e0442044704510442043e043204$$ENDHEX$$.") 
																	//Return 
																	//End If 
																	////--> 

ib_auto = True	//$$HEX59$$12044b04410442043004320438043c0420003f044004380437043d0430043a0420003004320442043e043c043004420438044704350441043a043e04390420003e0431044004300431043e0442043a04380420004d043b0435043a04420440043e043d043d044b044504200030043a0442043e043204$$ENDHEX$$.
li_export_status_OSS_change = 1 // $$HEX66$$1204200040043504360438043c04350420003e0442043b04300434043a0438042000340435043b04300442044c04200041043c0435043d0443042000410442043004420443044104300420004d043a0441043f043e0440044204300420001e042104210420003d04300420003e0434043d043e043c0420003e0442044704510442043504$$ENDHEX$$.

																	//$$HEX19$$12043804340438043c043e04410442044c0420004d043b0435043c0435043d04420430042000$$ENDHEX$$cbx_debug.checked $$HEX26$$32043a043b044e04470430043504420441044f042000320420003a043e043d0441044204400443043a0442043e04400435042000$$ENDHEX$$u_report_list 
																	//$$HEX23$$42043e043b044c043a043e04200034043b044f0420004d0442043804450420001b043e04330438043d043e043204$$ENDHEX$$: SerdyAn, KutyrEk
lb_debug = cbx_debug.checked	// $$HEX38$$150441043b04380420003f044204380447043a043004200040043504360438043c04300420003e0442043b04300434043a043804200043044104420430043d043e0432043b0435043d043004$$ENDHEX$$, $$HEX41$$42043e04200032043a043b044e044704300435043c042000430447043004410442043a04380420003a043e0434043004200034043b044f0420004d0442043e0433043e04200040043504360438043c043004$$ENDHEX$$.



if lb_debug then	//$$HEX33$$1f043e043a043004200031043b043e043a0438044004430435043c0420004d0442043e044204200044044004300433043c0435043d04420420003a043e0434043004$$ENDHEX$$.  and False 
																									//$$HEX45$$1a043e043404200034043b044f04200042043504410442043e0440043e04320430043d0438044f042000320441044f043a043804450420004804420443043a0420003f0440044f0420003d04300420003f0440043e0434043504$$ENDHEX$$.
	
	if MessageBox("$$HEX22$$170430043f0440043e04410420003d04300420004204350441044204380440043e04320430043d0438043504$$ENDHEX$$. $$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", &
						"$$HEX16$$1f0440043e043204350440043a04300420003004340440043504410430042000$$ENDHEX$$EMAIL $$HEX46$$3d0430042000320430043b04380434043d043e04410442044c04200038043b04380420003f0440043004320438043b044c043d043e04410442044c0420003d0430043f043804410430043d0438044f0420003e043d043e0433043e04$$ENDHEX$$." + &
						"~r~n~r~n$$HEX17$$11044304340435043c0420004204350441044204380440043e043204300442044c04$$ENDHEX$$", Question!, YesNo!) = 1 then
																									//$$HEX40$$1f0440043e043204350440043a04300420003e0442043e04310440043004360435043d0438044f042000410443043c043c044b0420001d04140421042000320420004104420440043e043a0435042000$$ENDHEX$$
																									/*
																									ld_rep_sum = 15.22
																									ls_avalible = "$$HEX3$$120420004204$$ENDHEX$$.$$HEX1$$4704$$ENDHEX$$. $$HEX4$$1d04140421042000$$ENDHEX$$" + string(ld_rep_sum, "#0.00") + "%"
																									MessageBox("$$HEX12$$2204350441044204380440043e04320430043d0438043504$$ENDHEX$$.", &
																													"$$HEX9$$210443043c043c04300420001d0414042104$$ENDHEX$$. " + ls_avalible + &
																													"", Question!, YesNo!)
																									ld_rep_sum = 0
																									ls_avalible = "$$HEX3$$120420004204$$ENDHEX$$.$$HEX1$$4704$$ENDHEX$$. $$HEX4$$1d04140421042000$$ENDHEX$$" + string(nvl(ld_rep_sum, 0), "#0.00") + "%"
																									MessageBox("$$HEX12$$2204350441044204380440043e04320430043d0438043504$$ENDHEX$$.", &
																													"$$HEX9$$210443043c043c04300420001d0414042104$$ENDHEX$$. " + ls_avalible + &
																													"", Question!, YesNo!)
																									//ld_rep_sum = 0
																									SetNull(ld_rep_sum)
																									ls_avalible = "$$HEX3$$120420004204$$ENDHEX$$.$$HEX1$$4704$$ENDHEX$$. $$HEX4$$1d04140421042000$$ENDHEX$$" + string(nvl(ld_rep_sum, 0), "#0.00") + "%"
																									MessageBox("$$HEX12$$2204350441044204380440043e04320430043d0438043504$$ENDHEX$$.", &
																													"$$HEX9$$210443043c043c04300420001d0414042104$$ENDHEX$$. " + ls_avalible + &
																													"", Question!, YesNo!)
																									return 1
																									*/
		
																									//$$HEX15$$21043e0437043404300451043c0420003e0431044a0435043a0442042000$$ENDHEX$$Excel. 
		OLEObject 	myoleobject
		oleobject		myWorkBook	
		any			la_AnyValue		//$$HEX40$$140430043b04300435043c0420003f043504400435043c0435043d043d0443044e04200034043b044f0420003b044e0431043e0433043e042000420438043f0430042000340430043d043d044b044504$$ENDHEX$$
		
		myoleobject = CREATE OLEObject
		li_Ret = myoleobject.ConnectToNewObject ( "Excel.Application" )
		IF li_Ret  <>  0 THEN
			MessageBox("$$HEX6$$1e044804380431043a043004$$ENDHEX$$", "Error on Connect to Excel application: " + string(li_Ret))
			DESTROY(myoleobject)
			return -1
		END IF
		myoleobject.Visible = True
		ls_path = 'c:\*.xlsx'
		ls_file_name = ''
		li_Ret = GetFileOpenName ( "$$HEX11$$12044b0431043e04400420004404300439043b043004$$ENDHEX$$",  ls_path, ls_file_name, "XLS", "$$HEX6$$2404300439043b044b042000$$ENDHEX$$Excel (*.xls;*.xlsx),*.xls;*.xlsx" , "C:\")
		IF li_Ret <> 1 Then return -1

		myWorkBook = myoleobject.Workbooks.Open(ls_path)
																						//SetPointer(HourGlass!)
		ll_next_row = 0
																						//$$HEX16$$1f0440043e043204350440043a04300420003004340440043504410430042000$$ENDHEX$$EMAIL $$HEX46$$3d0430042000320430043b04380434043d043e04410442044c04200038043b04380420003f0440043004320438043b044c043d043e04410442044c0420003d0430043f043804410430043d0438044f0420003e043d043e0433043e04$$ENDHEX$$.
																						//ls_Match = "^[^\.][A-Za-z0-9\.!#\$%&'\*\+\-/=\^\_`{|}~]+[^\.]@[^\-][A-Za-z0-9\-]*[^\-]\.[A-Za-z][A-Za-z]+$"
																						//$$HEX57$$1f043e04470435043c04430420003d0435043204350440043d044b043c042000410447043804420430043504420441044f0420003004340440043504410420004104200038043c0435043d0435043c04200045043e04410442043004200034043b0438043d043d043e043904200032042000$$ENDHEX$$2 $$HEX5$$310443043a0432044b04$$ENDHEX$$???  
																						//@
																						//$$HEX9$$38043c044f04200045043e04410442043004$$ENDHEX$$
																						//[^\-]						- $$HEX23$$3d04350420003d043004470438043d0430043504420441044f04200041043e04200037043d0430043a0430042000$$ENDHEX$$'-'
																						//[A-Za-z0-9\-]+[^\-]		- $$HEX16$$3c043e04360435044204200041043e043404350440043604300442044c042000$$ENDHEX$$,$$HEX5$$310443043a0432044b04$$ENDHEX$$, $$HEX8$$46043804440440044b04200038042000$$ENDHEX$$'-'  $$HEX35$$320420003b044e0431043e043c0420003c043504410442043504200038042000320420003b044e0431044b04450420003a043e043b0438044704350441044204320430044504$$ENDHEX$$, $$HEX23$$3d043e0420003d0435042000370430043a0430043d0447043804320430043504420441044f0420003d0430042000$$ENDHEX$$'-'
																						//$$HEX54$$2104420440043e043a043004200032044b044804350420004104470438044204300435044204200038043c044f04200045043e044104420430042000410420003404320443043c044f042000310443043a04320430043c04380420003d0435043204350440043d044b043c04$$ENDHEX$$! $$HEX7$$12043c043504410442043e042000$$ENDHEX$$+ $$HEX7$$410442043004320438043c042000$$ENDHEX$$* 
																						//[A-Za-z0-9\-]*[^\-]		- $$HEX16$$3c043e04360435044204200041043e043404350440043604300442044c042000$$ENDHEX$$,$$HEX5$$310443043a0432044b04$$ENDHEX$$, $$HEX8$$46043804440440044b04200038042000$$ENDHEX$$'-'  $$HEX35$$320420003b044e0431043e043c0420003c043504410442043504200038042000320420003b044e0431044b04450420003a043e043b0438044704350441044204320430044504$$ENDHEX$$, $$HEX23$$3d043e0420003d0435042000370430043a0430043d0447043804320430043504420441044f0420003d0430042000$$ENDHEX$$'-'
																						//$$HEX59$$14043e0431043004320438043b04200042043e0447043a04430420003204200041043f04380441043e043a04200040043004370440043504480435043d043d044b0445042000410438043c0432043e043b043e043204200034043b044f04200038043c0435043d043804200045043e04410442043004$$ENDHEX$$, $$HEX12$$38043d043004470435042000300434044004350441042000$$ENDHEX$$IKelus@spb.renins.com $$HEX18$$410447043804420430043504420441044f0420003d0435043204350440043d044b043c04$$ENDHEX$$.  
																						//[A-Za-z0-9\-\.]*[^\-]		- $$HEX16$$3c043e04360435044204200041043e043404350440043604300442044c042000$$ENDHEX$$,$$HEX5$$310443043a0432044b04$$ENDHEX$$, $$HEX8$$46043804440440044b04200038042000$$ENDHEX$$'-'  $$HEX35$$320420003b044e0431043e043c0420003c043504410442043504200038042000320420003b044e0431044b04450420003a043e043b0438044704350441044204320430044504$$ENDHEX$$, $$HEX23$$3d043e0420003d0435042000370430043a0430043d0447043804320430043504420441044f0420003d0430042000$$ENDHEX$$'-'
																						//\.[A-Za-z][A-Za-z]+$;				- $$HEX16$$340430043b043504350420003804340451044204200042043e0447043a043004$$ENDHEX$$, $$HEX19$$310443043a0432044b04200038043c0435043d043804200034043e043c0435043d0430042000$$ENDHEX$$($$HEX13$$3d04350420003c0435043d043504350420003404320443044504$$ENDHEX$$) $$HEX14$$380420003a043e043d043504460420004104420440043e043a043804$$ENDHEX$$.
																						
																						//$$HEX72$$1f0440043e043204350440043a04300420003f043e0420004104420440043e043a04350420003f043b044e0441042000430441043b043e0432043804350420003d04300420003e0442044104430442044104420432043804350420003204200030043404400435044104350420003404320443044504200042043e04470435043a0420003f043e04340440044f043404$$ENDHEX$$.
																						//if Match(lower(ls_AGENT_EMAIL) , ls_Match) and Not Match(ls_AGENT_EMAIL, "[\.][\.]") then
																						
																						//$$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 28.08.2020 $$HEX1$$3304$$ENDHEX$$.
																						//ls_Match = "^[^\.][A-Za-z0-9\.!#\$%&'\*\+\-/=\^\_`{|}~]+[^\.]@[^\-][A-Za-z0-9\-]*[^\-]\.[A-Za-z][A-Za-z]+$"
																						//$$HEX38$$23043104400430043b0420003804370420004804300431043b043e043d04300420003f0440043e043204350440043a04430420003f043504400432043e043904200042043e0447043a043804$$ENDHEX$$
																						//ls_Match = "^[A-Za-z0-9\.!#\$%&'\*\+\-/=\^\_`{|}~]+[^\.]@[^\-][A-Za-z0-9\-\.]*[^\-]\.[A-Za-z][A-Za-z]+$"
																						//$$HEX53$$2104420440043e043a043004200032044b044804350420004104470438044204300435044204200038043c044f04200045043e044104420430042000410420003e0434043d043e0439042000310443043a0432043e04390420003d0435043204350440043d044b043c04$$ENDHEX$$! $$HEX2$$12042000$$ENDHEX$$~]+[^\.]@ $$HEX7$$12043c043504410442043e042000$$ENDHEX$$+ $$HEX7$$410442043004320438043c042000$$ENDHEX$$* 
																						//ls_Match = "^[A-Za-z0-9\.!#\$%&'\*\+\-/=\^\_`{|}~]*[^\.]@[^\-][A-Za-z0-9\-\.]*[^\-]\.[A-Za-z][A-Za-z]+$"
																						//$$HEX53$$2104420440043e043a043004200032044b044804350420004104470438044204300435044204200038043c044f04200045043e044104420430042000410420003e0434043d043e0439042000310443043a0432043e04390420003d0435043204350440043d044b043c04$$ENDHEX$$! $$HEX2$$12042000$$ENDHEX$$~]+[^\.]@ $$HEX7$$12043c043504410442043e042000$$ENDHEX$$+ $$HEX7$$410442043004320438043c042000$$ENDHEX$$* 
				ls_Match = "^[A-Za-z0-9\.!#\$%&'\*\+\-/=\^\_`{|}~]*[^\.]@[^\-][A-Za-z0-9\-\.]*[^\-]\.[A-Za-z][A-Za-z]+$"
				
																						// $$HEX22$$2704420435043d043804350420003f043504400432043e0433043e042000410442043e043b04310446043004$$ENDHEX$$
		do
			ls_AGENT_EMAIL = ""													//$$HEX23$$270438044104420438043c0420003f043504400435043c0435043d043d0443044e04200015043c0435043b043804$$ENDHEX$$
			ll_next_row = ll_next_row + 1
			la_AnyValue = myWorkBook.Sheets(1).Cells(ll_next_row, 1).Value
			if IsNull(la_AnyValue) then
				ls_AGENT_EMAIL = ""
			else
				ls_AGENT_EMAIL = string(la_AnyValue)
			end if
			if ls_AGENT_EMAIL = "Email" then
				// $$HEX14$$1f0435044004320430044f0420004104420440043e043a0430042000$$ENDHEX$$- $$HEX9$$3704300433043e043b043e0432043e043a04$$ENDHEX$$, $$HEX10$$3f0440043e043f04430441043a04300435043c04$$ENDHEX$$.

			elseif ls_AGENT_EMAIL <> "" then		//$$HEX19$$120420004104420440043e043a04350420003504410442044c04200015043c0435043b044f04$$ENDHEX$$, $$HEX12$$3f0440043e0432043504400438043c042000350433043e04$$ENDHEX$$.
				//$$HEX38$$23043104400430043b0420003804370420004804300431043b043e043d04300420003f0440043e043204350440043a04430420003f043504400432043e043904200042043e0447043a043804$$ENDHEX$$
				if Match(lower(trim(ls_AGENT_EMAIL)) , ls_Match) and Not Match(ls_AGENT_EMAIL, "[\.][\.]") and left(lower(trim(ls_AGENT_EMAIL)),1)<>'.' then
																				//ls_Status_Load = "OK!~r~n" + ls_AGENT_EMAIL
					li_Ret = 1
				else
																					//ls_Status_Load = "NO-NO-NO!~r~n" + ls_AGENT_EMAIL
					li_Ret = 0
				end if	
				myWorkBook.Sheets(1).Cells(ll_next_row, 2).Value = li_Ret
			else 																	//$$HEX19$$120420004104420440043e043a0435042000200015043c0435043b04380420003d0435044204$$ENDHEX$$
																					//$$HEX16$$1d0438044704350433043e0420003d0435042000340435043b04300435043c04$$ENDHEX$$.
				li_Ret = 0
			end if
		loop until IsNull(la_AnyValue)										//ls_AGENT_EMAIL = ""		//$$HEX13$$1f0443044104420430044f0420004104420440043e043a043004$$ENDHEX$$, $$HEX9$$15043c0435043b04380420003d0435044204$$ENDHEX$$, $$HEX13$$3f043e0440043004200032044b0445043e043404380442044c04$$ENDHEX$$.
		myoleobject.DisplayAlerts = False									//$$HEX24$$1e0442043a043b044e044704300435043c0420003f0440043504340443043f04400435043604340430043b043a044304$$ENDHEX$$, $$HEX41$$470442043e0431044b0420003f04350440043504370430043f0438044104300442044c0420004404300439043b04200041042000420430043a0438043c04200036043504200038043c0435043d0435043d04$$ENDHEX$$, $$HEX16$$350441043b04380420003e043d04200043043604350420003504410442044c04$$ENDHEX$$.
		myWorkBook.Save														//$$HEX36$$21043e044504400430043d0438043c042000320420004404300439043b043504200040043504370443043b044c044204320442044b0420003f0440043e043204350440043a043804$$ENDHEX$$.
		myoleobject.DisplayAlerts = True									//$$HEX24$$1e0442043a043b044e044704300435043c0420003f0440043504340443043f04400435043604340430043b043a044304$$ENDHEX$$, $$HEX41$$470442043e0431044b0420003f04350440043504370430043f0438044104300442044c0420004404300439043b04200041042000420430043a0438043c04200036043504200038043c0435043d0435043d04$$ENDHEX$$, $$HEX16$$350441043b04380420003e043d04200043043604350420003504410442044c04$$ENDHEX$$.
		myWorkBook.Close(False)
		myoleobject.quit														//$$HEX56$$150441043b04380420004d0442043e0433043e0420003d04350420004104340435043b04300442044c04200015041a04210415041b042c0420003e044104420430043d043504420441044f042000320420003f0440043e0446043504410441043004450420003a043e043c043f043004$$ENDHEX$$. DESTROY(myoleobject) $$HEX16$$37043404350441044c0420003d04350420003f043e043c043e04360435044204$$ENDHEX$$!
																					//myoleobject.disconnectobject
		DESTROY(myoleobject)
		return 0
	end if
end if
																			//$$HEX53$$1a043e043d043504460420003a043e0434043004200034043b044f04200042043504410442043e0440043e04320430043d0438044f042000320441044f043a043804450420004804420443043a0420003f0440044f043c0420003d04300420003f0440043e0434043504$$ENDHEX$$.

ls_path=Space(255)
ll_sign_elec_test = 0
ll_sign_elec_test2 = 0
ll_SHRResult=SHGetFolderPath(0,CSIDL_PERSONAL,0,0, ls_path)

																		//2024-11-07 $$HEX66$$1f0440043e043104430435043c042000400430043704400435044804380442044c0420003f043e043b044c0437043e0432043004420435043b044e04200032044b04310438044004300442044c0420003a043004420430043b043e043304200034043b044f04200032044b0433044004430437043a043804200030043a0442043e043204$$ENDHEX$$. $$HEX12$$1d043e0420003f043e043a0430042000410442043e043f04$$ENDHEX$$.
																		//ls_name_dir='u:\'
																		//if GetFolder("$$HEX23$$12044b0431043e04400420003f04430442043804200034043b044f04200032044b0433044004430437043a043804$$ENDHEX$$", ls_name_dir) <> 1 then return
																		//
ll_last_row = dw_list.GetRow()
																				//2020-10-27 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX74$$180437043c0435043d0438043b0420003a043e04340420003f0440043e043204350440043a04380420003d0430043b043804470438044f042000370430043f04380441043504390420003804200032044b04340435043b0435043d043d044b0445042000370430043f04380441043504390420003204200041043f04380441043a04350420003e0442044704510442043e043204$$ENDHEX$$.

																				//$$HEX28$$270438044204300435043c0420003a043e043b043804470435044104420432043e042000370430043f043804410435043904200032042000$$ENDHEX$$DW
ll_rowcount = dw_list.RowCount ()
																				//ll_rowcount = dw_list.GetRow()
																				//$$HEX5$$150441043b0438042000$$ENDHEX$$ll_rowcount = 0, $$HEX35$$37043d04300447043804420420003204200041043f04380441043a04350420003d043504420420003d04380420003e0434043d043e0439042000370430043f04380441043804$$ENDHEX$$
if ll_rowcount <= 0 then 
	If lb_custom_start Then //SYBASE-17479
		 inv_log.uf_writelog("$$HEX36$$1204200041043f04380441043a04350420003e0442044704510442043e04320420003d043504420420003d04380420003e0434043d043e0439042000370430043f04380441043804$$ENDHEX$$")
	Else	
		 MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX36$$1204200041043f04380441043a04350420003e0442044704510442043e04320420003d043504420420003d04380420003e0434043d043e0439042000370430043f04380441043804$$ENDHEX$$", StopSign!, OK!)
	End If 
	return 0
end if
																			//$$HEX5$$150441043b0438042000$$ENDHEX$$ll_rowcount > 0, $$HEX40$$37043d04300447043804420420003204200041043f04380441043a04350420003504410442044c04200045043e0442044f04200031044b0420003e0434043d0430042000370430043f04380441044c04$$ENDHEX$$.
																			//$$HEX37$$270438044204300435043c0420003d043e043c043504400420003f043504400432043e043904200032044b04340435043b0435043d043d043e0439042000370430043f04380441043804$$ENDHEX$$
ll_row = dw_list.GetSelectedRow(0)
ll_Selected = long(dw_list.describe("evaluate('sum( if(isselected(), 1, 0) for all)',1)"))
if ll_row <= 0 then 
																				//$$HEX7$$1f043e0420003804340435043504$$ENDHEX$$, $$HEX20$$350441043b043804200032044b04340435043b0435043d043d044b04450420003d04350442042000$$ENDHEX$$- $$HEX28$$37043d04300447043804420420003d04300434043e0420004004300431043e044204300442044c0420003f043e0420003204410435043c04$$ENDHEX$$, $$HEX27$$3d043e0420003f043e043a0430042000420430043a0420003d043504200031044304340435043c042000340435043b04300442044c04$$ENDHEX$$.
																				//$$HEX21$$20043004370420003d0438044704350433043e0420003d043504200032044b043104400430043b043804$$ENDHEX$$, $$HEX25$$37043d04300447043804420420003d0438044704350433043e042000380420003d0435042000340435043b04300435043c04$$ENDHEX$$!
																				//$$HEX33$$1204200041043f04380441043a04350420003504410442044c04200045043e0442044f04200031044b0420003e0434043d0430042000370430043f04380441044c04$$ENDHEX$$, $$HEX26$$3d043e0420003d043504420420003d04380420003e0434043d043e043904200032044b04340435043b0435043d043d043e043904$$ENDHEX$$, $$HEX22$$42043e04330434043004200031043504400451043c04200032044104350420004104420440043e043a043804$$ENDHEX$$.
																				//ll_row = ll_rowcount
																				//dw_list.SelectRow(0, True)
																				//ll_Selected = ll_rowcount
																				//li_Ret = dw_list.SelectRow ( 1, True )
																				//ll_row = dw_list.GetSelectedRow(0)
end if

if ll_row <= 0 then 
	MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX47$$1204200041043f04380441043a04350420003e0442044704510442043e04320420003d043504420420003d04380420003e0434043d043e043904200032044b04340435043b0435043d043d043e0439042000370430043f04380441043804$$ENDHEX$$", StopSign!, OK!)
	return 0
end if
																				//$$HEX48$$1e043f04350440043004460438044f0420003d0438043604350420003d043504200038043c04350435044204200041043c044b043b043004200034043b044f0420003c043d043e04330438044504200034043504390441044204320438043904$$ENDHEX$$, $$HEX24$$37043004470435043c04200045043e043404380442044c0420003f043e0420004104420440043e043a0430043c042000$$ENDHEX$$($$HEX10$$32044b04340435043b0435043d043d044b043c04$$ENDHEX$$), $$HEX11$$350441043b04380420003804450420003d0435044204$$ENDHEX$$?
																				//if ll_row <= 0 then ll_row = dw_list.GetRow()
																				
																				//Sybase-3021 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$.
																				//$$HEX31$$1f0440043e0432043504400438043c04200041043a043e043b044c043a043e0420004104420440043e043a04200032044b04340435043b0435043d043e04$$ENDHEX$$. $$HEX17$$150441043b043804200031043e043b043504350420003e0434043d043e0439042000$$ENDHEX$$- $$HEX32$$43044104420430043d043e04320438043c0420003f044004380437043d0430043a0420003f0440043e043f04430441043a04300420004104420440043e043a04$$ENDHEX$$, $$HEX10$$350441043b04380420003e0434043d0430042000$$ENDHEX$$- $$HEX44$$42043e04200031044304340435044204200041043f0440043004480438043204300442044c0420003f0440043e0434043e043b04360435043d0438043504200044043e0440043c04380440043e04320430043d0438044f04$$ENDHEX$$.
ib_scip_row_process = false
ib_scip_forming = false	
ll_next_row = dw_list.GetSelectedRow(ll_row)
if ll_next_row > 0 then
	ib_scip_row_process = true
	ib_scip_forming = false
																			//MessageBox('',string(ll_next_row))
else
	ib_scip_row_process = false
	ib_scip_forming = true
end if	
																			//$$HEX19$$270438044204300435043c04200032043804340420003e043f04350440043004460438043804$$ENDHEX$$
ls_action = ddlb_action.Text
if IsNull(ls_action) or LEN(ls_action) = 0 then return 0

lb_osago = (nvl(dw_list.GetItemString(1, "rep_com_type"), "") = "+")

																		//$$HEX27$$1f0440043e043204350440044f0435043c0420003f04400430043204300420003d04300420003e043f04350440043004460438044e04$$ENDHEX$$.
if  not (gnv_app.ib_admin_role or gnv_app.ib_operator_role or gnv_app.ib_form_report or lb_osago) and gnv_app.ib_b2b_role  & 
and  ( ls_action = '$$HEX21$$20043004410444043e0440043c04380440043e043204300442044c0420003e0442044704350442044b04$$ENDHEX$$' or ls_action = '$$HEX25$$12043e0437043d0430043304400430043604340435043d043804350420003c0435043d04350434043604350440043e043204$$ENDHEX$$' ) then
	MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX9$$1e043f04350440043004460438044f042000$$ENDHEX$$'" + UPPER(ls_action) + "' $$HEX9$$370430043f0440043504490435043d043004$$ENDHEX$$")
	return 0
end if
	
if  not (gnv_app.ib_admin_role   or gnv_app.ib_operator_role or gnv_app.ib_form_report or lb_osago) and gnv_app.ib_b2b_role  and gnv_app.ib_region_role  & 
and esf_iin( ls_action, {'$$HEX18$$1f043e04340442043204350440043404380442044c0420003e0442044704350442044b04$$ENDHEX$$',"$$HEX13$$21043d044f0442044c0420004104420430044204430441042000$$ENDHEX$$~"$$HEX11$$1f043e04340442043204350440043604340435043d04$$ENDHEX$$~" ", '$$HEX32$$180441043a043b044e044704380442044c0420003804370420004004350435044104420440043004200032044b043f043b0430044204200011041e0421042104$$ENDHEX$$',  '$$HEX35$$12043a043b044e044704380442044c0420003e044204470435044204200032042000400435043504410442044004200032044b043f043b0430044204200011041e0421042104$$ENDHEX$$'} ) then
	MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX9$$1e043f04350440043004460438044f042000$$ENDHEX$$'" + UPPER(ls_action) + "' $$HEX9$$370430043f0440043504490435043d043004$$ENDHEX$$")
	return 0
end if

//<!--	SYBASE-8168
If ( ls_action = "$$HEX21$$12044b0432043e04340420003e0442044704350442043e0432042000320420004404300439043b044b04$$ENDHEX$$" or  ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" and not (lb_diadoc or lb_LK)) and  cbx_xls.checked = false and  cbx_pdf.checked = false Then 
	MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX22$$1d043504200032044b043104400430043d04200044043e0440043c043004420420004404300439043b043004$$ENDHEX$$.") 
	Return 
End If
//-->

//SYBASE-17479
If lb_custom_start Then
	 inv_log.uf_writelog('$$HEX43$$12044b0420003404350439044104420432043804420435043b044c043d043e04200045043e044204380442043504200032044b043f043e043b043d04380442044c042000340435043904410442043204380435042000$$ENDHEX$$"' + Upper(ls_action) + '"')
Else
	if MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", '$$HEX43$$12044b0420003404350439044104420432043804420435043b044c043d043e04200045043e044204380442043504200032044b043f043e043b043d04380442044c042000340435043904410442043204380435042000$$ENDHEX$$"' + Upper(ls_action) + '"', Question!, YesNo!) <> 1 then return 0
End If

lb_retrieve = FALSE
lb_update = FALSE

w_frame_ag.SetMicroHelp("$$HEX17$$12044b043f043e043b043d044f044e04200034043504390441044204320438043504$$ENDHEX$$: " + ls_action)

							//$$HEX41$$1f043e04340433043e0442043e0432043a04300420003a04200032044b043f043e043b043d0435043d0438044e04200032044b043104400430043d043d043e04390420003e043f0435044004460438043804$$ENDHEX$$.
choose case ls_action
																			// SYBASE-17533 $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 26.08.2025  $$HEX38$$180441043a043b044e04470435043d043804350420003e044204470435044204300420003804370420004204300431043b04380446044b04200032044b043f043b0430044204200024042304$$ENDHEX$$
																			// SYBASE-17531 $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 05.09.2025  $$HEX40$$1f043e04320442043e0440043d043e043504200032043a043b044e04470435043d043804350420003e0442044704350442043004200032042000400435043504410442044004200011041e0421042104$$ENDHEX$$
	CASE "$$HEX32$$180441043a043b044e044704380442044c0420003804370420004004350435044104420440043004200032044b043f043b0430044204200011041e0421042104$$ENDHEX$$" , "$$HEX35$$12043a043b044e044704380442044c0420003e044204470435044204200032042000400435043504410442044004200032044b043f043b0430044204200011041e0421042104$$ENDHEX$$"
				Choose Case ls_action
					Case "$$HEX32$$180441043a043b044e044704380442044c0420003804370420004004350435044104420440043004200032044b043f043b0430044204200011041e0421042104$$ENDHEX$$"
						sProcess = 'exclude'									// $$HEX14$$12043804340420003e0431044004300431043e0442043a0438042000$$ENDHEX$$:    -- 'e' $$HEX4$$38043b0438042000$$ENDHEX$$'exclude' $$HEX4$$38043b0438042000$$ENDHEX$$'' - $$HEX17$$180441043a043b044e04470435043d043804350420003e0442044704350442043004$$ENDHEX$$
					Case "$$HEX35$$12043a043b044e044704380442044c0420003e044204470435044204200032042000400435043504410442044004200032044b043f043b0430044204200011041e0421042104$$ENDHEX$$"
						sProcess = 'include'									// $$HEX14$$12043804340420003e0431044004300431043e0442043a0438042000$$ENDHEX$$:    -- 'i' $$HEX4$$38043b0438042000$$ENDHEX$$'include' $$HEX4$$38043b0438042000$$ENDHEX$$'' - $$HEX17$$180441043a043b044e04470435043d043804350420003e0442044704350442043004$$ENDHEX$$
					Case Else
						sProcess = ''
				End Choose 
						
					lb_AutoCommit = sqlca.AutoCommit   
					DECLARE proc_ais_boss PROCEDURE FOR dbo.usp_ais_boss_pay_process
							  @rep_id			= :ll_rep_id						// ID $$HEX6$$3e0442044704510442043004$$ENDHEX$$
							, @sprocess			= :sProcess 					// $$HEX14$$12043804340420003e0431044004300431043e0442043a0438042000$$ENDHEX$$:    -- 'e' $$HEX4$$38043b0438042000$$ENDHEX$$'exclude' $$HEX4$$38043b0438042000$$ENDHEX$$'' - $$HEX17$$180441043a043b044e04470435043d043804350420003e0442044704350442043004$$ENDHEX$$
							, @debug			= 0								// $$HEX29$$24043b043004330420004004300431043e0442044b0420003204200040043504360438043c04350420003e0442043b04300434043a0438042000$$ENDHEX$$= 1 (0 - $$HEX12$$31043e04350432043e043904200040043504360438043c04$$ENDHEX$$)
							, @sReturnAction	= :sReturnAction	output	// $$HEX21$$12043e0437043204400430044904300435043c043e043504200034043504390441044204320438043504$$ENDHEX$$
							, @Msg				= :ls_msg 			output	// $$HEX19$$21043e043e043104490435043d043804350420003f0440043e04460435043404430440044b04$$ENDHEX$$
							, @iRc				= :ll_RC  			output	// $$HEX14$$1a043e043404200037043004320435044004480435043d0438044f04$$ENDHEX$$
				USING SQLCA;
				sqlca.AutoCommit = True
	case "$$HEX16$$12044b04320435044004380442044c0420004104420430044204430441042000$$ENDHEX$$~"$$HEX7$$1e043f043b043004470435043d04$$ENDHEX$$~" ", "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$~"$$HEX10$$1f0440043e0431043b0435043c043d044b043504$$ENDHEX$$~" "
	
			if ib_scip_row_process Then
				li_attach = MessageBox("$$HEX17$$1e0442043f044004300432043a04300420003a0443044004300442043e0440044304$$ENDHEX$$", "$$HEX40$$1e0442043f044004300432043b044f0442044c0420003e0434043d0438043c0420003f04380441044c043c043e043c042000410420003f04400438043a04400435043f043b0435043d04380435043c04$$ENDHEX$$?", Question!, YesNo!, 1)
			else	
				li_attach = 2
			end if	
			
			if li_attach = 1 Then
				lds_attachment  = create datastore	
				if ls_action = "$$HEX16$$12044b04320435044004380442044c0420004104420430044204430441042000$$ENDHEX$$~"$$HEX7$$1e043f043b043004470435043d04$$ENDHEX$$~" "  Then
					lds_attachment.DataObject = "d_attachment"
				else
					lds_attachment.DataObject = "d_attachment_problem"
				end if	
				lds_attachment.SetTransObject(sqlca)
			end if
			
			
	case "$$HEX21$$12044b0432043e04340420003e0442044704350442043e0432042000320420004404300439043b044b04$$ENDHEX$$", "$$HEX15$$1f043504470430044204300442044c0420003e0442044704350442044b04$$ENDHEX$$", "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF", "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel", '$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$'
	
																										//$$HEX54$$14043b044f042000320441043504450420004d0442043804450420003e043f0435044004460438043904200032044b0437044b04320430043504420441044f0420003e0434043d0430042000440443043d043a04460438044f04200032044b0433044004430437043a043804$$ENDHEX$$/$$HEX27$$44043e0440043c04380440043e04320430043d0438044f0420003e04420447043504420430042000320420004404300439043b042000$$ENDHEX$$Excel (uf_print)
																										
																										//$$HEX15$$1f043e04470435043c0443042000420430043a04200031044b043b043e04$$ENDHEX$$? $$HEX13$$150441043b043804200032044b0431044004300442044c042000$$ENDHEX$$"$$HEX15$$1f043504470430044204300442044c0420003e0442044704350442044b04$$ENDHEX$$" $$HEX2$$38042000$$ENDHEX$$li_copy_count > 0, $$HEX9$$42043e042000310443043404350442042000$$ENDHEX$$li_copy_count = -1, $$HEX15$$4d0442043e0420003d0435043f0440043004320438043b044c043d043e04$$ENDHEX$$!
																										//if ls_action = "$$HEX15$$1f043504470430044204300442044c0420003e0442044704350442044b04$$ENDHEX$$"  and li_copy_count <= 0 then	
																										//	li_copy_count = 1
																										//else
																										//	li_copy_count = -1
																										//end if
																										
																										//$$HEX12$$140435043b04300435043c04200038043d04300447043504$$ENDHEX$$.
																										//$$HEX7$$120420003e043a043d0435042000$$ENDHEX$$"$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$" $$HEX22$$470438044204300435043c04200037043d043004470435043d0438043504200020003f043e043b044f042000$$ENDHEX$$"$$HEX15$$1a043e043f043804390420003d04300420003f0435044704300442044c04$$ENDHEX$$" (em_copy.Text) $$HEX13$$320420003f043504400435043c0435043d043d0443044e042000$$ENDHEX$$li_copy_count
																										//$$HEX44$$4d0442043e0420003f043e043b0435042000370430043f043e043b043d044f043504420441044f04200037043d043004470435043d04380435043c0420003f043e04200043043c043e043b04470430043d0438044e042000$$ENDHEX$$= 2, $$HEX45$$3f043e043b044c0437043e0432043004420435043b044c0420003c043e043604350442042000350433043e0420003c0435043d044f0442044c042000320420003404380430043f04300437043e043d04350420003e0442042000$$ENDHEX$$1 $$HEX3$$34043e042000$$ENDHEX$$10 ($$HEX13$$410432043e04390441043204300420003f043e043b044f042000$$ENDHEX$$em_copy).
			

			if ls_action = "$$HEX15$$1f043504470430044204300442044c0420003e0442044704350442044b04$$ENDHEX$$"  then
				li_copy_count = Integer(em_copy.Text)									//$$HEX13$$14043b044f0420003e043f043504400430044604380438042000$$ENDHEX$$"$$HEX15$$1f043504470430044204300442044c0420003e0442044704350442044b04$$ENDHEX$$" $$HEX19$$470438044204300435043c0420004d0442043e04200037043d043004470430043d0438043504$$ENDHEX$$.
			else
																									//$$HEX5$$1204300436043d043e04$$ENDHEX$$! $$HEX29$$14043b044f04200034044004430433043804450420003e043f0435044004300446043804390420003804370420003e043a043d04300420002000$$ENDHEX$$"$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$" $$HEX26$$4704380441043b043e0420003a043e043f043804390420003d0435042000380433044004300435044204200040043e043b043804$$ENDHEX$$, $$HEX19$$3f043e044d0442043e043c0443042000410442043004320438043c0420003d043e043b044c04$$ENDHEX$$!.
																									//$$HEX9$$17043d043004470435043d04380435042000$$ENDHEX$$li_copy_count = -1 $$HEX58$$310443043404350442042000380441043f043e043b044c0437043e043204300442044c0441044f0420003f0440043804200032044b0437043e04320435042000440443043d043a0446043804380420003804370420003a043004400442043e0447043a04380420003e0442044704350442043004$$ENDHEX$$! 
				li_copy_count = 0		
			end if
			
			IF ls_action='$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel' then
				ll_cnt=0
				//$$HEX47$$3f0440043e0432043504400438043c0420003504410442044c0420003b0438042000430420003d043004410420003204200041043f04380441043a04350420003d0435043d04430436043d044b0435042000370430043f04380441043804$$ENDHEX$$
				DO WHILE (ll_row > 0)
					ls_rep_type 		= NVL(dw_list.GEtItemString(ll_row, "rep_type"), "")
					ls_agent_type 	= NVL(dw_list.GEtItemString(ll_row, "agent_type"),"")	
					IF (ls_rep_type<>'B' AND ls_rep_type<>'BS') AND (ls_agent_type <>'$$HEX6$$4e0440043b04380446043e04$$ENDHEX$$' AND ls_agent_type='$$HEX5$$1f0411041e042e041b04$$ENDHEX$$') THEN
						ll_cnt++	
					END IF
					ll_row = dw_list.GetSelectedRow(ll_row)
				LOOP	
																										//<!--	 Commented SYBASE-8431
																							//				IF ll_cnt>0 THEN
																							//					MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX66$$1404350439044104420432043804350420003f04400438043c0435043d0438043c043e04200042043e043b044c043a043e04200034043b044f0420003e0442044704350442043e04320420003f043e042000110440043e043a043504400430043c0420002e041b04200038042000110440043e043a043504400430043c04200018041f04$$ENDHEX$$")
																							//					return 0
																							//				END IF
																										//-->
			END IF
			
			if ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" or ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" then
																						//$$HEX4$$14043b044f042000$$ENDHEX$$ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" or ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" $$HEX27$$3d04300434043e04200041043e044504400430043d04380442044c042000380437043c0435043d0435043d0438044f04200032042000$$ENDHEX$$DW, $$HEX14$$350441043b04380420003e043d043804200031044304340443044204$$ENDHEX$$.
																						//$$HEX35$$1d043e042000340435043b04300442044c0420004d0442043e0420003d04300434043e04200034043b044f0420003a043004360434043e0433043e04200030043a0442043004$$ENDHEX$$, $$HEX18$$300420003d04350420003f043e0420003204410435043c04200041044004300437044304$$ENDHEX$$!
																						//lb_update = True	
			end if
			//$$HEX15$$21043e0437043404300451043c0420003e0431044a0435043a0442042000$$ENDHEX$$Excel. 
			lnv_golden = CREATE n_cst_golden
			li_res = lnv_golden.of_connect_excel( ls_error)
			if li_res <> 1 then
				MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", ls_error)
				return 0
			end if
																					//ls_path, 
																					//ls_path_create_exel = lnv_golden.inv_oleobject.DefaultFilePath()
			
	CASE '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$', '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$'
																							// SYBASE-14808 $$HEX58$$1e0442043f044004300432043a04300420003804200041043e044504400430043d0435043d04380435042000320420003f0430043f043a04430420003e0442044704350442043e04320420003f043e04200048044204300442043d044b043c0420003f0440043e04340430043204460430043c04$$ENDHEX$$
			ll_cnt=0 ;  ll_rowcount=0
			do while (ll_row > 0)
				ll_rowcount ++
				if nvl (dw_list.object.rep_type[ll_row],'') <> 'S' then ll_cnt++	
				ll_row = dw_list.GetSelectedRow (ll_row)
			loop	
			if ll_cnt > 0 then
				if ll_cnt = ll_rowcount then
																						// $$HEX24$$3d04350442042000370430043f04380441043504390420003f043e0420003f0440043e04340430043204460430043c04$$ENDHEX$$
					MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX9$$1e043f04350440043004460438044f042000$$ENDHEX$$'" + ls_action + "' $$HEX47$$3f04400438043c0435043d0438043c043004200042043e043b044c043a043e0420003a0420003e04420447043504420430043c0420003f043e04200048044204300442043d044b043c0420003f0440043e04340430043204460430043c04$$ENDHEX$$.", StopSign!)
					return 0
				else
																						// $$HEX29$$3d043504200042043e043b044c043a043e042000370430043f0438044104380420003f043e0420003f0440043e04340430043204460430043c04$$ENDHEX$$
					if MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", '$$HEX52$$21044004350434043804200032044b04340435043b0435043d043d044b04450420003e0442044704350442043e04320420003504410442044c0420003e0442044704350442044b0420003d04350420003f043e0420003f0440043e04340430043204460430043c04$$ENDHEX$$. '+ &
					    '$$HEX36$$220430043a043804350420003e0442044704350442044b0420003d04350420003104430434044304420420003e0442043f044004300432043b0435043d044b0420003d0430042000$$ENDHEX$$Email. $$HEX19$$1f0440043e0434043e043b043604300442044c0420003e0442043f044004300432043a044304$$ENDHEX$$?', Question!, YesNo!) <> 1 then return 0
				end if
			end if

																						// SYBASE-15837  ABogachenkov	25.12.2024	$$HEX47$$2804300431043b043e043d044b0420003f043804410435043c04200034043b044f0420003e0442043f044004300432043a04380420003e0442044704350442043e04320420003f043e0420003f0440043e04340430043204460430043c04$$ENDHEX$$
																						// $$HEX21$$320437044f0442044c04200038043704200041043f044004300432043e0447043d0438043a0430042000$$ENDHEX$$email $$HEX41$$34043b044f042000410431043e044004300420003a043e043f04380439042000320441043504450420003e0442043f044004300432043b044f0435043c044b04450420003f043804410435043c0409000900$$ENDHEX$$-->>
			
			select subject into :ls_renins_email from ref_seller_report_email where mail_type = -1 ;
			
			choose case sqlca.SQLcode
				case 100
					MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", '$$HEX14$$1204200041043f044004300432043e0447043d0438043a0435042000$$ENDHEX$$"$$HEX13$$2804300431043b043e043d044b0420003f043804410435043c04$$ENDHEX$$" $$HEX10$$3d043504200043043a043004370430043d042000$$ENDHEX$$Email $$HEX50$$34043b044f0420003a043e043f0438043904200040043004410441044b043b04300435043c044b04450420003e0442044704350442043e04320420003f043e04200048044204300442043d044b043c0420003f0440043e04340430043204460430043c04$$ENDHEX$$.', StopSign!)
					return 0
					
				case IS < 0
					MessageBox ("$$HEX9$$1e044804380431043a043004200011041404$$ENDHEX$$", '$$HEX52$$1e044804380431043a04300420001104140420003f044004380420003e04310440043004490435043d043804380420003a04200041043f044004300432043e0447043d0438043a04430420004804300431043b043e043d043e04320420003f043804410435043c04$$ENDHEX$$: ~n'+ &
								sqlca.SQLErrText, StopSign!)
					return 0
					
				case else
					// $$HEX6$$3d04300448043b0438042000$$ENDHEX$$
			end choose
			
																				// $$HEX41$$320437044f0442044c04200038043704200041043f044004300432043e0447043d0438043a0430042000420435043c044304200038042000420435043a044104420420003f04380441044c043c0430040900$$ENDHEX$$
			if ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' then
				ll_mailtype=0
			else
				ll_mailtype=1
			end if
			
			select subject, mail_body into :ls_mail_subject_tmpl, :ls_mail_body_tmpl
			  from ref_seller_report_email 
			 where mail_type = :ll_mailtype ;
			
			choose case sqlca.SQLcode
				case 100
					ls_text = '$$HEX14$$1204200041043f044004300432043e0447043d0438043a0435042000$$ENDHEX$$"$$HEX13$$2804300431043b043e043d044b0420003f043804410435043c04$$ENDHEX$$" $$HEX57$$3d04350420003d0430043904340435043d043004200038043d0444043e0440043c043004460438044f0420003f043e0420003e0442043f044004300432043a04350420003f044004350434043204300440043804420435043b044c043d043e0433043e0420003e0442044704350442043004$$ENDHEX$$.'
					if ll_mailtype = 1 then &
						ls_text = lnv_string.of_GlobalReplace (ls_text, "$$HEX16$$3f044004350434043204300440043804420435043b044c043d043e0433043e04$$ENDHEX$$", "$$HEX9$$380442043e0433043e0432043e0433043e04$$ENDHEX$$")
					MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", ls_text, StopSign!)
					return 0
					
				case IS < 0
					MessageBox ("$$HEX9$$1e044804380431043a043004200011041404$$ENDHEX$$", '$$HEX38$$1e044804380431043a04300420001104140420003f044004380420003e04310440043004490435043d043804380420003a04200041043f044004300432043e0447043d0438043a0443042000$$ENDHEX$$"$$HEX13$$2804300431043b043e043d044b0420003f043804410435043c04$$ENDHEX$$": ~n'+ &
								sqlca.SQLErrText, StopSign!)
					return 0
					
				case else
					// $$HEX6$$3d04300448043b0438042000$$ENDHEX$$
			end choose
			//   <<--
			
			ls_text = ls_action
			if ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' then
															// $$HEX30$$370430043f0440043e04410438043c04200034043004420443042000380442043e0433043e0432043e0433043e0420003e0442044704350442043004$$ENDHEX$$
				ls_text += "$$$HEX38$$23043a04300436043804420435042000340430044204430420003e0442043f044004300432043a0438042000380442043e0433043e0432043e0433043e0420003e0442044704350442043004$$ENDHEX$$:"		
			else
															// $$HEX29$$38043b043804200034043004420443042000380420003204400435043c044f04200041043e0433043b04300441043e04320430043d0438044f04$$ENDHEX$$
				ls_text += "$$$HEX48$$23043a0430043604380442043504200034043004420443042000380420003204400435043c044f0420003f044004350434043e0441044204300432043b0435043d0438044f04200041043e0433043b04300441043e04320430043d0438044f04$$ENDHEX$$:"
			end if
			
			OpenWithParm (w_date_request, ls_text)
			ls_date4mail = nvl (Message.StringParm, '')
			if ls_date4mail = '' then return 0
		
															// SYBASE-15837  -->>
			if ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' then
				ls_mail_body = lnv_string.of_GlobalReplace (ls_mail_body_tmpl, '|DATE_RESULT|', ls_date4mail)
														// $$HEX16$$41044204300442044304410420003e0442043f044004300432043a0438042000$$ENDHEX$$Email - $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$
				ls_send_state_new = 'P'
				
			else
				ls_mail_body = lnv_string.of_GlobalReplace (ls_mail_body_tmpl, '|TIME_AGREED|', mid (ls_date4mail, 13, 5))
				ls_mail_body = lnv_string.of_GlobalReplace (ls_mail_body, '|DATE_AGREED|', left (ls_date4mail, 10))
																				// $$HEX16$$41044204300442044304410420003e0442043f044004300432043a0438042000$$ENDHEX$$Email - $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$
				ls_send_state_new = 'F'
			end if
																				//		<<--	
																				//if ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' then ls_date4mail = left (ls_date4mail, 10)
																				//MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", ls_date4mail)
			
																				//$$HEX15$$21043e0437043404300451043c0420003e0431044a0435043a0442042000$$ENDHEX$$Excel. 
			lnv_golden = CREATE n_cst_golden
			li_res = lnv_golden.of_connect_excel (ls_error)
			if li_res <> 1 then
				MessageBox (ls_action, ls_error)
				return 0
			end if
			
	CASE '$$HEX29$$21043c0435043d043004200034043e0432043504400435043d043d043e0441044204380420003f043e0434043f043804410430043d0442043004$$ENDHEX$$'
																			//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
																			//Sybase-3417 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 01.04.2016 $$HEX1$$3304$$ENDHEX$$.
																			// $$HEX29$$21043c0435043d043004200034043e0432043504400435043d043d043e0441044204380420003f043e0434043f043804410430043d0442043004$$ENDHEX$$. $$HEX33$$1e0442043a0440044b043204300435043c0420003e043a043d043e04200032044b0431043e044004300420003f043e0434043f043804410430043d0442043e043204$$ENDHEX$$
			IF 1 =  lnv_sec.check_access( 'AIS_CHANGE_MASS_REPORT_SIGN', ls_error)  THEN 
				Open(w_sel_rep_sign)
				if IsValid(message ) then 
					 ldec_id_dover = dec(message.doubleparm)
																			// MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$",string(ldec_id_dover) )
				end if
				if ldec_id_dover < 1 then
					MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX29$$1e044804380431043a04300420003f043e043b044304470435043d0438044f04200034043e0432043504400435043d043d043e04410442043804$$ENDHEX$$")
					return 0
				else
					lb_update = true
				end if
			else
				MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX9$$1e043f04350440043004460438044f042000$$ENDHEX$$'" + UPPER(ls_action) + "' $$HEX9$$370430043f0440043504490435043d043004$$ENDHEX$$")
				return 0
			end if
			//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////


	CASE '$$HEX16$$20043004410448043804440440043e0432043a0430042000140412041e042304$$ENDHEX$$'	//SYBASE-10809 $$HEX35$$21043e043a0440043004490435043d043d0430044f04200040043004410448043804440440043e0432043a0430042000140412041e0423042000320420001004180421040900$$ENDHEX$$Gurin
		RETURN uf_extract_dvou()
	CASE "$$HEX17$$180437043c0435043d04380442044c042000320438043404200010043a0442043004$$ENDHEX$$"	
																					//SYBASE-13497 $$HEX11$$1c043e043b043e0447043d0438043a043e0432042000$$ENDHEX$$12.01.23 - 
																					//$$HEX9$$3f0440043e04320435044004380442044c04$$ENDHEX$$,$$HEX11$$470442043e0420003704300420003b044e0434043804$$ENDHEX$$
			/*																		//GetUserNameW( ls_nameu, 255) // $$HEX7$$3f043e043b043d043e0435042000$$ENDHEX$$W $$HEX3$$38043c044f04$$ENDHEX$$, $$HEX15$$3c043e043604350442042000410433043e043404380442044c0441044f04$$ENDHEX$$
			SELECT lower(suser_name()) INTO :ls_login FROM (select 1) T using sqlca;
			choose case ls_login  
			case 'kutyrek', 'serdyan', 'varenyu', 'ehktoir', 'ibogakov', 'agronsky', 'pamaeva', 'gurinev','khlebks', 'ymolochn','abogachenkov', &
				  'butorma', 'lacheek', 'karpool3', 'gorokni', 'dkolomiets' //SUPRT-12722 $$HEX35$$14043e04310430043204380442044c0420003f04400430043204300420003d043004200041043c0435043d0443042000420438043f043004200030043a044204300420002000$$ENDHEX$$ABogachenkov 07.04.2025
				// $$HEX8$$350441043b04380420004d0442043804$$ENDHEX$$, $$HEX19$$41043f0440043e044104380442044c0420004704350433043e04200045043e0442044f044204$$ENDHEX$$
				li_res = Messagebox('$$HEX19$$180437043c0435043d0435043d043804350420003204380434043004200030043a0442043004$$ENDHEX$$','$$HEX57$$12044b0420003404350439044104420432043804420435043b044c043d043e04200045043e0442043804420435042000380437043c0435043d04380442044c042000320438043404200030043a044204300420003d04300420004d043b0435043a04420440043e043d043d044b0439042000$$ENDHEX$$($$HEX2$$34043004$$ENDHEX$$) , $$HEX8$$310443043c04300436043d044b043904$$ENDHEX$$($$HEX3$$3d0435044204$$ENDHEX$$) , $$HEX7$$3e0442043c0435043d0430042000$$ENDHEX$$($$HEX9$$3d04350420003c0435043d044f0442044c04$$ENDHEX$$)',Question! &
				,YesNoCancel!,3)
			
				if li_res = 1 then //$$HEX11$$4d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$
					ll_be_sign_elec = 1
				elseif li_res = 2 then //$$HEX8$$310443043c04300436043d044b043904$$ENDHEX$$
					ll_be_sign_elec = 0
				else
					return 0
				end if
			case else //$$HEX10$$350441043b04380420003d043504200042043504$$ENDHEX$$
				MessageBox("", "$$HEX29$$1e04420441044304420441044204320443044e04420420003f04400430043204300420003d043004200034043504390441044204320438043504$$ENDHEX$$!", StopSign!)
				return 0
			end choose	
			*/
			
			//02.10.2025 - $$HEX1$$1404$$ENDHEX$$. $$HEX1$$1204$$ENDHEX$$. $$HEX8$$1a043e043b043e043c04380435044604$$ENDHEX$$. $$HEX43$$12044b043d043504410420003f0440043e043204350440043a04430420003d04300420003d0430043b043804470438043504200034043e044104420443043f043004200032042000440443043d043a04460438044e04$$ENDHEX$$. $$HEX19$$14043e0431043004320438043b0420003d043e0432044b04350420003f044004300432043004$$ENDHEX$$. (SYBASE-17228)
			select dbo.fn_check_change_report_elec_right() into :ll_access from (select 1 as 'c') t using sqlca;
			
			if ll_access = 1 then
				li_res = Messagebox('$$HEX19$$180437043c0435043d0435043d043804350420003204380434043004200030043a0442043004$$ENDHEX$$','$$HEX57$$12044b0420003404350439044104420432043804420435043b044c043d043e04200045043e0442043804420435042000380437043c0435043d04380442044c042000320438043404200030043a044204300420003d04300420004d043b0435043a04420440043e043d043d044b0439042000$$ENDHEX$$($$HEX2$$34043004$$ENDHEX$$) , $$HEX8$$310443043c04300436043d044b043904$$ENDHEX$$($$HEX3$$3d0435044204$$ENDHEX$$) , $$HEX7$$3e0442043c0435043d0430042000$$ENDHEX$$($$HEX9$$3d04350420003c0435043d044f0442044c04$$ENDHEX$$)',Question! &
				,YesNoCancel!,3)
			
				if li_res = 1 then //$$HEX11$$4d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$
					ll_be_sign_elec = 1
				elseif li_res = 2 then //$$HEX8$$310443043c04300436043d044b043904$$ENDHEX$$
					ll_be_sign_elec = 0
				else
					return 0
				end if
			else 
			    	MessageBox("", "$$HEX29$$1e04420441044304420441044204320443044e04420420003f04400430043204300420003d043004200034043504390441044204320438043504$$ENDHEX$$!", StopSign!)
				return 0
			end if
end choose

// $$HEX35$$1f0440043e043204350440044f0435043c0420003d0430043b043804470438043504200032044b043104400430043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$, $$HEX18$$350441043b043804200032044b043104400430043d043d044b04450420003d0435044204$$ENDHEX$$, $$HEX16$$31043504400451043c0420003204410435042000370430043f04380441043804$$ENDHEX$$.
ll_row = dw_list.GetSelectedRow(0)
if ll_row <= 0 then ll_row = dw_list.GetRow()
if ll_row <= 0 then return 0
ll_Rows_OK = 0
ll_Rows_bad = 0
SetPointer(HourGlass!)

//SYBASE-17479
If lb_custom_start = false Then 
	luo_progr = create n_cst_progressbar
	luo_progr.of_open('$$HEX10$$1f043e04360430043b0443043904410442043004$$ENDHEX$$, $$HEX9$$3f043e0434043e0436043404380442043504$$ENDHEX$$...' , '$$HEX12$$12044b043f043e043b043d044f043504420441044f042000$$ENDHEX$$"'+ls_action+'"'  , ll_Selected, True)
End If

//as_description

//$$HEX49$$1e0441043d043e0432043d043e0439042000460438043a043b0420003f043e0420003e0431044004300431043e0442043a0435042000370430043f043804410435043904200041043f04380441043a04300420003e0442044704510442043e043204$$ENDHEX$$.
ll_Current_row = 0
dw_list.setredraw( False )				// SYBASE-17782  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.  17.09.2025 $$HEX33$$14043b044f042000430441043a043e04400435043d0438044f0420003e0442043e04310440043004360435043d0438044f042000340430043d043d044b0445042000$$ENDHEX$$
DO WHILE (ll_row > 0)
	//SYBASE-17479
	If lb_custom_start = false Then 
		if luo_progr.of_stepit() <> 0 then exit
	End If	
	ll_Current_row = ll_Current_row + 1
	is_MicroHelp = "$$HEX8$$14043504390441044204320438043504$$ENDHEX$$: " + ls_action + ". $$HEX9$$2104420440043e043a043004200016212000$$ENDHEX$$" + string(ll_row) + " (" + string(ll_Current_row) + " $$HEX3$$380437042000$$ENDHEX$$" + string(ll_Selected) + ")."
	w_frame_ag.SetMicroHelp(is_MicroHelp)
	// $$HEX23$$270438044204300435043c0420003f043004400430043c043504420440044b0420003e0442044704510442043004$$ENDHEX$$
	ll_rep_id = dw_list.GetItemDecimal(ll_row, "rep_id")						//id $$HEX6$$3e0442044704510442043004$$ENDHEX$$
	ls_rep_com_type = dw_list.GEtItemString(ll_row, "rep_com_type") 	//
	ls_state = dw_list.GEtItemString(ll_row, "rep_state") 
	ls_state = nvl(ls_state, 'N')	//$$HEX18$$1104350441043f043e043b04350437043d0430044f0420004104420440043e043a043004$$ENDHEX$$, $$HEX50$$420430043a0420003a0430043a0420003d043504200034043e043b0436043d043e04200031044b0442044c042000320420004204300431043b0438044604350420003e0442044704510442043e043204200037043d043004470435043d0438044f042000$$ENDHEX$$NULL. 
	li_rep_trans = nvl(dw_list.GetItemDecimal(ll_row, "rep_trans"), 0)
	ls_rep_type = NVL(dw_list.GEtItemString(ll_row, "rep_type"), "")
	ls_name =  NVL( dw_list.GEtItemString(ll_row, "middleman_name"), '')  + ", $$HEX3$$3e0442044704$$ENDHEX$$.$$HEX1$$1621$$ENDHEX$$" +NVL(dw_list.GEtItemString(ll_row, "rep_number")  , '$$HEX1$$3104$$ENDHEX$$/$$HEX1$$3d04$$ENDHEX$$')
	is_name_rep = ls_name
	ls_rep_number = NVL (dw_list.object.rep_number[ll_row], "$$HEX11$$1e044204410443044204410442043204430435044204$$ENDHEX$$")  
	ll_flag_official = nvl(dw_list.GetItemDecimal(ll_row, "flag_official"),0)
	
	//SYBASE-3334 PolusVl 12.05.2016
	ls_cdp = NVL(dw_list.GEtItemString(ll_row, "cdp_key"), "")
	ls_entity_name = NVL( dw_list.GEtItemString(ll_row, "middleman_name"), '')
	
	ld_req_id = nvl(dw_list.GetItemDecimal(ll_row, "req_id"), 0)
	ld_entity_id = nvl(dw_list.GetItemDecimal(ll_row, "entity_id"), 0)
	ls_external_number = nvl(dw_list.GetItemString(ll_row, "external_number"), "")
	ldt_create_date	 =	dw_list.GetItemDateTime( ll_row, 'create_date' ) 										//$$HEX20$$1404300442043004200041043e043704340430043d0438044f0420003e0442044704350442043004$$ENDHEX$$
	ls_send_state = nvl(dw_list.GetItemString(ll_row, "send_state"), "N")
	if trim(ls_send_state) = "" then ls_send_state = "N"
	ls_agent_type = dw_list.GEtItemString(ll_row, "agent_type")												//$$HEX14$$220438043f0420003f043e0441044004350434043d0438043a043004$$ENDHEX$$
	ls_cdp_key = Nvl( dw_list.GetItemString( ll_row, 'cdp_key' ), '' )											//$$HEX16$$1d043e043c0435044004200034043e043a0443043c0435043d04420430042000$$ENDHEX$$CDP
	ll_sign_elec = Nvl(dw_list.GetItemNumber(ll_row, "sign_elec"), 0)											//$$HEX20$$1f044004380437043d0430043a04200043044104420430043d043e0432043a04380420002d041f04$$ENDHEX$$
	ld_ag_id = nvl(dw_list.GetItemDecimal(ll_row, "rep_ag_id"), 0)											//ag_id $$HEX18$$34043e0433043e0432043e044004300420003204200041043f04380441043a0435042000$$ENDHEX$$(dw_list), $$HEX17$$320420003e044204470435044204350420003f043e043b044f0420003d0435044204$$ENDHEX$$
	ld_mis_ag_id = nvl(dw_list.GetItemDecimal(ll_row, "ag_id"), 0)	 										//mis_ag_id $$HEX23$$34043e0433043e0432043e04400430042000320420003e044204470435044204350420003f043e043b0435042000$$ENDHEX$$rep_ag_id
	li_export_status_OSS = nvl(dw_list.GetItemNumber(ll_row, "export_status"), 0)						//$$HEX21$$21044204300442044304410420004d043a0441043f043e044004420430042000320420001e0421042104$$ENDHEX$$
	ls_send_path = NVL(dw_list.GEtItemString(ll_row, "send_path"), "")										//$$HEX15$$1f04430442044c04200041043e044504400430043d0435043d0438044f04$$ENDHEX$$
	li_reestr_type_id = NVL(dw_list.GEtItemNumber(ll_row, "reestr_type_id"), 0)							//$$HEX16$$1f043e043b0435042000220438043f0420004004350435044104420440043004$$ENDHEX$$
	lb_diadoc = lower(NVL(dw_list.GEtItemString(ll_row, "doc_issue_place"), "")) = "$$HEX6$$34043804300434043e043a04$$ENDHEX$$"			// $$HEX20$$3e0442043f044004300432043a04300420003204200014043804300434043e043a04200014041004$$ENDHEX$$/$$HEX4$$3d04350442042000$$ENDHEX$$- True/false
	lb_LK = lower(NVL(dw_list.GEtItemString(ll_row, "doc_issue_place"), "")) = "$$HEX14$$3b04380447043d044b04390420003a043004310438043d0435044204$$ENDHEX$$"	// $$HEX28$$3e0442043f044004300432043a0430042000320420001b04380447043d044b04390420003a043004310438043d0435044204200014041004$$ENDHEX$$/$$HEX4$$3d04350442042000$$ENDHEX$$- True/false
	
																																// SYBASE-18912  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 27.05.2026
	li_boss_req = NVL(dw_list.GEtItemNumber(ll_row, "boss_req"), 0)
	li_Boss_status = NVL(dw_list.GEtItemNumber(ll_row, "boss_state"), 0)
	
	
	//ld_subj_id	
	ls_Status_Load = ""	// $$HEX52$$12043d043004470430043b0435042000470438044104420438043c0420004104420440043e043a04430420003a043e043c043c0435043d0442043004400438044f04200034043b044f0420003a043004360434043e0433043e0420003e0442044704350442043004$$ENDHEX$$.
																									// $$HEX40$$370430043f0440043e04410438043c04200038043704200011041404200030043a044204430430043b044c043d044b04350420004104420430044204430441044b0420003e0442044704350442043004$$ENDHEX$$, $$HEX2$$41043c04$$ENDHEX$$. dbo.fn_get_rep_avalible_now (:ll_rep_id,:ll_sign_elec) $$HEX4$$3d04380436043504$$ENDHEX$$
																									// $$HEX31$$37043404350441044c0420004d0442043e0420004104340435043b04300442044c0420003f0440043004320438043b044c043d0435043504200020002000$$ENDHEX$$SYBASE-14808 12.11.2024
	select rep_state, isnull(send_state,'N') into :ls_state, :ls_send_state
     from ais_report where rep_id = :ll_rep_id;
	if sqlca.SQLcode <> 0 then
																									// $$HEX28$$3f043e043a043004200032043c043504410442043e0420003e0431044004300431043e0442043a04380420003e044804380431043e043a04$$ENDHEX$$
		ls_state = dw_list.object.rep_state[ll_row]
		ls_send_state = nvl (dw_list.object.send_state[ll_row], 'N')
	end if
	
																								//----------------------------------------------------------------------------------------------------------------
																								// SYBASE-16145 20.02.2025 $$HEX8$$1a043e043b043e043c04380435044604$$ENDHEX$$
																								//----------------------------------------------------------------------------------------------------------------
	SELECT cash_flow_code INTO :ls_cash_flow_code_dvou FROM ais_report WHERE rep_id = :ll_rep_id;
	
																								//----------------------------------------------------------------------------------------------------------------
																								// SYBASE-3330 $$HEX20$$11043b043e043a04380440043e0432043a043004200032044b043f043b043004420420001a041204$$ENDHEX$$
																								// 			//SYBASE-14808 $$HEX20$$34043e043104300432043b0435043d043e0420001e0442043f04400430043204380442044c042000$$ENDHEX$$Email 
																								//----------------------------------------------------------------------------------------------------------------
	IF ( ls_action = "$$HEX18$$1f043e04340442043204350440043404380442044c0420003e0442044704350442044b04$$ENDHEX$$" and ls_state = 'N')  & 
		or ( ls_action = "$$HEX13$$21043d044f0442044c0420004104420430044204430441042000$$ENDHEX$$~"$$HEX11$$1f043e04340442043204350440043604340435043d04$$ENDHEX$$~" " and ls_state  = 'A')  & 
		or ls_action =  "$$HEX21$$12044b0432043e04340420003e0442044704350442043e0432042000320420004404300439043b044b04$$ENDHEX$$"  or ls_action =  "$$HEX15$$1f043504470430044204300442044c0420003e0442044704350442044b04$$ENDHEX$$" &
		or ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF' or ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel' &
		or ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' or ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$' &
		or ls_action = '$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$' &
	THEN
		 
			li_res = uf_check_closed_period(ll_rep_id, -1, ls_error)
			IF li_res  = -1 and gnv_app.ib_admin_role THEN
				IF MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", ls_error +  '~r$$HEX10$$1f043e0441044004350434043d0438043a042000$$ENDHEX$$= ' + ls_name + '~r~n'	 + 	&
													'$$HEX21$$1404300442043004200041043e043704340430043d0438044f0420003e04420447043504420430042000$$ENDHEX$$= ' + String( ldt_create_date, 'dd.mm.yyyy' ) + & 
													"~r~r$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?", Question!, YesNo!) <> 1 THEN Exit	//Return //$$HEX27$$21043d043004470430043b04300420003d04300434043e04200032044b043904420438042000380437042000460438043a043b043004$$ENDHEX$$, Return $$HEX5$$3f043e0442043e043c04$$ENDHEX$$
			ELSEIF li_res < 0 THEN
				 MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", ls_error +  '~r$$HEX10$$1f043e0441044004350434043d0438043a042000$$ENDHEX$$= ' + ls_name + '~r~n'	 + 	&
													'$$HEX21$$1404300442043004200041043e043704340430043d0438044f0420003e04420447043504420430042000$$ENDHEX$$= ' + String( ldt_create_date, 'dd.mm.yyyy' ) + & 
													"~r~r$$HEX30$$12044b043f043e043b043d0435043d043804350420003e043f0435044004300446043804380420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$", Exclamation!) 
																					//RETURN
				 li_Ret = 1
				 Exit																//$$HEX27$$21043d043004470430043b04300420003d04300434043e04200032044b043904420438042000380437042000460438043a043b043004$$ENDHEX$$, Return $$HEX5$$3f043e0442043e043c04$$ENDHEX$$
			END IF
	END IF
	//----------------------------------------------------------------------------------------------------------------
	if ls_cash_flow_code_dvou <> '378' and ls_action = '$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$' then
																					// SYBASE-17221  $$HEX60$$14043e044004300431043e0442043a043004200038043d044204350440044404350439044104300420003e0442044704350442043e043204200034043b044f0420004304470435044204300420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e04320420002000$$ENDHEX$$ABogachenkov 24.07.2025
																					// $$HEX32$$3d04350420003c043e044204380432043004460438043e043d043d044b043504200030043a0442044b0420003f0440043e043f04430441043a04300435043c04$$ENDHEX$$
		goto _end_choose
	end if
	if ls_cash_flow_code_dvou = '378' and &
	   (   ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel' &
		 or ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF' &
		 or ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' &
		 or ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$' &
		 or ls_action = '$$HEX16$$20043004410448043804440440043e0432043a0430042000140412041e042304$$ENDHEX$$' &
		 or ls_action = '$$HEX25$$12043e0437043d0430043304400430043604340435043d043804350420003c0435043d04350434043604350440043e043204$$ENDHEX$$' &
		 or ls_action = "$$HEX23$$1f0440043e04320435044004380442044c0420004d043a0441043f043e04400442042000320420001e0421042104$$ENDHEX$$") &
   then
																					// SYBASE-17221  $$HEX60$$14043e044004300431043e0442043a043004200038043d044204350440044404350439044104300420003e0442044704350442043e043204200034043b044f0420004304470435044204300420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e04320420002000$$ENDHEX$$ABogachenkov 25.07.2025
																					// $$HEX39$$34043b044f0420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e04320420004d0442043e0420003d04350420004004300431043e044204300435044204$$ENDHEX$$
		goto _end_choose
	end if
	
	CHOOSE CASE ls_action													// SYBASE-17533 $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 26.08.2025  $$HEX38$$180441043a043b044e04470435043d043804350420003e044204470435044204300420003804370420004204300431043b04380446044b04200032044b043f043b0430044204200024042304$$ENDHEX$$
																					// SYBASE-17531 $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 05.09.2025  $$HEX40$$1f043e04320442043e0440043d043e043504200032043a043b044e04470435043d043804350420003e0442044704350442043004200032042000400435043504410442044004200011041e0421042104$$ENDHEX$$
		CASE "$$HEX32$$180441043a043b044e044704380442044c0420003804370420004004350435044104420440043004200032044b043f043b0430044204200011041e0421042104$$ENDHEX$$", "$$HEX35$$12043a043b044e044704380442044c0420003e044204470435044204200032042000400435043504410442044004200032044b043f043b0430044204200011041e0421042104$$ENDHEX$$"	
				
				ls_msg = ''; ll_RC = 0; b_Ok = False
				
				if Not this.event ue_check_boss( ll_row, ls_msg, False ) then 
					dw_list.SetItem(ll_row, "oper_info", ls_msg)
					dw_list.accepttext( )
					ll_Rows_Bad++
					ll_row = dw_list.GetSelectedRow(ll_row)
					Continue
				End if
				
				EXECUTE proc_ais_boss; 
				
				if SQLCA.sqlcode = 0 then
						FETCH proc_ais_boss INTO :sReturnAction, :ls_msg, :ll_RC; 
						
						if SQLCA.sqlcode = 0 then
							b_Ok = ll_RC = 0
						End if
				Else		
						ls_msg = nvl(SQLCA.sqlerrtext, String( SQLCA.sqlcode ) + nvl( '   ' +  String( SQLCA.sqldbcode ), '' ) )
				End if
				if b_Ok then
					ll_Rows_OK++
					if Left(sReturnAction, 11 ) =   'boss_req = ' then
						if mid( sReturnAction, 12, 1 ) = '0' then
							dw_list.SetItem(ll_row, "boss_req", 0)
						Else
							dw_list.SetItem(ll_row, "boss_req", 1)
						End if
						dw_list.setitemstatus( ll_row, "boss_req", Primary!, NotModified! )
						
						if  Mid(sReturnAction, 14, 6 ) =  'state=' then
							dw_list.SetItem(ll_row, "boss_state", Long( Mid(sReturnAction, 20, 5 ) ) )
							dw_list.setitemstatus( ll_row, "boss_state", Primary!, NotModified! )
						End if
						SQLCA.of_commit( )
					End if

				Else
					ll_Rows_Bad++
					SQLCA.of_rollback( )
				End if
				If ls_msg <> '' then
					ls_Status_Load = Left (ls_msg, 1024)
					dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)	//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
				End if

		CASE "$$HEX18$$1f043e04340442043204350440043404380442044c0420003e0442044704350442044b04$$ENDHEX$$"
			li_Ret = 0
			lb_update = False
			ls_error = ""
																					//$$HEX59$$1f0440043e043204350440044f0435043c0420003d0430043b04380447043804350420003f0440043004320420003f043e043b044c0437043e0432043004420435043b044f0420003d04300420003f043e04340442043204350440043604340435043d043804350420003e0442044704510442043004$$ENDHEX$$.
			if left(ls_rep_type,1) = "A" and not (gnv_app.ib_admin_role or gnv_app.ib_form_report)   then
				if ls_rep_com_type <> "+" then
					MessageBox('$$HEX3$$100418042104$$ENDHEX$$2','$$HEX48$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d043004200040043504340430043a044204380440043e04320430043d043804350420003e0442044704350442043004$$ENDHEX$$')
					ls_Status_Load = '$$HEX48$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d043004200040043504340430043a044204380440043e04320430043d043804350420003e0442044704350442043004$$ENDHEX$$'
					li_Ret = 1
				end if
			end if
			li_Ret = lnv_sec.check_access( 'AIS_IGNORE_CDP',  ls_error)
			li_Ret = 0
			ls_error = ""
																		//$$HEX52$$1f043e0441043a043e043b044c043a04430420003e0431044004300431043e0442043a04300420003f0440043e043804410445043e0434043804420420003f043e04200041043f04380441043a04430420003e0442044704510442043e0432042000380437042000$$ENDHEX$$DW, $$HEX26$$30042000380445042000420430043c0420003c043e0436043504420420003e04470435043d044c0420003c043d043e0433043e04$$ENDHEX$$, $$HEX10$$42043e0420003d0435042000440430043a044204$$ENDHEX$$, $$HEX63$$470442043e0420003a0420003c043e043c0435043d0442044304200032044b043f043e043b043d0435043d0438044f0420003e043f043504400430044604380438042000410420003e0442044704510442043e043c0420003d0438044704350433043e0420003d04350420003f0440043e04380437043e0448043b043e04$$ENDHEX$$.
																		//$$HEX46$$1f04350440043504470438044204300435043c04200038043704200011041404200041044204300442044304410420003e043104400430043104300442044b043204300435043c043e0433043e0420003e0442044704510442043004$$ENDHEX$$.
																		//ls_state_cur
			SELECT r.rep_state, IsNull(r.sign_elec, 0), IsNull(r.cdp_key, '') INTO :ls_state_cur, :ll_sign_elec, :ls_cdp_key FROM dbo.ais_report r WHERE r.rep_id = :ll_rep_id USING SQLCA;
			ls_state_new = ls_state_cur
																		//$$HEX37$$14043b044f042000410442043004420443044104300420001d043e0432044b04390420003f0440043e043204350440044f0435043c042000320438043404200010043a04420430042000$$ENDHEX$$- $$HEX16$$350441043b04380420002d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$, $$HEX19$$3f043e04340442043f043504400436043404300442044c0420003d0435043b044c0437044f04$$ENDHEX$$! 
																		//IF (ls_state = "N" or ls_state = "S") and li_Ret = 0 THEN
			// 10.06.2026 - $$HEX1$$1404$$ENDHEX$$. $$HEX1$$1204$$ENDHEX$$. $$HEX8$$1a043e043b043e043c04380435044604$$ENDHEX$$. $$HEX39$$21043d044f043b0420003e043304400430043d043804470435043d0438044f04200034043b044f04200030043a0442043e04320420004004300437043d043e0433043b0430044104380439042000$$ENDHEX$$(SYBASE-19358)
			IF (ls_state_cur = "N" or ls_state_cur = "S" or ls_rep_com_type = 'R' and ls_state_cur = 'D') and li_Ret = 0 THEN
				ll_sign_elec_test = ll_sign_elec
				// 10.06.2026 - $$HEX1$$1404$$ENDHEX$$. $$HEX1$$1204$$ENDHEX$$. $$HEX8$$1a043e043b043e043c04380435044604$$ENDHEX$$. $$HEX39$$21043d044f043b0420003e043304400430043d043804470435043d0438044f04200034043b044f04200030043a0442043e04320420004004300437043d043e0433043b0430044104380439042000$$ENDHEX$$(SYBASE-19358)
				if ll_sign_elec_test = 1 and not(ls_rep_com_type = 'R' and ls_state_cur = 'D') then
																				//MessageBox( '$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$','$$HEX20$$1f043e04340442043204350440043604340435043d043804350420003e0442044704350442043004$$ENDHEX$$-$$HEX14$$30043a04420430042000370430043f0440043504490435043d043e04$$ENDHEX$$, $$HEX28$$3e0442044704350442042000410420004d043b0435043a04420440043e043d043d043e04390420003f043e0434043f04380441044c044e04$$ENDHEX$$!~r~n' 	+ 	&
																				//				  '$$HEX10$$1f043e0441044004350434043d0438043a042000$$ENDHEX$$= ' + ls_name + '~r~n'					+ 	&
																				//				  '$$HEX21$$1404300442043004200041043e043704340430043d0438044f0420003e04420447043504420430042000$$ENDHEX$$= ' + String( ldt_create_date, 'dd.mm.yyyy' ) )
					ls_Status_Load = "$$HEX33$$1f043e04340442043204350440043604340435043d043804350420004d043b0435043a04420440043e043d043d043e0433043e0420003e0442044704350442043004$$ENDHEX$$-$$HEX22$$30043a0442043004200032044004430447043d0443044e042000370430043f0440043504490435043d043e04$$ENDHEX$$. $$HEX45$$10043a044204200034043e043b04360435043d04200031044b0442044c0420003f043e0434043f043804410430043d0420004d043b0435043a04420440043e043d043d043e04390420003f043e0434043f04380441044c044e04$$ENDHEX$$!"
																				//ll_row = dw_list.GetSelectedRow(ll_row)
																				//CONTINUE
																				//Return
					li_Ret = 1
					if lb_debug then
						ll_RC = MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$. $$HEX8$$14043504390441044204320438043504$$ENDHEX$$.", ls_name + "~r" + ls_Status_Load + "~r~r" + & 
									"$$HEX21$$12043a043b044e04470451043d04200040043504360438043c0420003e0442043b04300434043a043804$$ENDHEX$$! $$HEX37$$12044b0420003c043e04360435044204350420003f043e04340442043204350440043404380442044c0420004d043b0435043a04420440043e043d043d044b043904200030043a044204$$ENDHEX$$.~r~r$$HEX31$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504200034043504390441044204320438044f042000$$ENDHEX$$'" + ls_action + "'?", Question!, YesNo!)
						if ll_RC = 1 then
							ll_sign_elec_test = 0							//$$HEX10$$140435043b04300435043c042000320438043404$$ENDHEX$$, $$HEX35$$470442043e04200030043a0442042000310443043c04300436043d044b0439042000380420003f043e043404420432043504400436043404300435043c042000350433043e04$$ENDHEX$$.
							ll_RC = 0
							li_Ret = 0
						end if
					end if
				end if
				// 10.06.2026 - $$HEX1$$1404$$ENDHEX$$. $$HEX1$$1204$$ENDHEX$$. $$HEX8$$1a043e043b043e043c04380435044604$$ENDHEX$$. $$HEX39$$21043d044f043b0420003e043304400430043d043804470435043d0438044f04200034043b044f04200030043a0442043e04320420004004300437043d043e0433043b0430044104380439042000$$ENDHEX$$(SYBASE-19358)
				if ll_sign_elec_test = 0 or ls_rep_com_type = 'R' and ls_state_cur = 'D' then
																												// SYBASE-2582 $$HEX17$$1f0440043e043204350440043a04300420003d0430043b043804470438044f042000$$ENDHEX$$CDP
					ls_agent_type = dw_list.GEtItemString(ll_row, "agent_type")				//$$HEX14$$220438043f0420003f043e0441044004350434043d0438043a043004$$ENDHEX$$
																												//$$HEX9$$17043d043004470435043d04380435042000$$ENDHEX$$ls_cdp_key $$HEX32$$3c044b04200043043604350420003f0440043e0447043804420430043b043804200032042000370430043f0440043e0441043504200038043704200011041404$$ENDHEX$$.
																												//ls_cdp_key =	Nvl( dw_list.GetItemString( ll_row, 'cdp_key' ), '' ) //$$HEX16$$1d043e043c0435044004200034043e043a0443043c0435043d04420430042000$$ENDHEX$$CDP
					If (ls_rep_type <> 'S' and ls_agent_type <> '$$HEX7$$4404380437043b04380446043e04$$ENDHEX$$') and ls_cdp_key = '' and lnv_sec.check_access( 'AIS_IGNORE_CDP',  ls_error) < 0 Then
																												//MessageBox( '$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$','$$HEX20$$1f043e04340442043204350440043604340435043d043804350420003e0442044704350442043004$$ENDHEX$$-$$HEX14$$30043a04420430042000370430043f0440043504490435043d043e04$$ENDHEX$$, $$HEX10$$3d043504420420003a043b044e04470430042000$$ENDHEX$$CDP~r~n' 	+ 	&
																												//				  '$$HEX10$$1f043e0441044004350434043d0438043a042000$$ENDHEX$$= ' + ls_name + '~r~n'					+ 	&
																												//				  '$$HEX21$$1404300442043004200041043e043704340430043d0438044f0420003e04420447043504420430042000$$ENDHEX$$= ' + String( ldt_create_date, 'dd.mm.yyyy' ) )
						ls_Status_Load = ls_Status_Load + "$$HEX20$$1f043e04340442043204350440043604340435043d043804350420003e0442044704350442043004$$ENDHEX$$-$$HEX14$$30043a04420430042000370430043f0440043504490435043d043e04$$ENDHEX$$, $$HEX10$$3d043504420420003a043b044e04470430042000$$ENDHEX$$CDP."
																												//'$$HEX20$$1f043e04340442043204350440043604340435043d043804350420003e0442044704350442043004$$ENDHEX$$-$$HEX14$$30043a04420430042000370430043f0440043504490435043d043e04$$ENDHEX$$, $$HEX10$$3d043504420420003a043b044e04470430042000$$ENDHEX$$CDP~r~n' + &
																											  //'$$HEX10$$1f043e0441044004350434043d0438043a042000$$ENDHEX$$= ' + ls_name + '~r~n'	+ 	&
																											  //'$$HEX21$$1404300442043004200041043e043704340430043d0438044f0420003e04420447043504420430042000$$ENDHEX$$= ' + String( ldt_create_date, 'dd.mm.yyyy' )
						li_Ret = 1
						//Return
					End If
					
																					//$$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 26.11.2011 $$HEX1$$3304$$ENDHEX$$. Sybase-722	 Sybase-994 24.04.2012 $$HEX1$$3304$$ENDHEX$$.
																					//$$HEX54$$1f043e04340442043204350440043404380442044c0420003e0442044704350442044b042000310440043e043a04350440043e04320420003c043e0436043d043e04200042043e043b044c043a043e042000410420003f043e0434043f043804410430043d0442043e043c04$$ENDHEX$$
					if li_Ret = 0 then
						ls_error = ""		//$$HEX15$$150441043b0438042000320441045104200045043e0440043e0448043e04$$ENDHEX$$, $$HEX15$$470438044104420438043c042000420435043a0441044204200032042000$$ENDHEX$$ls_error $$HEX7$$3f043e0441043b04350420002000$$ENDHEX$$lnv_sec.check_access( 'AIS_IGNORE_CDP',  ls_error)
						if left(ls_rep_type,1) = "B"  and nvl(dw_list.object.id_dover[ll_row], -1) = -1 then
																					//MessageBox( '$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$','$$HEX68$$180437043c0435043d0435043d04380435042000410442043004420443044104300420003e0442044704350442043004200032043e0437043c043e0436043d043e04200042043e043b044c043a043e0420003f0440043804200043043a043004370430043d043804380420003f043e0434043f043804410430043d04420430042000130420042104$$ENDHEX$$!')
							ls_Status_Load = ls_Status_Load + '$$HEX76$$180437043c0435043d0435043d04380435042000410442043004420443044104300420003e04420447043504420430042000310440043e043a04350440043004200032043e0437043c043e0436043d043e04200042043e043b044c043a043e0420003f0440043804200043043a043004370430043d043804380420003f043e0434043f043804410430043d04420430042000130420042104$$ENDHEX$$!'
							li_Ret = 1
																						//Return  
						end if  
					end if					
					if li_Ret = 0 then
																					//if nvl(dw_list.GetItemDecimal(ll_row, "export_status"), 0) <> 0 then
						if li_export_status_OSS <> 0 then
																					//if MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", ls_name + "~r$$HEX32$$1d043504200037043004320435044004480435043d0420004d043a0441043f043e044004420420003e04420447043504420430042000320420001e0421042104$$ENDHEX$$. $$HEX20$$180437043c0435043d0435043d043804350420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$.~r~r" + & 
																					//				"$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?", Question!, YEsNo!) <> 1 then EXIT
							ls_Status_Load = ls_Status_Load + " $$HEX32$$1d043504200037043004320435044004480435043d0420004d043a0441043f043e044004420420003e04420447043504420430042000320420001e0421042104$$ENDHEX$$. $$HEX20$$180437043c0435043d0435043d043804350420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$."
							li_Ret = 1
						else
																				//$$HEX48$$1f0440043e043204350440043a04300420003e044204470451044204300420003d0430042000410443043c043c04430420003e0442044704420451043004200038042000410443043c043c04430420003a043e043c0438044104410438043904$$ENDHEX$$.
							if ls_cash_flow_code_dvou = '378' then
																				// $$HEX21$$3c043e0436043d043e0420003f0440043e04320435044004380442044c04200038042000420430043a04$$ENDHEX$$: pos ('MQY', nvl (ls_rep_com_type, ' ')) > 0
																				// SYBASE-17221  $$HEX60$$14043e044004300431043e0442043a043004200038043d044204350440044404350439044104300420003e0442044704350442043e043204200034043b044f0420004304470435044204300420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e04320420002000$$ENDHEX$$ABogachenkov 24.07.2025
																				// $$HEX16$$3d0435044704350433043e0420003f0440043e043204350440044f0442044c04$$ENDHEX$$, $$HEX16$$3a043e043c04380441044104380439042000420430043c0420003d0435044204$$ENDHEX$$
								ld_rep_sum = nvl(dw_list.GetItemDecimal (ll_row, "rep_sum"), 0)
								dw_list.object.rep_state[ll_row] = 'A'
								lb_update = TRUE
								
							else
								ld_rep_sum = 0
								ld_rep_com_sum = 0
																			//$$HEX31$$270438044204300435043c042000410443043c043c04430420003e044204470451044204300420003804370420003a043004400442043e0447043a043804$$ENDHEX$$
								ld_rep_sum = nvl(dw_list.GetItemDecimal(ll_row, "rep_sum"), 0)
																			//$$HEX30$$270438044204300435043c042000410443043c043c04430420003a043e043c04380441044104380439042000320420003e0442044704510442043504$$ENDHEX$$
								SELECT sum(upd_com_sum) INTO :ld_rep_com_sum
								FROM ais_commission 
								where rep_id = :ll_rep_id
								USING sqlca;
								if ld_rep_sum = ld_rep_com_sum or ls_cash_flow_code_dvou = '379' or ls_rep_com_type = 'R' then // $$HEX9$$1a043e043b043e043c043804350446042000$$ENDHEX$$SYBASE-16147
																					//$$HEX15$$210443043c043c044b04200041043e0432043f043004340430044e044204$$ENDHEX$$, $$HEX76$$3f043e043404420432043504400436043404300435043c0420003e04420447044204510442042000380420003f0440043e043104430435043c04200032043a043b044e044704380442044c042000350433043e04200032042000400435043504410442044004200038043b043804200032042000370430043f0440043e04410420003d043004200032044b043f043b043004420443042000$$ENDHEX$$($$HEX34$$470435044004350437042000420440043804330433043504400420003d0430042000380437043c0435043d0435043d043804350420004104420430044204430441043004$$ENDHEX$$).
									dw_list.SetItem(ll_row, "rep_state", "A")
									lb_update = TRUE
								else
																					//$$HEX18$$210443043c043c044b0420003d043504200041043e0432043f043004340430044e044204$$ENDHEX$$, $$HEX22$$3e044204470442045104420420003d04350420003f043e043404420432043504400436043404300435043c04$$ENDHEX$$.
									ls_Status_Load = "$$HEX47$$210443043c043c0430042000320420003e044204470451044204350420003d04350420004004300432043d0430042000410443043c043c04350420003a043e043c04380441044104380439042000320420003e0442044704510442043504$$ENDHEX$$. $$HEX20$$180437043c0435043d0435043d043804350420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$."
									li_Ret = 1
								end if
							end if
						end if
					end if
				end if
																					//dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)
																					
																					//SYBASE-6903 $$HEX11$$2004300437044004300431043e0442043a0430042000$$ENDHEX$$- $$HEX22$$1004320442043e043c0430044204380437043004460438044f0420004004350435044104420440043e043204$$ENDHEX$$. 2020-08-10 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 
																					//Update $$HEX27$$3d04300434043e042000340435043b04300442044c0420003f043e0420003a043004360434043e043c044304200030043a0442044304$$ENDHEX$$, $$HEX20$$300420003d04350420003f043e0420003204410435043c044304200041043f04380441043a044304$$ENDHEX$$. 
																					//$$HEX39$$18043d0430044704350420003e044804380431043a04300420003204200042044004380433043304350440043504200034043b044f0420003e0434043d043e0433043e04200030043a0442043004$$ENDHEX$$, $$HEX36$$3e0442043a0430044204380442042000380437043c0435043d0435043d0438044f04200034043b044f042000320441043504450420003e044104420430043b044c043d044b044504$$ENDHEX$$!
				if lb_update and li_Ret = 0 then
																					//if 1 <> dw_list.event pfc_update(true, false) then
																					//$$HEX7$$1c0435043d044f0435043c042000$$ENDHEX$$pfc_update $$HEX11$$3d04300420003f0440043e04410442043e0439042000$$ENDHEX$$update
																					//integer dwcontrol.Update ( { boolean accept {, boolean resetflag } } )
																					//if 1 <> dw_list.update(true, false) then
																					//$$HEX31$$1d04300434043e0420004104310440043e044104380442044c04200044043b04300433042000380437043c0435043d0435043d0438043904200032042000$$ENDHEX$$DW, $$HEX22$$3c044b0420004104420440043e043a044304200043043604350420003e0431043d043e04320438043b043804$$ENDHEX$$! $$HEX33$$1804200031043e043b044c044804350420003d0430043c0420003504510420003e0431043d043e0432043b044f0442044c0420003d04350420003d04300434043e04$$ENDHEX$$! 
					if 1 <> dw_list.update(true, true) then
																				//$$HEX23$$150441043b04380420003f0440043804200032044b0437043e043204350420003c04350442043e04340430042000$$ENDHEX$$update $$HEX17$$3f0440043e04380437043e0448043b04300420003e044804380431043a0430042000$$ENDHEX$$($$HEX26$$3d0430043f04400438043c04350440042000320420004004300431043e0442043504200042044004380433043304350440043004$$ENDHEX$$), $$HEX14$$3e0431044004300431043e044204300435043c042000350451042000$$ENDHEX$$
																				//$$HEX10$$3204200041043e0431044b044204380438042000$$ENDHEX$$dw_list.dberror
																				//ls_error = sqlca.sqlerrtext
						ls_error = is_dberror
						sqlca.of_rollback() 								//$$HEX21$$1c044b0420003c0435043d044f0435043c0420003e0434043d0443042000370430043f04380441044c04$$ENDHEX$$, $$HEX5$$350441043b0438042000$$ENDHEX$$update $$HEX9$$3d04350420003f0440043e04480435043b04$$ENDHEX$$, $$HEX20$$42043e0420003e0442043a04300442044b043204300442044c0420003d0435044704350433043e04$$ENDHEX$$! $$HEX13$$1504410442044c04200042044004380433043304350440044b04$$ENDHEX$$!!!
																				//$$HEX23$$170430043f043804480435043c042000420435043a044104420420003e044804380431043a043804200032042000$$ENDHEX$$DW,
						ls_Status_Load = Left(ls_error, 1024)
						dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)	//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
																				//$$HEX39$$3204350440043d0451043c04200041044204300440044b043504200037043d043004470435043d0438044f042000380437043c0435043d0451043d043d044b043c0420003f043e043b044f043c04$$ENDHEX$$
																				//dw_list.SetItem(ll_row, "rep_state", dw_list.GetItemString(ll_row, "rep_state", Primary!, True))
						dw_list.SetItem(ll_row, "rep_state", dw_list.GetItemString(ll_row, "rep_state", Primary!, True))
																				//$$HEX13$$380420004104340435043b04300435043c042000320438043404$$ENDHEX$$, $$HEX31$$470442043e0420003d0438044704350433043e042000320420004104420440043e043a04350420003d04350420003c0435043d044f043b043e0441044c04$$ENDHEX$$.
																				//dwcontrol.SetItemStatus ( long row, integer column,     dwbuffer dwbuffer, dwitemstatus status )
						dw_list.SetItemStatus( ll_row, 0, Primary!, NotModified! )				
																				//MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX25$$1e044804380431043a043004200041043e044504400430043d0435043d0438044f042000340430043d043d044b0445042000$$ENDHEX$$~r" + ls_error)
						li_Ret = 1
						
					else
						if ls_cash_flow_code_dvou = '378' then
																				// SYBASE-17221  $$HEX60$$14043e044004300431043e0442043a043004200038043d044204350440044404350439044104300420003e0442044704350442043e043204200034043b044f0420004304470435044204300420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e04320420002000$$ENDHEX$$ABogachenkov 24.07.2025  -->>
																				// $$HEX33$$1f0435044004350432043e04340438043c0420001404210420003a04200030043a04420443042000320420003004320442043e044004380437043e04320430043d04$$ENDHEX$$
							update ais_motivact_add_agreement
							   set state = '1', date_accept = current_date ()
							 where rep_id = :ll_rep_id ;
							
							if sqlca.sqlCode <> 0 then
								ls_error = sqlca.sqlerrtext
								sqlca.of_rollback () 
																				//$$HEX23$$170430043f043804480435043c042000420435043a044104420420003e044804380431043a043804200032042000$$ENDHEX$$DW,
								ls_Status_Load = Left (ls_error, 1024)
								dw_list.SetItem (ll_row, "oper_info", ls_Status_Load)	//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
																				//$$HEX39$$3204350440043d0451043c04200041044204300440044b043504200037043d043004470435043d0438044f042000380437043c0435043d0451043d043d044b043c0420003f043e043b044f043c04$$ENDHEX$$
								dw_list.SetItem (ll_row, "rep_state", dw_list.GetItemString(ll_row, "rep_state", Primary!, True))
								dw_list.SetItemStatus (ll_row, 0, Primary!, NotModified!)				
								li_Ret = 1
								
								goto err_motiv
							end if
							//   <<--
						end if
						
						ls_Status_Load = "$$HEX17$$1e04420447045104420420003f043e04340442043204350440043604340451043d04$$ENDHEX$$."
						ls_state_new = "A"
						sqlca.of_commit ()
						dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)			//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
						
																									//$$HEX28$$1f043e0441043b04350420004104400430043104300442044b04320430043d0438044f042000420440043804330433043504400430042000$$ENDHEX$$tu_ais_report $$HEX27$$3d0430042000380437043c0435043d0435043d04380435042000410442043004420443044104300420003e0442044704510442043004$$ENDHEX$$, $$HEX27$$3c043e0436043d043e042000380420003f0440043e0434043e043b043604380442044c04200040043004370433043e0432043e044004$$ENDHEX$$.
																									//$$HEX24$$1f0440043e043204350440044f0435043c04200037043d043004470435043d043804350420003f043e043b044f042000$$ENDHEX$$"$$HEX11$$220438043f0420004004350435044104420440043004$$ENDHEX$$" (reestr_type_id)
																									//$$HEX45$$1f043e043a04300420003e0431044004300431043e0442043a04430420003f043e04200040043504350441044204400430043c04200038042000370430043f0440043e04410430043c0420004304310438044004300435043c04$$ENDHEX$$.
											
						choose case li_reestr_type_id
							case 2, 7, 8, 9, 16, 17
																									//    -- $$HEX55$$170430043f0440043e0441044b0420003d043004200032044b043f043b0430044204430420003c043e04330443044204200031044b0442044c04200041043e043704340430043d044b04200042043e043b044c043a043e0420003f043e0420003f0443043d043a04420430043c04$$ENDHEX$$:
																									//    --  2   $$HEX9$$1004330435043d0442044b04200018041f04$$ENDHEX$$. $$HEX18$$170430043f0440043e04410420003d043004200032044b043f043b043004420443042000$$ENDHEX$$($$HEX7$$3004320442043e043c0430044204$$ENDHEX$$). basis_type_id in(51, 110) $$HEX14$$10041404200038042000100414042000420443044004380437043c04$$ENDHEX$$.
																									//    --  7   $$HEX22$$1004330435043d0442044b04200018041f0420001a043e043d04410443043b044c04420430043d0442044b04$$ENDHEX$$. $$HEX18$$170430043f0440043e04410420003d043004200032044b043f043b043004420443042000$$ENDHEX$$($$HEX7$$3004320442043e043c0430044204$$ENDHEX$$). basis_type_id in(67, 98, 99, 107, 135)
																									//    --  8   $$HEX24$$110440043e043a04350440044b04200018041f04200020001a043e043d04410443043b044c04420430043d0442044b04$$ENDHEX$$. $$HEX46$$21043e0437043404300451043c042000370430043f0440043e04410420003d043004200032044b043f043b04300442044304200042043e043b044c043a043e0420003d043004200030043a0442044b042000140412041e0423042000$$ENDHEX$$eb.basis_type_id in(99, 107, 135).
																									//    --  9   $$HEX23$$110440043e043a04350440044b0420002e041b0420001a043e043d04410443043b044c04420430043d0442044b04$$ENDHEX$$. $$HEX46$$21043e0437043404300451043c042000370430043f0440043e04410420003d043004200032044b043f043b04300442044304200042043e043b044c043a043e0420003d043004200030043a0442044b042000140412041e0423042000$$ENDHEX$$eb.basis_type_id in(99, 107, 135).
																									//    -- 10   $$HEX60$$1f043e042000310440043e043a043504400430043c0420002e041b0420003804200018041f0420003d043504200041043e0437043404300451043c042000370430043f0440043e04410420003d043004200032044b043f043b0430044204430420003d043004200030043a0442044b042000100414042000$$ENDHEX$$eb.basis_type_id in(51, 110).
																									//$$HEX51$$34043b044f0420001d043e0432043e0433043e042000310443043c04300436043d043e0433043e04200030043a0442043004200041043e0437043404300451043c042000370430043f0440043e04410420003d043004200032044b043f043b04300442044304$$ENDHEX$$, $$HEX17$$350441043b04380420004d0442043e04200032043e0437043c043e0436043d043e04$$ENDHEX$$.
																									//SYBASE-7239 $$HEX3$$2d0426041f04$$ENDHEX$$. $$HEX43$$1004320442043e043c043004420438044704350441043a043e043504200041043e043704340430043d04380435042000370430043f0440043e0441043e04320420003d043004200032044b043f043b04300442044304$$ENDHEX$$. 2021-12-12 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.
																									//$$HEX19$$20043504370443043b044c044204300442044b04200041043e04370432043e043d0430042000$$ENDHEX$$03.02.2022
																									//$$HEX50$$1f044004380420003f0435044004350432043e04340435042000410442043004420443044104300420003e044204470435044204300420003804370420001d043e0432044b0439042000320420001f043e04340442043204350440043604340435043d04$$ENDHEX$$, $$HEX35$$3d0435043e04310445043e04340438043c043e0420003f0440043e043204350440044f0442044c0420003d0430043b0438044704380435042000330430043b043a0438042000$$ENDHEX$$"$$HEX12$$12043704300438043c043e04370430044704350442044b04$$ENDHEX$$" $$HEX22$$3d04300420003a043004400442043e0447043a04350420003f043e0441044004350434043d0438043a043004$$ENDHEX$$. 
																									//$$HEX16$$150441043b0438042000330430043b043a04300420003504410442044c042000$$ENDHEX$$- $$HEX33$$370430043f0440043e04410420003004320442043e043c043004420438044704350441043a04380420003d043504200041043e043704340430043504420441044f04$$ENDHEX$$. 
																									//$$HEX14$$150441043b0438042000330430043b043a04380420003d0435044204$$ENDHEX$$, $$HEX88$$42043e0420003004320442043e043c043004420438044704350441043a043804200041043e043704340430043504420441044f042000170430043f0440043e044104200041042000420438043f043e043c0420001104350437043d0430043b04380447043d044b0439042000380420003f0435044004350432043e0434043804420441044f0420003204200041044204300442044304410420001004320442043e044004380437043e04320430043d04$$ENDHEX$$. 
																									//$$HEX50$$270438044204300435043c0420003f044004380437043d0430043a04200012043704300438043c043e04370430044704510442044b0420003d04300420003a043004400442043e0447043a04350420003f043e0441044004350434043d0438043a043004$$ENDHEX$$.
																									// SYBASE-17350  ABogachenkov 04.09.2025  $$HEX9$$14043e0431043004320438043b0420000900$$ENDHEX$$-- 16 $$HEX15$$132020001004330435043d0442044b04200018041f0420001c0410042000$$ENDHEX$$($$HEX25$$370430043f0440043e04410420003d043004200032044b043f043b0430044204430420003004320442043e043c0430044204$$ENDHEX$$) == 2
																									//                                                 -- 17 - $$HEX19$$110440043e043a04350440044b0420002e041b0420003804200018041f0420001c0410042000$$ENDHEX$$($$HEX25$$370430043f0440043e04410420003d043004200032044b043f043b0430044204430420003004320442043e043c0430044204$$ENDHEX$$) == 10
								SELECT ed.Multiple_Points_of_sale 
								INTO :li_req_authrize
								FROM dbo.ais_entity_data ed
								WHERE ed.date_to is Null and ed.entity_id = :ld_entity_id		//6284
								USING sqlca;
								IF sqlca.sqlcode <> 0 THEN
									ls_error = ls_msg + "; " + sqlca.sqlerrtext
									ls_Status_Load = ls_Status_Load + "; " + ls_error
									li_Ret = 1
								END IF
								
								IF (ls_state_cur = "N" and li_Ret = 0 and ll_sign_elec = 0 and li_req_authrize = 0) THEN
									lb_AutoCommit = sqlca.AutoCommit   
									sqlca.AutoCommit = TRUE
																											//$$HEX11$$1f043504400435043c0435043d043d0443044e042000$$ENDHEX$$ls_msg $$HEX42$$3d04300434043e0420003f0440043e0438043d0438044604380430043b0438044604380440043e043204300442044c0420003f043e04340420003d04430436043d044b04390420004004300437043c0435044004$$ENDHEX$$.
									ls_msg = Space(255)
									ll_RC = sqlca.usp_mis_request_ins_auto(ll_rep_id, 0.0, ldc_null, ls_null, 1.0, ls_msg, ld_req_id)
									ls_msg = Trim(ls_msg)
									sqlca.AutoCommit = lb_AutoCommit
								END IF
								IF sqlca.sqlcode <> 0 THEN
									ls_error = ls_msg + "; " + sqlca.sqlerrtext
									ls_Status_Load = ls_Status_Load + "; " + ls_error
									li_Ret = 1
								ELSE
									IF ll_RC < 0 THEN 
										ls_Status_Load = ls_Status_Load + "; " + ls_msg
										li_Ret = 1
									ELSE
										ls_Status_Load = ls_Status_Load + " " + ls_msg
										li_Ret = 0
									END IF
								END IF
								IF li_Ret = 0 THEN
																								//$$HEX29$$170430043f0440043e04410420003d043004200032044b043f043b043004420443042000410444043e0440043c04380440043e04320430043d04$$ENDHEX$$, $$HEX28$$420435043f04350440044c042000350433043e0420003d04300434043e0420003004320442043e044004380437043e043204300442044c04$$ENDHEX$$.
									IF li_req_authrize = 0 and li_Ret = 0 and ld_req_id > 0 THEN
																								//$$HEX34$$1f044004380437043d0430043a04200012043704300438043c043e04370430044704510442044b0420003d043504200043044104420430043d043e0432043b0435043d04$$ENDHEX$$, $$HEX17$$370430043f0440043e04410420003004320442043e04400438043704430435043c04$$ENDHEX$$.
																								//$$HEX35$$1a043e04340420003804370420003a043004400442043e0447043a0438042000370430043f0440043e044104300420003d043004200032044b043f043b043004420443042000$$ENDHEX$$w_ais_request_card (clicked cb_avt)
																								// -------- SYBASE-892 --------------------------------
										ldt_treas_date = datetime(TODAY())
										update mis.dbo.mis_request set state =  'R', treas_date = :ldt_treas_date 
										where req_id = :ld_req_id
										using sqlca;
										IF sqlca.sqlcode <> 0 THEN
											ls_error = ls_msg + " $$HEX26$$1e044804380431043a04300420003004320442043e0440043804370430044604380438042000370430043f0440043e0441043004$$ENDHEX$$." + " " + sqlca.sqlerrtext
											sqlca.of_rollback()
											li_Ret = 1
										ELSE
											sqlca.of_commit()
											ls_Status_Load = ls_Status_Load + "; " + " $$HEX18$$170430043f0440043e04410420003004320442043e044004380437043e04320430043d04$$ENDHEX$$."
										END IF
										SetNull (ldt_treas_date)
									END IF
								END IF
							case 1, 6, 14, 15
																										//1 $$HEX34$$1004330435043d0442044b04200044043804370438044704350441043a043804350420003b0438044604300420003d04300420003a043004400442043e0447043a044304$$ENDHEX$$. $$HEX10$$2004350435044104420440042000240423042000$$ENDHEX$$($$HEX7$$3004320442043e043c0430044204$$ENDHEX$$).
																										//6 $$HEX27$$1004330435043d0442044b04200044043804370438044704350441043a043804350420003b043804460430042000140412041e042304$$ENDHEX$$. $$HEX10$$2004350435044104420440042000240423042000$$ENDHEX$$($$HEX7$$3004320442043e043c0430044204$$ENDHEX$$).
									IF (ls_state_cur = "N" and li_Ret = 0 and ll_sign_elec = 0)    THEN
										if  f_getpublicparams( 'ais_boss_payments_obr', 'bit' ) = '1' and esf_iin(li_reestr_type_id, {1, 6 }) then
											lb_AutoCommit = sqlca.AutoCommit   
											sqlca.AutoCommit = TRUE
											ls_msg = ''
											ls_msg = Space(1000)
											sqlca.usp_ins_ais_boss_payments( ll_rep_id, ls_msg, li_Ret )
											if li_Ret < 0 then 
												ll_RC = li_Ret
											Else
												dw_list.SetItem(ll_row, "boss_req", 1)
												dw_list.SetItem(ll_row, "boss_state", 0 )
												dw_list.setitemstatus( ll_row, "boss_req", Primary!, NotModified! )
												dw_list.setitemstatus( ll_row, "boss_state", Primary!, NotModified! )
											End if
											sqlca.AutoCommit = lb_AutoCommit
										Else
											lb_AutoCommit = sqlca.AutoCommit   
											sqlca.AutoCommit = TRUE
																									//$$HEX11$$1f043504400435043c0435043d043d0443044e042000$$ENDHEX$$ls_msg $$HEX42$$3d04300434043e0420003f0440043e0438043d0438044604380430043b0438044604380440043e043204300442044c0420003f043e04340420003d04430436043d044b04390420004004300437043c0435044004$$ENDHEX$$.
											ls_msg = Space(255)
											ld_reestr_id_out = 0
											li_debug = 0
											ll_RC = sqlca.usp_add_report_to_reestr(ll_rep_id, ld_reestr_id_out, ls_msg, li_debug)
											ls_msg = Trim(ls_msg)
											sqlca.AutoCommit = lb_AutoCommit
										End if
									END IF
									IF sqlca.sqlcode <> 0 THEN
										ls_error = ls_msg + "; " + sqlca.sqlerrtext
										ls_Status_Load = ls_Status_Load + "; " + ls_error
										li_Ret = 1
									ELSE
										IF ll_RC < 0 THEN 
											ls_Status_Load = ls_Status_Load + "; " + ls_msg
											li_Ret = 1
										ELSE
											if NVL(ld_reestr_id_out, 0) > 0 then
																												//print "$$HEX23$$14043e0431043004320438043c0420003e0442044704510442042000320420004004350435044104420440042000$$ENDHEX$$reestr_id = %1!", @reestr_id
												update ais_report
												set reestr_id = :ld_reestr_id_out
												where rep_id = :ll_rep_id
												USING sqlca;
												
												if sqlca.sqlcode <> 0 then
													ls_error = sqlca.sqlerrtext
													sqlca.of_rollback()
													ls_Status_Load = ls_Status_Load + " " + ls_msg + "; " + ls_error
													li_Ret = 1
													ls_error = ""
												else
													sqlca.of_commit()
													ls_Status_Load = ls_Status_Load + " " + ls_msg
													li_Ret = 0
												end if
											end if
										end if
									END IF
							case else
																											// SYBASE-16986  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 		15.07.2025  
																											//			$$HEX35$$170430043f043804480435043c0420003a043e043c043c0435043d044204300440043804390420003f0440043e042000420438043f0420004004350435044104420440043004$$ENDHEX$$/$$HEX18$$370430043f0440043e0441043004200034043b044f0420003b043e043304300420002000$$ENDHEX$$
																											//			$$HEX34$$18043d0444043e0440043c043004460438044f0420003e042000420438043f043504200040043504350441044204400430042000440443043d043a04460438044f042000$$ENDHEX$$uf_get_comm...   $$HEX14$$3104350440043504420420003804370420003f043e043b044f042000$$ENDHEX$$reestr_comment  $$HEX8$$4204300431043b04380446044b042000$$ENDHEX$$ais_cat_reestr_type $$HEX18$$3f043e04200043043a043004370430043d043d043e043c0443042000420438043f044304$$ENDHEX$$
								ls_Status_Load = ls_Status_Load + ""
								sReestr_type_Comment = f_get_name_reestr_type(li_reestr_type_id, 'Comment')

								if sReestr_type_Comment = '' then sReestr_type_Comment = "$$HEX24$$1d0435043804370432043504410442043d044b04390420003a043e043404200032043e04370432044004300442043004$$ENDHEX$$."
								ls_Status_Load = ls_Status_Load + sReestr_type_Comment
																										/*	$$HEX30$$3a043e043c043c0435043d044204300440043804380420003f043e042000420438043f0430043c0420004004350435044104420440043e0432042000$$ENDHEX$$
																											-113	-- $$HEX62$$1d0430043b04380447043804350420003f044004380437043d0430043a043004200018041f04200034043b044f0420001004330435043d0442043004200034043e043b0436043d043e0420003e043f0440043504340435043b044f0442044c0441044f0420003f043e04200034043e0433043e0432043e0440044304$$ENDHEX$$. $$HEX28$$150441043b043804200034043e0433043e0432043e0440042000320420003e044204470451044204350420001004330435043d0442043004$$ENDHEX$$/$$HEX20$$110440043e043a0435044004300420003d04350420003e043f0440043504340435043b0451043d04$$ENDHEX$$, $$HEX30$$3204200040043504350441044204400420003e044204470451044204200032043a043b044e044704300442044c0420003d0435043b044c0437044f04$$ENDHEX$$
																											1		-- $$HEX34$$1004330435043d0442044b04200044043804370438044704350441043a043804350420003b0438044604300420003d04300420003a043004400442043e0447043a044304$$ENDHEX$$. $$HEX43$$14043e0433043e0432043e0440042000320420003e044204470451044204350420003504410442044c042000380420003e043d0420003f0440043004320438043b044c043d043e0433043e042000420438043f043004$$ENDHEX$$.
																											2		-- $$HEX9$$1004330435043d0442044b04200018041f04$$ENDHEX$$, $$HEX18$$420438043f04200040043504350441044204400430042000310443043404350442042000$$ENDHEX$$2, $$HEX33$$3d043e0420004d0442043804200030043a0442044b042000320420004004350435044104420440044b0420003d043504200032043a043b044e044704300435043c04$$ENDHEX$$, $$HEX36$$3d043e04200034043b044f0420003d0438044504200041043e0437043404300451043c042000370430043f0440043e04410420003d043004200032044b043f043b04300442044304$$ENDHEX$$.
																											3		-- $$HEX8$$1f0440043e0434043004320446044b04$$ENDHEX$$
																											6		-- $$HEX62$$150441043b04380420003f043e0441044004350434043d0438043a042000320420003e0442044704510442043504200038043c04350435044204200040043e043b044c0420001a043e043d04410443043b044c04420430043d04420420003804200034043e0433043e0432043e0440042000140412041e0423042000$$ENDHEX$$($$HEX10$$38043b043804200034044004430433043e043904$$ENDHEX$$) - $$HEX12$$420438043f04200040043504350441044204400430042000$$ENDHEX$$= 6
																											8		-- $$HEX61$$1f043e042000310440043e043a043504400430043c04200018041f04200041043e0437043404300451043c042000370430043f0440043e04410420003d043004200032044b043f043b04300442044304200042043e043b044c043a043e0420003d043004200030043a0442044b042000140412041e0423042000$$ENDHEX$$eb.basis_type_id in(99, 107, 135).
																											9		-- $$HEX61$$1f043e042000310440043e043a043504400430043c0420002e041b04200041043e0437043404300451043c042000370430043f0440043e04410420003d043004200032044b043f043b04300442044304200042043e043b044c043a043e0420003d043004200030043a0442044b042000140412041e0423042000$$ENDHEX$$eb.basis_type_id in(99, 107, 135).
																											10		-- $$HEX74$$1f043e042000310440043e043a043504400430043c0420002e041b0420003804200018041f0420003004320442043e043c043004420438044704350441043a04380420003d043504200041043e0437043404300451043c042000370430043f0440043e04410420003d043004200032044b043f043b0430044204430420003d043004200030043a0442044b042000100414042000$$ENDHEX$$eb.basis_type_id in(51, 110).-- $$HEX13$$2004430447043a0430043c04380420003c043e0436043d043e04$$ENDHEX$$.
																											14		-- $$HEX43$$1004330435043d0442044b04200024041b0420001c043e044204380432043004460438043e043d043d044b043504200032044b043f043b04300442044b0420003d04300420003a043004400442043e0447043a044304$$ENDHEX$$. $$HEX10$$2004350435044104420440042000240423042000$$ENDHEX$$($$HEX7$$3004320442043e043c0430044204$$ENDHEX$$).
																											15		-- $$HEX21$$1004330435043d0442044b04200024041b0420001404430431043b044c042000140412041e0423042000$$ENDHEX$$($$HEX7$$3004320442043e043c0430044204$$ENDHEX$$)
																										*/

								li_Ret = 1
						end choose
						dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)	//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!

						//mol 020226
						if  not isnull(dw_list.object.prior_rep_id[ll_row]) then
							lb_need_request = true
//							DECLARE usp_handconfirm PROCEDURE FOR dbo.usp_for_hand_confirm_act  
//							 @rep_id = :ll_rep_id;
//							sqlca.AutoCommit = TRUE
//							EXECUTE usp_handconfirm;
//							sqlca.AutoCommit = false
//							close usp_handconfirm;
						end if	
						//
						
						err_motiv:
					end if
					
					lb_update = False													//$$HEX22$$210431043e04410438043c04200044043b043004330420003e0431043d043e0432043b0435043d0438044f04$$ENDHEX$$, $$HEX16$$470442043e0431044b0420003d0435042000340435043b04300442044c042000$$ENDHEX$$update $$HEX21$$3f043e0441043b043504200032044b0445043e04340430042000380437042000460438043a043b043004$$ENDHEX$$.
					l_status = dw_list.GetItemStatus(ll_row, 0, Primary!)
					ll_ed_sign = dw_list.ModifiedCount()
				else
					dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)		//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
																							//if ll_Selected = 1 then
																							//	lb_retrieve = FALSE	//$$HEX10$$1d0435042000340435043b04300435043c042000$$ENDHEX$$retrieve $$HEX17$$34043b044f0420003e0434043d043e0439042000370430043f043804410438042000$$ENDHEX$$($$HEX19$$32044b043104400430043d043004200042043e043b044c043a043e0420003e0434043d043004$$ENDHEX$$).
																							//end if
																							//lb_update = False
				end if
			ELSE
				if li_Ret = 0 then
					ls_Status_Load = "$$HEX49$$1e044204470451044204200038043c0435043504420420003d04350434043e043f0443044104420438043c044b0439042000410442043004420443044104200034043b044f0420001f043e04340442043204350440043604340435043d0438044f04$$ENDHEX$$. $$HEX13$$1c043e0436043d043e04200042043e043b044c043a043e042000$$ENDHEX$$'$$HEX5$$1d043e0432044b043904$$ENDHEX$$' $$HEX4$$38043b0438042000$$ENDHEX$$'$$HEX16$$1e0442043f044004300432043b0435043d0420003d04300420002d0426041f04$$ENDHEX$$'."
					dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)	//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
				end if
			END IF
																							//$$HEX12$$10042000420435043f04350440044c042000470442043e04$$ENDHEX$$-$$HEX12$$42043e0420003d043e04320435043d044c043a043e043504$$ENDHEX$$. $$HEX18$$14043004320430043904420435042000370430043f043804480435043c04200032042000$$ENDHEX$$ais_report_ecp_response_log $$HEX20$$37043d043004470435043d043804350420003f043504400435043c0435043d043d043e0439042000$$ENDHEX$$ls_Status_Load
			insert into ais_report_ecp_response_log (
				rep_id
				,register_datetime
				,status
				,errorMessage
				,errorSystem
				,cdpKey
				,errorCode
				,log_Message
				,id_response
				,status_new 
				,rep_state_new
			)
			values
			(
				:ll_rep_id
				,GetDate()
				,1
				,Left(:ls_Status_Load, 512)
				,'AIS ' + :ls_action
				,suser_name()
				,0
				,substring(:ls_Status_Load, 513, 512)
				,NULL
				,NULL
				,:ls_state_new
			)
			using sqlca;
			if sqlca.sqlcode <> 0 then
				ls_error = sqlca.sqlerrtext
				//li_ret = -1
				sqlca.of_rollback()
				MessageBox("$$HEX22$$1e044804380431043a043004200041043e044504400430043d0435043d0438044f0420003b043e0433043004$$ENDHEX$$.", ls_error)
			else
				sqlca.of_commit()
																		//$$HEX33$$3f0440043e04470438044204300435043c0420003a043e043c043c0435043d044204300440043804390420003804370420004204300431043b04380446044b042000$$ENDHEX$$ais_report_ecp_response_log $$HEX21$$380420003204410442043004320438043c042000350433043e042000320420003f043e043b0435042000$$ENDHEX$$oper_info.
																		//$$HEX56$$18043d0430044704350420003e043d0420003f043e044f0432043804420441044f04200042043e043b044c043a043e0420003f043e0441043b04350420003e0431043d043e0432043b0435043d0438044f04200041043f04380441043a04300420003e0442044704510442043e043204$$ENDHEX$$.
																		//select dbo.fn_all_log_ecp_response_log(:ll_rep_id) into :ls_info from (select 'One' as 'X') T using sqlca;
																		//dw_list.SetItem(ll_row, "oper_info", ls_Status_Load + char(13) + char(10) + ls_info)	//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
			end if

			if li_ret = 0 then ll_Rows_OK = ll_Rows_OK + 1		//$$HEX25$$2104420440043e043a04300420003e0431044004300431043e04420430043d0430042000430441043f04350448043d043e04$$ENDHEX$$
			if li_ret = 1 then ll_Rows_bad = ll_Rows_bad + 1		//$$HEX27$$2104420440043e043a04300420003e0431044004300431043e04420430043d0430042000410420003e044804380431043a043e043904$$ENDHEX$$
			if li_ret = 2 then
				ll_Rows_bad = ll_Rows_bad + 1						//$$HEX27$$2104420440043e043a04300420003e0431044004300431043e04420430043d0430042000410420003e044804380431043a043e043904$$ENDHEX$$
																				// $$HEX18$$1f043e043b044c0437043e0432043004420435043b044c04200040043504480438043b04$$ENDHEX$$, $$HEX29$$470442043e0420003d04300434043e0420003f04400435043a04400430044204380442044c0420003e0431044004300431043e0442043a044304$$ENDHEX$$, $$HEX23$$3f043e04410435043c044304200032044b0445043e04340438043c042000380437042000460438043a043b043004$$ENDHEX$$.
				EXIT
			end if
			

		CASE "$$HEX13$$21043d044f0442044c0420004104420430044204430441042000$$ENDHEX$$~"$$HEX11$$1f043e04340442043204350440043604340435043d04$$ENDHEX$$~" " 
																			// $$HEX45$$1f0440043e0432043504400438043c0420003f04400430043204300420004e04370435044004300420003d043004200040043504340430043a044204380440043e04320430043d043804350420003e0442044704350442043004$$ENDHEX$$.
			if left(ls_rep_type,1) = "A" and not (gnv_app.ib_admin_role or gnv_app.ib_form_report)   then
				if ls_rep_com_type <> "+" then
					MessageBox('$$HEX3$$100418042104$$ENDHEX$$2','$$HEX48$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d043004200040043504340430043a044204380440043e04320430043d043804350420003e0442044704350442043004$$ENDHEX$$')
					li_Ret = 1
				 	Exit													//$$HEX27$$21043d043004470430043b04300420003d04300434043e04200032044b043904420438042000380437042000460438043a043b043004$$ENDHEX$$, Return $$HEX5$$3f043e0442043e043c04$$ENDHEX$$
				end if
			end if
			
			IF ls_state = "A" THEN									//$$HEX12$$14043b044f04200041044204300442044304410430042000$$ENDHEX$$"$$HEX11$$1f043e04340442043204350440043604340435043d04$$ENDHEX$$" 
				if li_rep_trans > 0 then
					ls_Status_Load = "$$HEX29$$1f043e0420003e044204470435044204430420003e0431043d04300440044304360435043d044b0420003f0440043e0432043e0434043a043804$$ENDHEX$$. $$HEX20$$180437043c0435043d0435043d043804350420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$."
				elseif not IsNull(dw_list.GetItemDecimal(ll_row, "reestr_id"))   then
					ls_Status_Load = "$$HEX26$$1e044204470435044204200031044b043b04200032043a043b044e04470435043d04200032042000400435043504410442044004$$ENDHEX$$. $$HEX20$$180437043c0435043d0435043d043804350420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$."
				elseif not IsNull(dw_list.GetItemDecimal(ll_row, "req_id"))  then  // or check_req(ll_rep_id)  then  //mol 2601
					ls_Status_Load = "$$HEX34$$1f043e0420003e0442044704350442044304200041043e043704340430043d042000370430043f0440043e04410420003d043004200032044b043f043b04300442044304$$ENDHEX$$. $$HEX20$$180437043c0435043d0435043d043804350420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$."
				elseif li_boss_req = 1 and li_Boss_status = 0 then					 // SYBASE-18912  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 27.05.2026
					ls_Status_Load = "$$HEX41$$1d04350432043e0437043c043e0436043d043e04200041043d044f0442044c0420003f043e04340442043204350440043604340435043d0438043504200034043b044f0420003e0442044704350442043004$$ENDHEX$$, $$HEX25$$32043a043b044e04470435043d043d043e0433043e04200032042000400435043504410442044004200011041e0421042104$$ENDHEX$$. $$HEX38$$180441043a043b044e04470438044204350420003e04420447043504420420003804370420004004350435044104420440043004200032044b043f043b0430044204200011041e0421042104$$ENDHEX$$."
				elseif li_export_status_OSS <> 0 then
					ls_Status_Load = "$$HEX32$$1d043504200037043004320435044004480435043d0420004d043a0441043f043e044004420420003e04420447043504420430042000320420001e0421042104$$ENDHEX$$. $$HEX20$$180437043c0435043d0435043d043804350420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$."
				end if
																				// $$HEX28$$1f0440043e043204350440044f0435043c04200041043e04340435043e04360438043c043e04350420004104420440043e043a0438042000$$ENDHEX$$ls_Status_Load
				if ll_sign_elec = 1 and ls_Status_Load = "" then	//$$HEX18$$3f0440043e043204350440044f0435043c042000320438043404200010043a0442043004$$ENDHEX$$
					ls_Status_Load = "$$HEX9$$120438043404200010043a04420430042000$$ENDHEX$$'$$HEX11$$2d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$'. $$HEX13$$21043d044f0442044c0420004104420430044204430441042000$$ENDHEX$$'$$HEX11$$1f043e04340442043204350440043604340435043d04$$ENDHEX$$' $$HEX30$$3c043e04360435044204200042043e043b044c043a043e042000300434043c0438043d043804410442044004300442043e0440042000100418042104$$ENDHEX$$."
																				//$$HEX47$$14043e044104420443043f0420003a0420003e043f04350440043004460438043804200042043e043b044c043a043e04200034043b044f0420004d0442043804450420003f043e043b044c0437043e0432043004420435043b0435043904$$ENDHEX$$.
					SELECT lower(suser_name()) INTO :ls_login FROM (select 'One' as 'X') T using sqlca;
					choose case ls_login
						case 'kutyrek', 'serdyan', 'varenyu', 'ehktoir', 'koryayu', 'agronsky', 'pamaeva', 'kartskr'
							ls_Status_Load = "$$HEX9$$120438043404200010043a04420430042000$$ENDHEX$$'$$HEX11$$2d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$'. $$HEX13$$21043d044f0442044c0420004104420430044204430441042000$$ENDHEX$$'$$HEX11$$1f043e04340442043204350440043604340435043d04$$ENDHEX$$' $$HEX23$$40043004370440043504480435043d043e0420003f043e043b044c0437043e0432043004420435043b044e042000$$ENDHEX$$" + ls_login + "."
					end choose
				end if
				if ls_Status_Load = "" or ls_Status_Load = "$$HEX9$$120438043404200010043a04420430042000$$ENDHEX$$'$$HEX11$$2d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$'. $$HEX13$$21043d044f0442044c0420004104420430044204430441042000$$ENDHEX$$'$$HEX11$$1f043e04340442043204350440043604340435043d04$$ENDHEX$$' $$HEX23$$40043004370440043504480435043d043e0420003f043e043b044c0437043e0432043004420435043b044e042000$$ENDHEX$$" + ls_login + "." then
																							// $$HEX29$$12044104350420003f0440043e043204350440043a04380420003f0440043e043904340435043d044b042000430441043f04350448043d043e04$$ENDHEX$$, $$HEX29$$3c0435043d044f0435043c04200041044204300442044304410420003e044204470451044204300420003d04300420001d043e0432044b043904$$ENDHEX$$.
					dw_list.SetItem(ll_row, "rep_state", "N")
					if ll_sign_elec = 1 then
						dw_list.SetItem(ll_row, "send_state", ls_Null)			//$$HEX52$$21044204300442044304410420003e0442043f044004300432043a043804200041043d0438043c04300435044204200042043e043b044c043a043e04200034043b044f0420004d043b0435043a04420440043e043d043d044b044504200030043a0442043e043204$$ENDHEX$$!
					end if
					dw_list.SetItem(ll_row, "oper_info", "C$$HEX6$$420430044204430441042000$$ENDHEX$$~"$$HEX11$$1f043e04340442043204350440043604340435043d04$$ENDHEX$$~" c$$HEX11$$3d044f0442042000430441043f04350448043d043e04$$ENDHEX$$!")	
					lb_update = TRUE
				else 
																							// $$HEX24$$1f044004380420003f0440043e043204350440043a043504200031044b043b04380420003e044804380431043a043804$$ENDHEX$$. $$HEX42$$170430043f043804480435043c0420003f0440043e0420003d04380445042000380420003d0435042000420440043e043304300435043c04200041044204300442044304410420003e0442044704510442043004$$ENDHEX$$.
																							//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
					dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)	
																							//$$HEX12$$18042000340435043b04300435043c042000320438043404$$ENDHEX$$, $$HEX31$$470442043e0420003d0438044704350433043e042000320420004104420440043e043a04350420003d04350420003c0435043d044f043b043e0441044c04$$ENDHEX$$.
																							//dw_list.SetItemStatus(ll_row, 0, Primary!, NotModified!)
				end if
			END IF
			
		CASE "$$HEX21$$20043004410444043e0440043c04380440043e043204300442044c0420003e0442044704350442044b04$$ENDHEX$$"
																						//$$HEX36$$14043b044f04200040043004410444043e0440043c04380440043e04320430043d0438044f0420003e0442044704510442043e04320420001004330435043d0442043e0432042000$$ENDHEX$$($$HEX21$$3f043e04470435043c044304200042043e043b044c043a043e04200034043b044f0420003d0438044504$$ENDHEX$$?) $$HEX26$$3d0435043e04310445043e04340438043c044b04200041043b043504340443044e0449043804350420003f044004300432043004$$ENDHEX$$:
																						// $$HEX2$$12042000$$ENDHEX$$n_cst_appmanager_ag, $$HEX8$$41043e0431044b044204380435042000$$ENDHEX$$pfc_logon
																						//
																						//$$HEX25$$1f0440043e043204350440044f0435043c04200034043e044104420443043f0420003a0420003f0435044704300442043804$$ENDHEX$$/$$HEX24$$40043004410444043e0440043c04380440043e04320430043d0438044e0420003e0442044704350442043e0432042000$$ENDHEX$$
																						//	select count(*) into :li_res from gb_sys_user_parm where user_login =  :as_userid and parm_code = 'report' and parm_value = '-1' ;
																						// ib_form_report_ip =(nvl(li_res,0)>0)
																						//$$HEX4$$38043b0438042000$$ENDHEX$$
																						//  $$HEX24$$1e043f0440043504340435043b044f0435043c0420003e0441043d043e0432043d0443044e04200040043e043b044c04$$ENDHEX$$
																						//	select max(case when group_code  = 'admin' 	 then 1 else 0 end), 
																						//	into :li_admin
																						//	from gb_sys_user_parm where user_login = suser_name() 
			if left(ls_rep_type, 1) = "A" then
				if gnv_app.ib_admin_role or gnv_app.ib_form_report then
				else
					if ls_rep_com_type <> "+" then
						MessageBox('$$HEX3$$100418042104$$ENDHEX$$2','$$HEX49$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d043004200040043004410444043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043004$$ENDHEX$$')
					 	Exit															//$$HEX27$$21043d043004470430043b04300420003d04300434043e04200032044b043904420438042000380437042000460438043a043b043004$$ENDHEX$$, Return $$HEX5$$3f043e0442043e043c04$$ENDHEX$$
					end if
				end if	
			end if
																						///////////////////////////
																						//$$HEX15$$150441043b04380420003f044004300432043e0420003504410442044c04$$ENDHEX$$, $$HEX29$$42043e0420003c043e0436043d043e04200040043004410444043e0440043c04380440043e043204300442044c0420003e044204470451044204$$ENDHEX$$.
																							//$$HEX54$$1204410435043b04380420001f0440043e0431043b0435043c043d044b04350420004d043b0435043a04420440043e043d043d044b043504200030043a0442044b0420003c043e0436043d043e04200040043004410444043e0440043c04380440043e043204300442044c04$$ENDHEX$$?  
																							/*
																							if ls_state = "X" and ll_sign_elec = 1 then
																							//$$HEX68$$1a043e043404200038042000220435043a044104420420003e044804380431043a04380420003e0442043f044004300432043a04380420004d043b0435043a04420440043e043d043d043e0433043e04200030043a04420420003d04300420002d0426041f0420004504400430043d043804420441044f042000320420003f043e043b0435042000$$ENDHEX$$"send_path" (ls_send_path)
																							//$$HEX13$$1f04400438043c043504400420003e044804380431043a043804$$ENDHEX$$: //RC=26; $$HEX24$$1e044804380431043a04300420003f043e043b044304470435043d0438044f0420003f043e0434043f04380441043804$$ENDHEX$$; System=SignMe
																							//li_start, li_end, 	ls_err 
																							ls_err = ""
																							li_start = Pos(ls_send_path, "RC=", 1)		//$$HEX15$$1804490435043c0420003f043e0434044104420440043e043a0443042000$$ENDHEX$$"RC=" - $$HEX19$$3d043004470430043b043e0420003a043e043404300420003e044804380431043a0438042000$$ENDHEX$$
																							if li_start >= 1 then
																								li_start = li_start + Len("RC=")
																								li_end = Pos(ls_send_path, ";", 1)			////$$HEX15$$1804490435043c0420003f043e0434044104420440043e043a0443042000$$ENDHEX$$";" - $$HEX17$$3a043e043d043504460420003a043e043404300420003e044804380431043a043804$$ENDHEX$$
																								if li_end > 1 then
																									//li_end = li_end -1
																									ls_err = Mid (ls_send_path, li_start, li_end - li_start)
																								end if
																							end if
																							ll_RC = Integer (ls_err)
																							choose case ll_RC
																								//case 0	//$$HEX6$$1e044804380431043a043804$$ENDHEX$$, $$HEX37$$3f044004380420003a043e0442043e0440044b044504200034043e0420003e0442043f044004300432043a043804200035044904510420003d043504200034043e0448043b043e042000$$ENDHEX$$($$HEX13$$3f0440043204350440043a043004200021041d0418041b042104$$ENDHEX$$, E-MAIL)
																								case 0, 8, 9, 10, 11, 3, 4, 6, 7, 12, 13, 16, 17, 18, 19, 20, 29	//$$HEX6$$1e044804380431043a043804$$ENDHEX$$, $$HEX45$$3f043e0420003a043e0442043e0440044b043c0420003c043e0436043d043e0420003f043504400435043e0442043f04400430043204380442044c04200030043a04420420003d04300420003f043e0434043f04380441044c04$$ENDHEX$$
																									lb_update = TRUE
																								case 1, 2, 21, 22, 27, 28, 30	//$$HEX6$$1e044804380431043a043804$$ENDHEX$$, $$HEX10$$3e0420003a043e0442043e0440044b0445042000$$ENDHEX$$esb $$HEX23$$3c043e0436043504420420003d043504200041043e043e0431044904380442044c04200032042000100418042104$$ENDHEX$$
																									lb_update = False
																									ls_Status_Load = "$$HEX6$$1e044804380431043a043004$$ENDHEX$$, $$HEX10$$3e0420003a043e0442043e0440043e0439042000$$ENDHEX$$esb $$HEX23$$3c043e0436043504420420003d043504200041043e043e0431044904380442044c04200032042000100418042104$$ENDHEX$$!"
																								case 5, 14, 15			//$$HEX6$$1e044804380431043a043804$$ENDHEX$$, $$HEX40$$3f044004380420003a043e0442043e0440044b04450420003d0435043b044c0437044f0420003d0438044704350433043e042000340435043b04300442044c0420004104200030043a0442043e043c04$$ENDHEX$$, $$HEX15$$3a0440043e043c043504200034043504390441044204320438044f042000$$ENDHEX$$"$$HEX14$$20043004410444043e0440043c04380440043e043204300442044c04$$ENDHEX$$" 
																									lb_update = False
																									ls_Status_Load = "$$HEX31$$10043a04420420003c043e0436043d043e04200042043e043b044c043a043e04200020043004410444043e0440043c04380440043e043204300442044c04$$ENDHEX$$!"
																								case 23, 24, 25, 26	//$$HEX6$$1e044804380431043a043804$$ENDHEX$$, $$HEX54$$3f043e0420003a043e0442043e0440044b043c0420003d0435043b044c0437044f0420003f043504400435043e0442043f044004300432043b044f0442044c04200030043a044204200038043704200010041804210420003d04300420003f043e0434043f04380441044c04$$ENDHEX$$
																									lb_update = False
																									ls_Status_Load = "$$HEX35$$10043a04420420003d0435043b044c0437044f0420003f043504400435043204350441044204380420003204200041044204300442044304410420001d043e0432044b043904$$ENDHEX$$!"
																								case else
																									lb_update = False
																									ls_Status_Load = "$$HEX21$$1a043e04340420003e044804380431043a04380420003d04350438043704320435044104420435043d04$$ENDHEX$$!"
																							end choose
																							*/
			// mol SY-15355																				
			if  not isnull(dw_list.object.prior_rep_id[ll_row]) and  not (ls_rep_com_type = 'R' and ls_state = 'N') then
					MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$",'$$HEX21$$1d0435043b044c0437044f0420004304340430043b044f0442044c0420003e0442044704350442044b04$$ENDHEX$$,$$HEX49$$38043c0435044e0449043804350420003f044004350434043204300440043804420435043b044c043d044b043504200034043e043a0443043c0435043d0442044b04200038043b04380420003d04350420003d043e0432044b043504200010042004$$ENDHEX$$!')
					ll_row = dw_list.GetSelectedRow(ll_row)
					CONTINUE
			end if		
		
					
			if Not(ls_state = "N" or ls_state = "S" or (ls_state = "X" and ll_sign_elec = 1)) then
				ls_Status_Load = "$$HEX53$$220435043a044304490438043904200041044204300442044304410420003e044204470435044204300420003d04350420003f043e04370432043e043b044f0435044204200032044b043f043e043b043d04380442044c0420003e043f04350440043004460438044e04$$ENDHEX$$."
			elseif lb_diadoc and ls_state = "S" then //SYBASE-18094 UPD Comment SYBASE-18092 20251211 Gronskiy
				ls_Status_Load = "$$HEX28$$1d0435043b044c0437044f04200040043004410444043e0440043c04380440043e043204300442044c0420003e0442044704350442042000$$ENDHEX$$Diadoc $$HEX26$$32042000410442043004420443044104350420001e0442043f04400430043204340435043d0420003d04300420002d0426041f04$$ENDHEX$$"
				//li_Ret = 1
				//goto Next_Step
			elseif ls_state = "N" or ls_state = "S" or (ls_state = "X" and ll_sign_elec = 1) then 
																						// $$HEX33$$20043004410444043e0440043c04380440043e043204300442044c0420003c043e0436043d043e0420003e0442044704510442044b0420001d043e0432044b043904$$ENDHEX$$, $$HEX41$$1e0442043f044004300432043b0435043d0420003d04300420002d0426041f042000380420001f0440043e0431043b0435043c043d044b04390420004d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$.
				
				if ls_cash_flow_code_dvou = '378' then
																						// SYBASE-17849  $$HEX37$$20043004410444043e0440043c04380440043e04320430043d043804350420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e04320420002000$$ENDHEX$$ABogachenkov 02.09.2025
																						// $$HEX31$$32044104350420003f0440043e043204350440043a0438042000380420004204400430043d04370430043a04460438044f0420003204200025041f042000$$ENDHEX$$usp_delete_motivact
					sqlca.of_setautocommit ()
					ls_err = space (255)
					ls_error=''
					
					ll_rc = sqlca.usp_delete_motivact (ll_rep_id, ls_err)
																					//  $$HEX10$$12043e0437043204400430044904300435044204$$ENDHEX$$:
																					//   0 - $$HEX9$$3d043504200037043004340430043d042000$$ENDHEX$$@rep_id $$HEX28$$38043b04380420003d04350420003d0430043904340435043d0420003e044204470435044204200041042000420430043a0438043c042000$$ENDHEX$$ID, $$HEX22$$3d043504200042043e0442042000410442043004420443044104200030043a04420430042000380420004204$$ENDHEX$$.$$HEX1$$3f04$$ENDHEX$$. 
																					//   1 - $$HEX17$$30043a044204200040043004410444043e0440043c04380440043e04320430043d04$$ENDHEX$$
																					//  -1 - $$HEX9$$3e044804380431043a043004200011041404$$ENDHEX$$
																					//  ls_err - $$HEX19$$41043e043e043104490435043d043804350420003e04310420003e044804380431043a043504$$ENDHEX$$, NULL - $$HEX14$$3d043504200031044b043b043e0420003e044804380431043e043a04$$ENDHEX$$
					
					if SQLCA.sqlcode = 0 then
						choose case ll_rc
							case IS <= 0
								// $$HEX6$$3e044804380431043a043004$$ENDHEX$$
								ls_error = trim (nvl (ls_err, 'null'))
								ls_Status_Load = "$$HEX22$$1e044804380431043a04300420004304340430043b0435043d0438044f0420003e0442044704350442043004$$ENDHEX$$. "+ ls_error
								
							case else
								// $$HEX17$$30043a044204200040043004410444043e0440043c04380440043e04320430043d04$$ENDHEX$$
								dw_list.SetItem (ll_row, "rep_state", 'Z')   //$$HEX23$$1c0435043d044f0435043c04200041044204300442044304410420003e0442044704510442043004200032042000$$ENDHEX$$DW 
								ls_Status_Load = "$$HEX19$$1e044204470451044204200040043004410444043e0440043c04380440043e04320430043d04$$ENDHEX$$."
						end choose
					else
						ls_error = '$$HEX9$$1e044804380431043a043004200011041404$$ENDHEX$$: '+ SQLCA.sqlerrtext 
						ls_Status_Load = "$$HEX22$$1e044804380431043a04300420004304340430043b0435043d0438044f0420003e0442044704350442043004$$ENDHEX$$. "+ SQLCA.sqlerrtext 
					end if
					sqlca.of_restoreautocommit ()
					
				else
					li_count = 0
					//if nvl(dw_list.GetItemDecimal(ll_row, "export_status"), 0) <> 0 then
					if li_export_status_OSS <> 0 then
						ls_Status_Load = "$$HEX32$$1d043504200037043004320435044004480435043d0420004d043a0441043f043e044004420420003e04420447043504420430042000320420001e0421042104$$ENDHEX$$. $$HEX20$$180437043c0435043d0435043d043804350420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$."								
					else
						SELECT count(*) into :li_count
						from ais_commission where rep_id = :ll_rep_id and IsNull(flag_correct, 'U') = 'R'
						USING SQLCA;
						
						IF nvl(li_count, 0) > 0 THEN
							ls_Status_Load = "$$HEX16$$120420003e044204470435044204350420003504410442044c0420001a041204$$ENDHEX$$, $$HEX29$$32043a043b044e04470435043d043d044b0435042000320420003604430440043d0430043b042000380437043c0435043d0435043d0438043904$$ENDHEX$$. $$HEX19$$1e043f04350440043004460438044f0420003d04350432043e0437043c043e0436043d043004$$ENDHEX$$."								
						ELSE
							li_res = sqlca.usp_delete_report(ll_rep_id)
							if sqlca.sqlcode <> 0 or li_res < 0 then
								ls_error = sqlca.sqlerrtext
								sqlca.of_rollback()
								ls_Status_Load = "$$HEX22$$1e044804380431043a04300420004304340430043b0435043d0438044f0420003e0442044704350442043004$$ENDHEX$$."								
							else
								sqlca.of_commit()
								ls_Status_Load = "$$HEX19$$1e044204470451044204200040043004410444043e0440043c04380440043e04320430043d04$$ENDHEX$$."		//$$HEX13$$1f043804480435043c0420003a043e043c043c0435043d044204$$ENDHEX$$
								dw_list.SetItem(ll_row, "rep_state", 'Z')			//$$HEX23$$1c0435043d044f0435043c04200041044204300442044304410420003e0442044704510442043004200032042000$$ENDHEX$$DW 
																							// $$HEX32$$120420004204300431043b0438044604350420003e0442044704350442043e04320420003e043d0420004304360435042000380437043c0435043d0451043d04$$ENDHEX$$! $$HEX7$$1f043e0442043e043c0443042000$$ENDHEX$$Update $$HEX11$$3d04350420003d044304360435043d04200038042000$$ENDHEX$$retrieve $$HEX4$$42043e0436043504$$ENDHEX$$.
																							//lb_update = TRUE
																							//lb_retrieve = TRUE
							end if
						END IF
					end if
				end if
			end if			
																							//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
			dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)	
																							//$$HEX12$$18042000340435043b04300435043c042000320438043404$$ENDHEX$$, $$HEX31$$470442043e0420003d0438044704350433043e042000320420004104420440043e043a04350420003d04350420003c0435043d044f043b043e0441044c04$$ENDHEX$$.
			dw_list.SetItemStatus(ll_row, 0, Primary!, NotModified!)
			
		CASE "$$HEX21$$12044b0432043e04340420003e0442044704350442043e0432042000320420004404300439043b044b04$$ENDHEX$$", "$$HEX15$$1f043504470430044204300442044c0420003e0442044704350442044b04$$ENDHEX$$", "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF", "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel", &
			'$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$', '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$', & 
			'$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$'
																							/* SYBASE-14808 - '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$', '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$'*/
			
			if ls_action = "$$HEX15$$1f043504470430044204300442044c0420003e0442044704350442044b04$$ENDHEX$$" or  ls_action = "$$HEX21$$12044b0432043e04340420003e0442044704350442043e0432042000320420004404300439043b044b04$$ENDHEX$$" then
//				if  not isnull(dw_list.object.prior_rep_id[ll_row]) and ls_rep_com_type <> 'R' then  //mol070526
//					MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$",'$$HEX11$$14043b044f0420003e0442044704350442043e043204$$ENDHEX$$,$$HEX33$$38043c0435044e0449043804450420003f044004350434043204300440043804420435043b044c043d044b043504200034043e043a0443043c0435043d0442044b04$$ENDHEX$$,$$HEX18$$3204400435043c0435043d043d043e042000370430043f0440043504480435043d043e04$$ENDHEX$$~r'+'$$HEX18$$32044b0432043e043404380442044c0420003d04300420003f0435044704300442044c04$$ENDHEX$$!')
//					ll_row = dw_list.GetSelectedRow(ll_row)
//					CONTINUE
//				end if
			end if
			if ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" or  ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" then
				if not isnull(dw_list.object.prior_rep_id[ll_row]) and ls_rep_com_type <> 'R'  then
					MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$",'$$HEX24$$1d0435043b044c0437044f0420003e0442043f044004300432043b044f0442044c0420003e0442044704350442044b04$$ENDHEX$$,$$HEX33$$38043c0435044e0449043804350420003f044004350434043204300440043804420435043b044c043d044b043504200034043e043a0443043c0435043d0442044b04$$ENDHEX$$!')
					ll_row = dw_list.GetSelectedRow(ll_row)
					CONTINUE
				end if
			end if
			
			li_Ret = 0
			lb_update = False
																							//$$HEX7$$1e0431044a0435043a0442042000$$ENDHEX$$lnv_golden $$HEX34$$41043e043704340430045104420441044f04200042043e043b044c043a043e04200034043b044f0420004d0442043804450420003e043f04350440043004460438043904$$ENDHEX$$! $$HEX17$$2104310440043e04410438043c04200037043d043004470435043d0438044f042000$$ENDHEX$$Instance $$HEX10$$3f043504400435043c0435043d043d044b044504$$ENDHEX$$.
			lnv_golden.is_file_path = ""
			lnv_golden.is_file_name = ""
			lnv_golden.is_file_name_my = ""
			lnv_golden.is_file_Full_Name = ""
			ls_file_name = ""
			ls_Status_Load = ""
			ls_Status_Load = ls_action + ". "
																							//Sybase-3021 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. $$HEX48$$1f0440043e043204350440044f0435043c042000410442043004420443044104200034043e0432043504400435043d043d043e04410442043804200034043b044f0420003a043004360434043e04390420004104420440043e043a0438042000$$ENDHEX$$($$HEX6$$3e0442044704350442043004$$ENDHEX$$). $$HEX21$$2d0442043e04200034043b044f042000320441043504450420003e043f04350440043004460438043904$$ENDHEX$$.
			ll_check_dover_date = long(nvl(dw_list.object.check_dover_date[ll_row], 0))
																							//$$HEX13$$1e043104400430043104300442044b043204300435043c042000$$ENDHEX$$ib_scip_row_process = true  - $$HEX27$$3e043104350441043f043504470438043204300435043c0420003f0440043e043f04430441043a0420004104420440043e043a043804$$ENDHEX$$
			
																							// SYBASE-17698  $$HEX35$$1e0442043f044004300432043a04300420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e0432042000320420001b041a0420002000$$ENDHEX$$ABogachenkov 25.08.2025  -->>
			if ls_action = '$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$' and ll_sign_elec = 1 then
																							// $$HEX56$$34043b044f0420004d043b0435043a04420440043e043d043d044b04450420001c04100420003f0440043e0432043504400438043c042000470442043e042000380420003a0443043404300420003c043e0436043d043e0420003e0442043f044004300432043b044f0442044c042000$$ENDHEX$$($$HEX29$$3f043e04200030043d0430043b043e043304380438042000410420003e0431044b0447043d044b043c043804200030043a04420430043c043804$$ENDHEX$$):
																							// $$HEX16$$3004330435043d044204200024041b0420000900132020003f044d043f042000$$ENDHEX$$($$HEX2$$1b041a04$$ENDHEX$$)		(== $$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF) 
																							// $$HEX15$$3004330435043d044204200018041f0420000900132020003f044d043f04$$ENDHEX$$/$$HEX7$$34043804300434043e043a042000$$ENDHEX$$(== $$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF) 
																							// $$HEX16$$310440043e043a0435044004200018041f0420000900132020003f044d043f04$$ENDHEX$$/$$HEX7$$34043804300434043e043a042000$$ENDHEX$$(== $$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel) 
																							// $$HEX21$$310440043e043a043504400420002e041b04200009001320200034043804300434043e043a0420000900$$ENDHEX$$(== $$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel)
				
				if not lb_diadoc and not lb_LK then
					ls_Status_Load += "$$HEX31$$2d043b0435043a04420440043e043d043d044b04390420003c043e044204380432043004460438043e043d043d044b043904200030043a04420420003c04$$ENDHEX$$.$$HEX1$$3104$$ENDHEX$$. $$HEX32$$3e0442043f044004300432043b0435043d04200042043e043b044c043a043e042000320420001b041a04200038043b043804200014043804300434043e043a04$$ENDHEX$$. "
					li_Ret = 1
					goto Next_Step
				end if
				if ls_rep_type = 'A' and ls_agent_type = '$$HEX7$$4404380437043b04380446043e04$$ENDHEX$$' and not lb_LK then
					ls_Status_Load += "$$HEX30$$2d043b0435043a04420440043e043d043d044b04390420001c041004200034043b044f0420003004330435043d0442043004200024041b0420003c04$$ENDHEX$$.$$HEX1$$3104$$ENDHEX$$. $$HEX21$$3e0442043f044004300432043b0435043d04200042043e043b044c043a043e042000320420001b041a04$$ENDHEX$$. "
					li_Ret = 1
					goto Next_Step
				end if
				if ls_rep_type = 'B' and ls_agent_type = '$$HEX6$$4e0440043b04380446043e04$$ENDHEX$$' and not lb_diadoc then
					ls_Status_Load += "$$HEX31$$2d043b0435043a04420440043e043d043d044b04390420001c041004200034043b044f042000310440043e043a0435044004300420002e041b0420003c04$$ENDHEX$$.$$HEX1$$3104$$ENDHEX$$. $$HEX25$$3e0442043f044004300432043b0435043d04200042043e043b044c043a043e0420003204200014043804300434043e043a04$$ENDHEX$$. "
					li_Ret = 1
					goto Next_Step
				end if
			end if
			//  <<--
			
			if ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' or ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$' then
																							// SYBASE-14808 $$HEX58$$1e0442043f044004300432043a04300420003804200041043e044504400430043d0435043d04380435042000320420003f0430043f043a04430420003e0442044704350442043e04320420003f043e04200048044204300442043d044b043c0420003f0440043e04340430043204460430043c04$$ENDHEX$$
																							// $$HEX26$$350441043b04380420003e04420447043504420420003d04350420003f043e0420003f0440043e04340430043204460430043c04$$ENDHEX$$, $$HEX13$$42043e0420003f0440043e043f04430441043a04300435043c04$$ENDHEX$$
				if nvl (dw_list.object.rep_type[ll_row],'') <> 'S' then 
					ls_Status_Load += "$$HEX21$$1e04420447043504420420003d04350420003f043e0420003f0440043e04340430043204460430043c04$$ENDHEX$$! "
					li_Ret = 1
					goto Next_Step
				end if
																						// $$HEX34$$1f0440043e043204350440043a04300420003f043e04320442043e0440043d043e04390420003e0442043f044004300432043a04380420003e0442044704350442043004$$ENDHEX$$. $$HEX17$$12043e0437043c043e0436043d044b04350420004104420430044204430441044b04$$ENDHEX$$:
																						// ls_send_state= 'N' - "$$HEX5$$1d043e0432044b043904$$ENDHEX$$"
																						// 					'S' - "$$HEX9$$1e0442043f044004300432043b0435043d04$$ENDHEX$$" ($$HEX19$$380441043f043e043b044c04370443043504420441044f04200034043b044f04200034044004$$ENDHEX$$. $$HEX17$$3e043f0435044004300446043804390420003e0442043f044004300432043a043804$$ENDHEX$$)
																						//						'P' - "$$HEX9$$1e0442043f044004300432043b0435043d04$$ENDHEX$$" $$HEX25$$3f044004350434043204300440043804420435043b044c043d044b04390420003e04420447043504420420003f043e042000$$ENDHEX$$email
																						//						'F' - "$$HEX9$$1e0442043f044004300432043b0435043d04$$ENDHEX$$" $$HEX18$$380442043e0433043e0432044b04390420003e04420447043504420420003f043e042000$$ENDHEX$$email
																						//	!!! $$HEX39$$3f044004380420003e0442043f044004300432043a0435042000380442043e0433043e0432043e0433043e0420003e044204470435044204300420003f0440043e043204350440044f0442044c04$$ENDHEX$$, $$HEX34$$470442043e04200031044b043b0420003e0442043f044004300432043b0435043d0420003f044004350434043204300440043804420435043b044c043d044b0439042000$$ENDHEX$$ls_send_state = 'P'
				lb_repeat=true
				
				if ls_send_state = 'F' then
					ls_text = '$$HEX35$$230436043504200031044b043b0420003e0442043f044004300432043b0435043d042000380442043e0433043e0432044b04390420003e044204470435044204200016212000$$ENDHEX$$'+ ls_rep_number
					ls_text += '~n$$HEX22$$1e0442043f04400430043204380442044c042000350433043e0420003f043e04320442043e0440043d043e04$$ENDHEX$$?'
					
				elseif ls_send_state = 'P' and ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' then
					ls_text = '$$HEX8$$1e044204470435044204200016212000$$ENDHEX$$'+ ls_rep_number + ' $$HEX32$$430436043504200031044b043b0420003e0442043f044004300432043b0435043d0420003f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$!'
					ls_text += '~n$$HEX22$$1e0442043f04400430043204380442044c042000350433043e0420003f043e04320442043e0440043d043e04$$ENDHEX$$?'
					
				elseif ls_send_state = 'N' and ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$' then
					ls_text = '$$HEX8$$1e044204470435044204200016212000$$ENDHEX$$'+ ls_rep_number + ' $$HEX35$$35044904350420003d043504200031044b043b0420003e0442043f044004300432043b0435043d0420003f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$!'
					ls_text += '~n$$HEX28$$12044104350420004004300432043d043e0420003e0442043f04400430043204380442044c042000380442043e0433043e0432044b043904$$ENDHEX$$?'
					lb_repeat=false
				else
					ls_text = ''
				end if
				if ls_text <> '' then
					if not lb_noask then
						
						openWithParm (w_ask_and_remember, ls_action +'$'+ ls_text)
						
						ls_text = nvl (Message.StringParm, '-1')
			
						if ls_text = '-1' then
							ls_Status_Load += "$$HEX28$$12043d0443044204400435043d043d044f044f0420003e044804380431043a04300420003f04400438043b043e04360435043d0438044f04$$ENDHEX$$!"
							li_Ret = 1
							goto Next_Step
						else
							if mid (ls_text, 2, 1) = '1' then lb_noask = true
							ls_ask_remember = left (ls_text, 1)
						end if
					end if
					if ls_ask_remember = '1' then
						if lb_repeat then
							ls_Status_Load += "$$HEX25$$1f043e04320442043e0440043d0430044f0420003e0442043f044004300432043a04300420003e0442044704510442043004$$ENDHEX$$. "
						else
							ls_Status_Load += "$$HEX46$$1e0442043f044004300432043a0430042000380442043e0433043e0432043e0433043e0420003e0442044704510442043004200031043504370420003f044004350434043204300440043804420435043b044c043d043e0433043e04$$ENDHEX$$. "
						end if
					else
						if lb_repeat then
							ls_Status_Load += "$$HEX23$$1e0442044704510442042000430436043504200031044b043b0420003e0442043f044004300432043b0435043d04$$ENDHEX$$! "
						else
							ls_Status_Load += "$$HEX42$$15044904350420003d043504200031044b043b0420003e0442043f044004300432043b0435043d0420003f044004350434043204300440043804420435043b044c043d044b04390420003e044204470435044204$$ENDHEX$$! "
						end if
						li_Ret = 1
						goto Next_Step
					end if
				end if
				
			else
				if ll_check_dover_date > 0 then
					if ll_sign_elec = 1 and ib_auto then				//$$HEX62$$14043b044f04200040043504360438043c04300420003004320442043e043c043004420438044704350441043a043e04390420003e0431044004300431043e0442043a04380420004d043b0435043a04420440043e043d043d044b044504200030043a0442043e04320420004304310438044004300435043c042000$$ENDHEX$$MessageBox.
						ll_RC = 1 											//$$HEX28$$1a0430043a04200031044b0420003f043e043b044c0437043e0432043004420435043b044c0420003e04420432043504420438043b042000$$ENDHEX$$Yes!
					else
																				//$$HEX8$$170430044f0432043a04300420001621$$ENDHEX$$10599546 $$HEX2$$14202000$$ENDHEX$$AIS. $$HEX27$$1e044804380431043a04300420003f044004380420003e0431044004300431043e0442043a04350420003e0442044704350442043004$$ENDHEX$$. 
																				//$$HEX40$$1a0430043604340443044e04200032044b0433044004430437043a0443042000320441043f043b044b04320430043504420420003f043e0434043e0431043d043e04350420003e043a043d043e044e04$$ENDHEX$$. //$$HEX40$$17043004200032044b0433044004430437043a04430420003c043e043604350442042000320441043f043b044b043204300442044c0420003d0435043e0434043d043e043a044004300442043d043e04$$ENDHEX$$, $$HEX37$$3c043e0436043d043e042000470442043e0431044b0420003d04300420003004320442043e043c043004420435042000410430043c0420003d043004360438043c0430043b042000ab00$$ENDHEX$$yes$$HEX1$$bb00$$ENDHEX$$, $$HEX27$$470442043e0431044b0420003d043504200042043e0440043c043e043704380442044c04200032044b0433044004430437043a044304$$ENDHEX$$?
																				//2021-12-15 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.  $$HEX8$$2304310438044004300435043c042000$$ENDHEX$$MessageBox $$HEX20$$3804200034043b044f042000310443043c04300436043d044b044504200030043a0442043e043204$$ENDHEX$$.
																				//ll_RC = MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$. $$HEX8$$14043504390441044204320438043504$$ENDHEX$$.", ls_name + "~r$$HEX60$$1d043e043c0435044004200034043e0432043504400435043d043d043e0441044204380420003f043e0434043f043804410430043d0442043004200013042004210420003d043504200034043504390441044204320443043504420420003d04300420003404300442044304200030043a04420430042000$$ENDHEX$$~r~r" + & 
																				//				"$$HEX31$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504200034043504390441044204320438044f042000$$ENDHEX$$'" + ls_action + "'?", Question!, YesNo!)
						ll_RC = 1 											//$$HEX28$$1a0430043a04200031044b0420003f043e043b044c0437043e0432043004420435043b044c0420003e04420432043504420438043b042000$$ENDHEX$$Yes!
					end if
					ls_Status_Load = ls_Status_Load + "$$HEX59$$1d043e043c0435044004200034043e0432043504400435043d043d043e0441044204380420003f043e0434043f043804410430043d0442043004200013042004210420003d043504200034043504390441044204320443043504420420003d04300420003404300442044304200030043a0442043004$$ENDHEX$$."
					if ll_RC = 1 then ls_Status_Load = ls_Status_Load + " $$HEX18$$12044b043304400443043604300435043c0420003a0430043a0420003504410442044c04$$ENDHEX$$."
					if ll_RC = 2 then li_Ret = 1
					if li_Ret > 0 then
						goto Next_Step
					end if
				end if
			end if
																//SYBASE-7453 $$HEX3$$100418042104$$ENDHEX$$. $$HEX3$$2d0426041f04$$ENDHEX$$. $$HEX23$$14043e043f043e043b043d0435043d043804350420003f043e04200040043504350441044204400430043c042000$$ENDHEX$$+ $$HEX8$$1f0440043e043204350440043a043804$$ENDHEX$$. $$HEX6$$1f0443043d043a0442042000$$ENDHEX$$3.  $$HEX44$$4104200043044704510442043e043c042000380437043c0435043d0435043d0438044f042000430441043b043e043204380439042000320420003a043e043c043c0435043d044204300440043804380420003e0442042000$$ENDHEX$$26/$$HEX3$$300432043304$$ENDHEX$$/21 17:00
																//$$HEX67$$370430043a0430043704470438043a043804200045043e0442044f0442042000470442043e0431044b04200010041804210420003004320442043e043c043004420438044704350441043a043804200038043d04380446043804380440043e04320430043b0420003d0430043604300442043804350420003a043d043e043f043a0438042000$$ENDHEX$$"$$HEX15$$1f0440043e04320435044004380442044c042000410443043c043c044304$$ENDHEX$$" $$HEX27$$3f043504400435043404200032044b043f043e043b043d0435043d04380435043c04200034043504390441044204320438044f042000$$ENDHEX$$"$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$pdf".
																//2021-09-15 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX59$$210447043804420430044e042000460435043b04350441043e043e0431044004300437043d044b043c042000340435043b04300442044c0420004d0442043e0420003f044004380420003b044e0431043e04390420003e043f043504400430044604380438042000320420004d0442043e043c042000$$ENDHEX$$CASE. $$HEX13$$17043004470435043c0420003d0430043c04200010043a044204$$ENDHEX$$, $$HEX39$$33043404350420003d043504200041043e0432043f043004340430044e0442042000410443043c043c044b04200032042000480430043f043a04350420003804200032042000420435043b043504$$ENDHEX$$.
																//if ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" or ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" then
				
																//$$HEX69$$1f0440043e043204350440043a04300420003e044204470451044204300420003d0430042000410443043c043c04430420003e04420447045104420430042000320420003a043004400442043e0447043a043504200038042000410443043c043c04430420003a043e043c04380441044104380439042000320420003e04420447045104420435042000$$ENDHEX$$($$HEX5$$38043704200011041404$$ENDHEX$$).
			
			if ls_cash_flow_code_dvou = '378' then
				// SYBASE-17221  $$HEX60$$14043e044004300431043e0442043a043004200038043d044204350440044404350439044104300420003e0442044704350442043e043204200034043b044f0420004304470435044204300420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e04320420002000$$ENDHEX$$ABogachenkov 23.07.2025
				// $$HEX16$$3d0435044704350433043e0420003f0440043e043204350440044f0442044c04$$ENDHEX$$, $$HEX16$$3a043e043c04380441044104380439042000420430043c0420003d0435044204$$ENDHEX$$
				
				//$$HEX32$$270438044204300435043c042000410443043c043c04430420003e044204470451044204300420003804370420003a043004400442043e0447043a0438042000$$ENDHEX$$($$HEX14$$3f043e04200030043d0430043b043e04330438043804200041042000$$ENDHEX$$'379')
				ld_rep_sum = nvl(dw_list.GetItemDecimal(ll_row, "rep_sum"), 0)
				ld_rep_com_sum = ld_rep_sum
				
			else
				ld_rep_sum = 0
				ld_rep_com_sum = 0
																//$$HEX31$$270438044204300435043c042000410443043c043c04430420003e044204470451044204300420003804370420003a043004400442043e0447043a043804$$ENDHEX$$
				ld_rep_sum = nvl(dw_list.GetItemDecimal(ll_row, "rep_sum"), 0)
																//$$HEX30$$270438044204300435043c042000410443043c043c04430420003a043e043c04380441044104380439042000320420003e0442044704510442043504$$ENDHEX$$
																//SELECT sum(upd_com_sum) INTO :ld_rep_com_sum FROM ais_commission where rep_id = :ll_rep_id USING sqlca;
																//$$HEX30$$270438044204300435043c04200030043a044204430430043b044c043d044b0435042000340430043d043d044b043504200038043704200011041404$$ENDHEX$$, $$HEX17$$37043d043004470435043d0438044f0420003204200041043f04380441043a043504$$ENDHEX$$/$$HEX34$$3a043004400442043e0447043a04350420003e044204470451044204300420003c043e043304430442042000430436043504200043044104420430044004350442044c04$$ENDHEX$$, $$HEX44$$350441043b0438042000380434045104420420003e043f04350440043004460438044f0420003f043e04200031043e043b044c0448043e043c04430420004704380441043b04430420003e0442044704510442043e043204$$ENDHEX$$
				dec	ld_rep_sum_db
				string	ls_rep_state_db
				string	ls_send_state_db
				SELECT ar.rep_state, ar.send_state, ar.rep_sum, kv_sum = sum(ac.upd_com_sum)
				INTO :ls_rep_state_db, :ls_send_state_db, :ld_rep_sum_db, :ld_rep_com_sum
				FROM ais_report ar
				join ais_commission ac on ar.rep_id = ac.rep_id
				where ar.rep_id = :ll_rep_id		//1529352 - $$HEX36$$320420004d0442043e043c0420003e04420447045104420435042000410443043c043c044b0420003d043504200041043e0432043f043004340430044e04420420003d0430042000$$ENDHEX$$2021-09-15
				group by ar.rep_id, ar.rep_state, ar.send_state, ar.rep_sum
				USING sqlca;
				
																//$$HEX9$$1a043e043b043e043c043804350446042000$$ENDHEX$$26.02.2025 sybase-16145
				if ls_cash_flow_code_dvou = '379' or ls_rep_com_type = 'R' then
					sqlca.SQLCode = 0
					ld_rep_sum_db = ld_rep_sum
					ld_rep_com_sum = ld_rep_sum
				end if
				
				if sqlca.SQLCode <> 0  then
					ls_Status_Load = ls_Status_Load + "$$HEX42$$1e044804380431043a04300420003f044004380420003f0440043e043204350440043a0435042000410443043c043c044b04200038042000410442043004420443044104300420003e0442044704510442043004$$ENDHEX$$. " + sqlca.sqlerrtext
					li_Ret = 1
					goto Next_Step
				end if
				if ld_rep_sum = ld_rep_sum_db then
																//$$HEX40$$210443043c043c04300420003e04420447045104420430042000320420003a043004400442043e0447043a0435042000380420003204200014041104200041043e0432043f043004340430044e044204$$ENDHEX$$.
				else
																//$$HEX42$$210443043c043c04300420003e04420447045104420430042000320420003a043004400442043e0447043a043504200038042000320420001404110420004004300437043b043804470430044e04420441044f04$$ENDHEX$$.
																//$$HEX6$$1f043e0445043e0436043504$$ENDHEX$$, $$HEX24$$3f043e043a04300420003e044204470451044204200031044b043b0420003d04300420004d043a04400430043d043504$$ENDHEX$$, $$HEX11$$350433043e04200043043604350420003a0442043e04$$ENDHEX$$-$$HEX11$$42043e042000380441043f0440043004320438043b04$$ENDHEX$$, $$HEX41$$31044304340435043c042000380441043f043e043b044c0437043e043204300442044c04200030043a044204430430043b044c043d0443044e042000410443043c043c044304200038043704200011041404$$ENDHEX$$.
					ld_rep_sum = ld_rep_sum_db
				end if
				
				if ld_rep_sum = ld_rep_com_sum then
																//$$HEX59$$210443043c043c04300420003e04420447045104420430042000320420003a043004400442043e0447043a043504200038042000410443043c043c04300420003a043e043c04380441044104380439042000320420003e0442044704510442043504200041043e0432043f043004340430044e044204$$ENDHEX$$, $$HEX37$$3c043e04360435043c04200032044b043304400443043704380442044c04200030043a0442042000320420003f0435044704300442043d0443044e04200044043e0440043c0443042000$$ENDHEX$$($$HEX4$$4404300439043b04$$ENDHEX$$).
				else
																//$$HEX61$$210443043c043c04300420003e04420447045104420430042000320420003a043004400442043e0447043a043504200038042000410443043c043c04300420003a043e043c04380441044104380439042000320420003e044204470451044204350420004004300437043b043804470430044e04420441044f04$$ENDHEX$$, $$HEX37$$3d04300434043e0420003e0431043d043e043204380442044c042000410443043c043c0443042000320420003a043004400442043e0447043a04350420003e0442044704510442043004$$ENDHEX$$.
																//$$HEX6$$1f043e0445043e0436043504$$ENDHEX$$, $$HEX3$$3a0442043e04$$ENDHEX$$-$$HEX35$$42043e042000380437043c0435043d0438043b04200041043f04380441043e043a0420003a043e043c04380441044104380439042000320420003e0442044704510442043504$$ENDHEX$$, $$HEX41$$31044304340435043c042000380441043f043e043b044c0437043e043204300442044c04200030043a044204430430043b044c043d0443044e042000410443043c043c044304200038043704200011041404$$ENDHEX$$.
					if ls_rep_com_type <> 'R' then											
																
					ls_Status_Load = ls_Status_Load + "$$HEX56$$210443043c043c0430042000320420003a043004400442043e0447043a04350420003e044204470451044204300420003d04350420004004300432043d0430042000410443043c043c04350420003a043e043c04380441044104380439042000320420003e0442044704510442043504$$ENDHEX$$. $$HEX24$$1e0431043d043e0432043b044f0435043c042000410443043c043c0443042000320420003e0442044704510442043504$$ENDHEX$$."
					ld_rep_sum = ld_rep_com_sum
					UPDATE ais_report set rep_sum = :ld_rep_sum
					WHERE rep_id = :ll_rep_id
					USING SQLCA;
					if sqlca.SQLCode <> 0  then
						ls_Status_Load = ls_Status_Load + "$$HEX34$$1e044804380431043a04300420003f044004380420003e0431043d043e0432043b0435043d04380438042000410443043c043c044b0420003e0442044704510442043004$$ENDHEX$$. " + sqlca.sqlerrtext
						sqlca.of_rollback()
						li_Ret = 1
						goto Next_Step
					end if
					sqlca.of_commit()
					dw_list.SetItem(ll_row, "rep_sum", ld_rep_com_sum)
					dw_list.AcceptText()
					dw_list.ResetUpdate()
					end if
				end if
			end if
			
			if ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" or ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" or ls_action = '$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$' then		
																// $$HEX31$$230441043b043e0432043804350420003f043504400435043d0451044104200041044e0434043004200041043e0420004104420440043e043a0438042000$$ENDHEX$$767
																//SYBASE-7293 $$HEX55$$2d0426041f0420001a043e044004400435043a044204380440043e0432043a04300420003f0440043e043204350440043e043a0420003f044004380420003e0442043f044004300432043a043804200030043a044204300420003d04300420003f043e0434043f04380441044c04$$ENDHEX$$. $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2020-10-29
																//$$HEX31$$14043b044f0420002d043b0435043a04420440043e043d043d044b044504200010043a0442043e04320420003e043f043504400430044604380438042000$$ENDHEX$$"$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" $$HEX2$$38042000$$ENDHEX$$"$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" 
																//$$HEX39$$40043004370440043504480435043d044b04200042043e043b044c043a043e04200034043b044f0420003e0442044704510442043e04320420003204200041044204300442044304410435042000$$ENDHEX$$"$$HEX5$$1d043e0432044b043904$$ENDHEX$$"!
				if ll_sign_elec = 1 then					//$$HEX16$$10043a04420420002d043b0435043a04420440043e043d043d044b0439040900$$ENDHEX$$
					if Not(ls_state = 'N') then			//  $$HEX19$$1e04420447045104420420003d04350420003204200041044204300442044304410435042000$$ENDHEX$$"$$HEX5$$1d043e0432044b043904$$ENDHEX$$"
						if Not ib_auto then
							MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$.", ls_name + "~r$$HEX17$$1e04420447045104420420002d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$!~r~r" + & 
												"$$HEX30$$21044204300442044304410420003e044204470451044204300420003e0442043b043804470435043d0420003e04420420001d043e0432044b043904$$ENDHEX$$, $$HEX38$$3e0442043f044004300432043a04300420002d043b0435043a04420440043e043d043d043e0433043e0420003e04420447045104420430042000370430043f0440043504490435043d043004$$ENDHEX$$!", StopSign!, OK!)
						end if
						ls_Status_Load = ls_Status_Load + "$$HEX30$$21044204300442044304410420003e044204470451044204300420003e0442043b043804470435043d0420003e04420420001d043e0432044b043904$$ENDHEX$$, $$HEX38$$3e0442043f044004300432043a04300420002d043b0435043a04420440043e043d043d043e0433043e0420003e04420447045104420430042000370430043f0440043504490435043d043004$$ENDHEX$$!"
						li_Ret = 1
						goto Next_Step
					end if
				end if
																//SYBASE-10482 $$HEX53$$21043d044f0442044c04200031043b043e043a04380440043e0432043a04430420003d043004200040043e043b044c042000310440043e043a043504400420003f044004380420003e0442043f044004300432043a043504200030043a0442043e043204200032042000$$ENDHEX$$sign.me
																//$$HEX5$$220430043a0436043504$$ENDHEX$$, $$HEX65$$3d0435043e04310445043e04340438043c043e0420004004350430043b04380437043e043204300442044c0420003a043e043d04420440043e043b044c0420003d04300420003a043e043c0430043d04340443042000340435043904410442043204380435042000ab001e0442043f04400430043204380442044c04200032042000$$ENDHEX$$Excel$$HEX45$$bb00200038042000370430043f04400435044904300442044c04200032044b043f043e043b043d0435043d043804350420004d0442043e0433043e04200034043504390441044204320438044f0420003f043e0420004d043b04$$ENDHEX$$.$$HEX5$$30043a04420430043c04$$ENDHEX$$.
																//$$HEX39$$14043b044f0420002d043b0435043a04420440043e043d043d044b044504200030043a0442043e043204200034043e043f0443044104420438043c043e04200042043e043b044c043a043e042000$$ENDHEX$$"$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF".
				if ll_sign_elec = 1 then					//$$HEX16$$10043a04420420002d043b0435043a04420440043e043d043d044b0439040900$$ENDHEX$$
					if ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" and not (lb_diadoc or lb_LK) then
						if Not ib_auto then
							MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$.", ls_name + "~r$$HEX17$$1e04420447045104420420002d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$!~r~r" + & 
												"$$HEX9$$140435043904410442043204380435042000$$ENDHEX$$'$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel' $$HEX33$$34043b044f0420002d043b0435043a04420440043e043d043d043e0433043e0420003e04420447045104420430042000370430043f0440043504490435043d043e04$$ENDHEX$$!", StopSign!, OK!)
						end if
						ls_Status_Load = ls_Status_Load + "$$HEX9$$140435043904410442043204380435042000$$ENDHEX$$'$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel' $$HEX33$$34043b044f0420002d043b0435043a04420440043e043d043d043e0433043e0420003e04420447045104420430042000370430043f0440043504490435043d043e04$$ENDHEX$$!"
						li_Ret = 1
						goto Next_Step
					end if
				end if
																//$$HEX49$$1f043e043b044c0437043e0432043004420435043b043804200045043e0442044f04420420003e0442043f044004300432043b044f0442044c0420003b044e0431044b0435042000310443043c04300436043d044b043504200030043a0442044b04$$ENDHEX$$, $$HEX38$$4d043b0435043a0442043e0440043d043d044b04350420003f043e04320442043e0440043d043e0420003e0442043f044004300432043b044f0442044c0420003d0435043b044c0437044f04$$ENDHEX$$!
				if ls_send_state = 'S' then				// $$HEX23$$1e0442044704510442042000430436043504200031044b043b0420003e0442043f044004300432043b0435043d04$$ENDHEX$$.
					if ll_sign_elec = 1 then
						if Not ib_auto then					//$$HEX62$$14043b044f04200040043504360438043c04300420003004320442043e043c043004420438044704350441043a043e04390420003e0431044004300431043e0442043a04380420004d043b0435043a04420440043e043d043d044b044504200030043a0442043e04320420004304310438044004300435043c042000$$ENDHEX$$MessageBox.
							MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$.", ls_name + "~r$$HEX17$$1e04420447045104420420002d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$!~r~r" + & 
												"$$HEX25$$1e0442043f04400430043204380442044c0420003f043e04320442043e0440043d043e0420003d0435043b044c0437044f04$$ENDHEX$$, $$HEX27$$3c043e0436043d043e04200042043e043b044c043a043e04200040043004410444043e0440043c04380440043e043204300442044c04$$ENDHEX$$?", Question!, OK!)
						end if
						ls_Status_Load = ls_Status_Load + "$$HEX48$$1f043e04320442043e0440043d0430044f0420003e0442043f044004300432043a04300420002d043b0435043a04420440043e043d043d043e0433043e0420003e04420447045104420430042000370430043f0440043504490435043d043004$$ENDHEX$$."
						li_Ret = 1
						goto Next_Step
					else
						if MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$.", ls_name + "~r$$HEX23$$1e0442044704510442042000430436043504200031044b043b0420003e0442043f044004300432043b0435043d04$$ENDHEX$$!~r~r" + & 
											"$$HEX22$$1e0442043f04400430043204380442044c042000350433043e0420003f043e04320442043e0440043d043e04$$ENDHEX$$?", Question!, YesNo!) = 1 then
							ls_Status_Load = ls_Status_Load + "$$HEX25$$1f043e04320442043e0440043d0430044f0420003e0442043f044004300432043a04300420003e0442044704510442043004$$ENDHEX$$."
						else
							ls_Status_Load = ls_Status_Load + "$$HEX23$$1e0442044704510442042000430436043504200031044b043b0420003e0442043f044004300432043b0435043d04$$ENDHEX$$!"
							li_Ret = 1
							goto Next_Step
						end if
					end if
				end if
			end if
																//$$HEX27$$1f0440043e04410442043004320438043c04200044043b0430043304380420003e0442043f044004300432043a043804200032042000$$ENDHEX$$PDF $$HEX2$$38042000$$ENDHEX$$Excel
																//$$HEX40$$21043e043204410435043c0420003d04350420003f043e043d044f043b0420003d04300437043d043004470435043d0438044f0420004d0442043e0433043e0420003404350439044104420432043004$$ENDHEX$$: $$HEX29$$3f0440043804410432043e04380442044c0420003f043504400435043c0435043d043d044b043c04200037043d043004470435043d0438044f04$$ENDHEX$$, $$HEX28$$3a043e0442043e0440044b04350420003d04380433043404350420003d0435042000380441043f043e043b044c0437044304420441044f04$$ENDHEX$$.
																//boolean 	ib_save_pdf
																//boolean 	ib_save_excel

			if ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' or ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$' then
				lnv_golden.uf_set_state_send (False, True)  // (pdf, excel)  ???	$$HEX12$$3d04300434043e0420003b04380420004d0442043e042000$$ENDHEX$$// SYBASE-14808
			else
																//$$HEX11$$1c043e043b043e0447043d0438043a043e0432040900$$ENDHEX$$// ??? $$HEX57$$350441043b04380420003f043e043b044c0437043e0432043004420435043b044c04200032044b04480435042000370430043f0440043e04410438043b0420003f043e04320442043e0440043d0443044e0420003e0442043f044004300432043a04430420003e0442044704350442043004$$ENDHEX$$, $$HEX11$$42043e042000340430043d043d0430044f0420004404$$ENDHEX$$-$$HEX23$$460438044f0420004d0442043e0420004104340435043b04300442044c0420003d04350420003404300441044204$$ENDHEX$$
				select   dbo.fn_get_rep_avalible_now (:ll_rep_id,:ll_sign_elec) into :ls_avalible  from  (select 1)t;			
				if ls_avalible = "N" and ( ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" or  ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel"  &
					 or ls_action = '$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$') then     // $$HEX36$$3d04300434043e0420003b04380420004d0442043e04200034043b044f0420003c043e044204380432043004460438043e043d043d043e0433043e04200030043a04420430042000$$ENDHEX$$???
					ls_Status_Load = ls_Status_Load + '$$HEX23$$1e0442044704510442042000430436043504200031044b043b0420003e0442043f044004300432043b0435043d04$$ENDHEX$$!'
					li_Ret = 1
					goto Next_Step
				end if
			end if
			if ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" and lb_LK or ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" and not lb_diadoc then lnv_golden.uf_set_state_send( True, false)
			if ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" and not lb_LK or ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" and lb_diadoc then lnv_golden.uf_set_state_send( False, True)
			if ls_action = "$$HEX21$$12044b0432043e04340420003e0442044704350442043e0432042000320420004404300439043b044b04$$ENDHEX$$" or ls_action = "$$HEX15$$1f043504470430044204300442044c0420003e0442044704350442044b04$$ENDHEX$$" then lnv_golden.uf_set_state_send( false, false)
			
																							//SYBASE-6796 $$HEX3$$100418042104$$ENDHEX$$. $$HEX3$$2d0426041f04$$ENDHEX$$. $$HEX30$$1e044804380431043a04380420003804200030043b0433043e044004380442043c0420003804450420003e0431044004300431043e0442043a043804$$ENDHEX$$. 2020-07-17 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.
																							//$$HEX46$$180437043c0435043d0435043d043804350420003f043e0440044f0434043a04300420003a043e043d04420440043e043b044f0420003804200044043e0440043c04380440043e04320430043d0438044f04200030043a0442043004$$ENDHEX$$.
																							//$$HEX26$$1d0435044204200041043c044b0441043b043004200044043e0440043c04380440043e043204300442044c04200030043a044204$$ENDHEX$$, $$HEX25$$350441043b04380420003d04350420003f0440043e043904340435043d044b0420003a043e043d04420440043e043b043804$$ENDHEX$$. 
																							//$$HEX69$$200430043d043504350420003f043e04470442043804200032044104350420003f0440043e043204350440043a04380420003e0441044304490435044104420432043b044f043b04380441044c0420003f043e0441043b043504200044043e0440043c04380440043e04320430043d0438044f0420004404300439043b043004200030043a0442043004$$ENDHEX$$. 
																							
																							//$$HEX48$$1d0435043e04310445043e04340438043c043e0420003f04400435043404430441043c043e0442044004350442044c04200034043e043f043e043b043d043804420435043b044c043d0443044e0420003f0440043e043204350440043a044304$$ENDHEX$$: $$HEX21$$21044204300442044304410420004d043a0441043f043e044004420430042000320420001e0421042104$$ENDHEX$$.
																							//$$HEX51$$1f044004380420003e0442043f044004300432043a043504200030043a044204300420003d04300420004d043b0435043a04420440043e043d043d0443044e0420003f043e0434043f04380441044c0420003d0435043e04310445043e04340438043c043e04$$ENDHEX$$:
																							//1. $$HEX13$$230420003204410435044504200030043a0442043e0432042000$$ENDHEX$$($$HEX24$$380420004d043b0435043a04420440043e043d043d044b043504200038042000310443043c04300436043d044b043504$$ENDHEX$$) $$HEX29$$3f0440043e04320435044004380442044c04200041044204300442044304410420004d043a0441043f043e0440044204300420001e0421042104$$ENDHEX$$. $$HEX7$$150441043b04380420001e041a04$$ENDHEX$$, $$HEX13$$42043e0420003f0440043e0434043e043b043604300435043c04$$ENDHEX$$. $$HEX5$$150441043b0438042000$$ENDHEX$$ERROR, $$HEX35$$42043e04200034043b044f042000310443043c04300436043d044b04450420003f0435044004350445043e04340438043c0420003d04300420003f0443043d043a0442042000$$ENDHEX$$3. $$HEX37$$14043b044f0420004d043b0435043a04420440043e043d043d044b04450420003e044104420430043d04300432043b0438043204300435043c0420003f0440043e044604350441044104$$ENDHEX$$. $$HEX13$$1f043804480435043c0420003e044804380431043a0443042000$$ENDHEX$$" $$HEX35$$3d0435043e04310445043e04340438043c043e042000380441043f04400430043204380442044c0420003e044804380431043a04430420004d043a0441043f043e0440043004$$ENDHEX$$"
																							//2. $$HEX41$$14043b044f0420004d043b0435043a04420440043e043d043d044b044504200030043a0442043e043204200032044b043f043e043b043d04380442044c0420003f0440043e043204350440043a0443042000$$ENDHEX$$e_mail $$HEX7$$3804200021041d0418041b042104$$ENDHEX$$. $$HEX7$$150441043b04380420003e043a04$$ENDHEX$$, $$HEX22$$42043e0420003f0435044004350445043e04340438043c0420003a0420003f0443043d043a04420443042000$$ENDHEX$$3. $$HEX8$$150441043b04380420003d0435044204$$ENDHEX$$, $$HEX49$$42043e0420003f043804480435043c04200041043e043e0442043204350441044204320443044e04490443044e0420003e044804380431043a04430420003804200030043a04420420003f0435044004350432043e04340438043c04200032042000$$ENDHEX$$"$$HEX10$$1f0440043e0431043b0435043c043d044b043904$$ENDHEX$$"
																							//3. $$HEX17$$24043e0440043c04380440043e04320430043d0438043504200030043a0442043004$$ENDHEX$$
																							//4. $$HEX15$$1e0442043f044004300432043a04300420003d04300420002d0426041f04$$ENDHEX$$/ $$HEX26$$12044b0433044004430437043a04300420003d0430042000410435044204350432043e0439042000400435044104430440044104$$ENDHEX$$
																				
																							//$$HEX44$$120432043e04340438043c0420003d043e0432044b04350420003a043e0434044b04200040043504370443043b044c04420430044204300420003f0440043e043204350440043a043804200030043a0442043e0432042000$$ENDHEX$$li_Ret = 4, li_Ret = 5. $$HEX39$$1f043e0420003d0438043c0420003d04300434043e042000340435043b04300442044c04200041043f0435044604380430043b044c043d044b04350420003e043f04350440043004460438043804$$ENDHEX$$.
																							
																							//$$HEX46$$14043e0431043004320438043c0420003f0440043e043204350440043a044304200030043a044204300420003d043004200021044204300442044304410420004d043a0441043f043e044004420430042000320420001e0421042104$$ENDHEX$$. 
																							//$$HEX3$$14043e042000$$ENDHEX$$2020-07-17 $$HEX9$$3e043f04350440043004460438044f042000$$ENDHEX$$"$$HEX23$$1f0440043e04320435044004380442044c0420004d043a0441043f043e04400442042000320420001e0421042104$$ENDHEX$$" $$HEX45$$32044b043f043e043b043d044f043b04300441044c04200042043e043b044c043a043e042000320420004004430447043d043e043c04200040043504360438043c04350420003e043f0435044004300442043e0440043e043c04$$ENDHEX$$.
																							//$$HEX60$$11044304340435043c04200032044b043f043e043b043d044f0442044c0420004d044204430420003e043f0435044004460438044e04200034043b044f0420003a043004360434043e0433043e04200030043a044204300420003f04350440043504340420003e0442043f044004300432043a043e043904$$ENDHEX$$/$$HEX9$$32044b0433044004430437043a043e043904$$ENDHEX$$, $$HEX38$$3404300431044b0420003e0431043b04350433044704380442044c0420003604380437043d044c0420003d043004480438044504200041043e0442044004430434043d0438043a043e043204$$ENDHEX$$.
																							//$$HEX16$$1a043e043404200038043704200034043504390441044204320438044f042000$$ENDHEX$$"$$HEX23$$1f0440043e04320435044004380442044c0420004d043a0441043f043e04400442042000320420001e0421042104$$ENDHEX$$"
																							//$$HEX41$$1f043e043a0430042000340435043b04300435043c0420003f0440043e043204350440043a044304200042043e043b044c043a043e04200034043b044f04200034043504390441044204320438044f042000$$ENDHEX$$"$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" $$HEX4$$38043b0438042000$$ENDHEX$$"$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel", $$HEX4$$3004200041042000$$ENDHEX$$2021-11-25 $$HEX36$$34043b044f042000320441043504450420003404350439044104420432043804390420003f043e04200032044b0433044004430437043a0435042000320420004404300439043b04$$ENDHEX$$.
																							//$$HEX80$$14043b044f042000380437043c0435043d0435043d0438044f042000410442043004420443044104300420004d043a0441043f043e044004420430042000320420001e0421042104200034043b044f04200030043a04420430042000420440043504310443043504420441044f04200041043e044504400430043d04380442044c042000380437043c0435043d0435043d0438044f0420003204200011041404$$ENDHEX$$, $$HEX15$$300420004d0442043e0420003d04350420003f0440043e04410442043e04$$ENDHEX$$.
			if ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" or ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" or ls_action = "$$HEX21$$12044b0432043e04340420003e0442044704350442043e0432042000320420004404300439043b044b04$$ENDHEX$$" or ls_action = "$$HEX15$$1f043504470430044204300442044c0420003e0442044704350442044b04$$ENDHEX$$" &
				or ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' or ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$' then
				
				if li_export_status_OSS <> 0 then
					ll_export_read_status = 0		// $$HEX3$$3a043e043b04$$ENDHEX$$-$$HEX10$$32043e042000370430043f043804410435043904$$ENDHEX$$, $$HEX15$$3f0440043e0447043804420430043d043d044b04450420001e0421042104$$ENDHEX$$-$$HEX2$$3e043c04$$ENDHEX$$
					ll_export_ok_status = 0			// $$HEX3$$3a043e043b04$$ENDHEX$$0$$HEX10$$32043e042000370430043f043804410435043904$$ENDHEX$$, $$HEX30$$430441043f04350448043d043e0420004d043a0441043f043e0440044204380440043e04320430043d043d044b0445042000320420001e0421042104$$ENDHEX$$
					ll_export_error_status = 0		// $$HEX3$$3a043e043b04$$ENDHEX$$-$$HEX10$$32043e042000370430043f043804410435043904$$ENDHEX$$, $$HEX38$$32043e043704320440043004490435043d043d044b04450420003804370420001e04210421042000410420003e044804380431043a043e04390420004d043a0441043f043e04400442043004$$ENDHEX$$
					ll_export_status = 0				// $$HEX3$$3a043e043b04$$ENDHEX$$-$$HEX10$$32043e042000370430043f043804410435043904$$ENDHEX$$, $$HEX18$$3d04350420003f0440043e0447043804420430043d043d044b04450420001e0421042104$$ENDHEX$$
					select sum(case when oc.oss_read = 1 then 1 else 0 end) ,
							sum(case when oc.oss_read = 0 then 1 else 0 end) ,
							sum(case when IsNull(cb.state, 0) = 1 then 1 
										  when oc.com_state = 'O' and cb.info  like '%Computation status is %ANNULED%' then 1
										  else 0 end), 
							sum(case when IsNull(cb.state, 0) <= 1  then 0
															when oc.com_state = 'O' and cb.info  like '%Computation status is %ANNULED%' then 0 
										  else 1 end) 
							into :ll_export_read_status, :ll_export_status, :ll_export_ok_status, :ll_export_error_status
					from oss_gb_commission oc 
						LEFT OUTER JOIN oss_gb_callback cb (INDEX id) ON (cb.id = oc.id )
					where oc.rep_id = :ll_rep_id 
					using sqlca;
					
					if sqlca.SQLCode <> 0  then
						ls_Status_Load = ls_Status_Load + "$$HEX42$$1e044804380431043a04300420003f044004380420003f0440043e043204350440043a0435042000410442043004420443044104300420004d043a0441043f043e044004420430042000320420001e0421042104$$ENDHEX$$."
						if ll_sign_elec = 1 then li_Ret = 5 			//$$HEX69$$34043b044f0420004d043b0435043a04420440043e043d043d043e0433043e04200030043a044204300420003e044104420430043d04300432043b0438043204300435043c0420003e0431044004300431043e0442043a0443042000380420003f043804480435043c04200038043d044404430420003f0440043e0420003e044804380431043a044304$$ENDHEX$$.
						if cbx_exp_oss.checked then
							li_Ret = 5									//$$HEX23$$150441043b043804200043044104420430043d043e0432043b0435043d04300420003f044204380447043a043004$$ENDHEX$$, $$HEX66$$42043e04200034043b044f0420003b044e0431043e0433043e04200030043a044204300420003e044104420430043d04300432043b0438043204300435043c0420003e0431044004300431043e0442043a0443042000380420003f043804480435043c04200038043d044404430420003f0440043e0420003e044804380431043a044304$$ENDHEX$$.
						else
							ls_Status_Load += ' $$HEX32$$1a043e043d04420440043e043b044c0420004d043a0441043f043e044004420430042000320420001e042104210420003e0442043a043b044e04470435043d04$$ENDHEX$$.'
						end if
					elseif  nvl(ll_export_error_status, 0) > 0 then	  											
																			// $$HEX24$$32043e0437043d0438043a043b04380420003e044804380431043a04380420004d043a0441043f043e04400442043004$$ENDHEX$$
						ls_Status_Load = ls_Status_Load + "$$HEX21$$1e044804380431043a04300420004d043a0441043f043e044004420430042000320420001e0421042104$$ENDHEX$$."
						dw_list.SetItem(ll_row, "export_status", 2)
						if ll_sign_elec = 1 then li_Ret = 5 			//$$HEX69$$34043b044f0420004d043b0435043a04420440043e043d043d043e0433043e04200030043a044204300420003e044104420430043d04300432043b0438043204300435043c0420003e0431044004300431043e0442043a0443042000380420003f043804480435043c04200038043d044404430420003f0440043e0420003e044804380431043a044304$$ENDHEX$$.
						if cbx_exp_oss.checked then 
							li_Ret = 5									//$$HEX23$$150441043b043804200043044104420430043d043e0432043b0435043d04300420003f044204380447043a043004$$ENDHEX$$, $$HEX66$$42043e04200034043b044f0420003b044e0431043e0433043e04200030043a044204300420003e044104420430043d04300432043b0438043204300435043c0420003e0431044004300431043e0442043a0443042000380420003f043804480435043c04200038043d044404430420003f0440043e0420003e044804380431043a044304$$ENDHEX$$.
						else
							ls_Status_Load += ' $$HEX32$$1a043e043d04420440043e043b044c0420004d043a0441043f043e044004420430042000320420001e042104210420003e0442043a043b044e04470435043d04$$ENDHEX$$.'
						end if
																			//li_Ret = 5 			//$$HEX2$$41042000$$ENDHEX$$2021-11-25 $$HEX63$$34043b044f0420003b044e0431043e0433043e04200030043a044204300420003e044104420430043d04300432043b0438043204300435043c0420003e0431044004300431043e0442043a0443042000380420003f043804480435043c04200038043d044404430420003f0440043e0420003e044804380431043a044304$$ENDHEX$$.
					elseif  nvl(ll_export_error_status, 0) = 0 and nvl(ll_export_status, 0) = 0 and & 
						nvl(ll_export_read_status, 0) = nvl(ll_export_ok_status, 0) then	
																			// $$HEX30$$4d043a0441043f043e044004420420003f0440043e04480435043b0420003d043e0440043c0430043b044c043d043e042000380420003a043e043b04$$ENDHEX$$-$$HEX23$$32043e0420003f0440043e0447043804420430043d043d044b0445042000370430043f0438044104350439042000$$ENDHEX$$= $$HEX3$$3a043e043b04$$ENDHEX$$-$$HEX19$$320443042000430441043f04350448043d044b0445042000370430043f043804410435043904$$ENDHEX$$
																			//$$HEX22$$2d043a0441043f043e04400442042000320420001e0421042104200037043004320435044004480451043d04$$ENDHEX$$. $$HEX38$$210442043004320438043c04200041044204300442044304410420001e041a042000380420003f0440043e0434043e043b043604300435043c04200040043004370433043e0432043e044004$$ENDHEX$$.
						dw_list.SetItem(ll_row, "export_status", 0)
					else
																			// $$HEX24$$4d043a0441043f043e044004420420003f043e043a04300420003d043504200037043004320435044004480451043d04$$ENDHEX$$, $$HEX3$$3a043e043b04$$ENDHEX$$-$$HEX23$$32043e0420003f0440043e0447043804420430043d043d044b0445042000370430043f0438044104350439042000$$ENDHEX$$<> $$HEX3$$3a043e043b04$$ENDHEX$$-$$HEX19$$320443042000430441043f04350448043d044b0445042000370430043f043804410435043904$$ENDHEX$$
						ls_Status_Load = ls_Status_Load + "$$HEX25$$2d043a0441043f043e04400442042000320420001e042104210420003d043504200037043004320435044004480451043d04$$ENDHEX$$."
																			//dw_list.SetItem(ll_row, "export_status", 1)		//$$HEX31$$21044204300442044304410420002d043a0441043f043e044004420430042000320420001e042104210420003d04350420003c0435043d044f0435043c04$$ENDHEX$$
						if ll_sign_elec = 1 then li_Ret = 5 			//$$HEX69$$34043b044f0420004d043b0435043a04420440043e043d043d043e0433043e04200030043a044204300420003e044104420430043d04300432043b0438043204300435043c0420003e0431044004300431043e0442043a0443042000380420003f043804480435043c04200038043d044404430420003f0440043e0420003e044804380431043a044304$$ENDHEX$$.
						if cbx_exp_oss.checked then 
							li_Ret = 5									//$$HEX23$$150441043b043804200043044104420430043d043e0432043b0435043d04300420003f044204380447043a043004$$ENDHEX$$, $$HEX66$$42043e04200034043b044f0420003b044e0431043e0433043e04200030043a044204300420003e044104420430043d04300432043b0438043204300435043c0420003e0431044004300431043e0442043a0443042000380420003f043804480435043c04200038043d044404430420003f0440043e0420003e044804380431043a044304$$ENDHEX$$.
						else
							ls_Status_Load += ' $$HEX32$$1a043e043d04420440043e043b044c0420004d043a0441043f043e044004420430042000320420001e042104210420003e0442043a043b044e04470435043d04$$ENDHEX$$.'
						end if
																			//li_Ret = 5 			//$$HEX2$$41042000$$ENDHEX$$2021-11-25 $$HEX63$$34043b044f0420003b044e0431043e0433043e04200030043a044204300420003e044104420430043d04300432043b0438043204300435043c0420003e0431044004300431043e0442043a0443042000380420003f043804480435043c04200038043d044404430420003f0440043e0420003e044804380431043a044304$$ENDHEX$$.
					end if
																			//$$HEX22$$2d043a0441043f043e04400442042000320420001e0421042104200037043004320435044004480451043d04$$ENDHEX$$. $$HEX19$$1f0440043e0434043e043b043604300435043c04200040043004370433043e0432043e044004$$ENDHEX$$.
				end if	
				if li_Ret = 5 then
					goto Next_Step										//$$HEX69$$34043b044f0420004d043b0435043a04420440043e043d043d043e0433043e04200030043a044204300420003e044104420430043d04300432043b0438043204300435043c0420003e0431044004300431043e0442043a0443042000380420003f043804480435043c04200038043d044404430420003f0440043e0420003e044804380431043a044304$$ENDHEX$$.
																			//$$HEX45$$34043b044f042000310443043c04300436043d043e0433043e04200030043a044204300420003e0431044004300431043e0442043a04430420003c043e0436043d043e0420003f0440043e0434043e043b043604300442044c04$$ENDHEX$$
				end if
			end if
																			// SYBASE-6544 $$HEX3$$100418042104$$ENDHEX$$. $$HEX3$$2d0426041f04$$ENDHEX$$. $$HEX11$$14043e043104300432043b0435043d04380435042000$$ENDHEX$$e-mail $$HEX47$$3004330435043d044204300420003f044004380420003e0442043f044004300432043a043504200030043a044204300420003d04300420004d043b0435043a04420440043e043d043d0443044e0420003f043e0434043f04380441044c04$$ENDHEX$$.
																			// SYBASE-17698  $$HEX35$$1e0442043f044004300432043a04300420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e0432042000320420001b041a0420002000$$ENDHEX$$ABogachenkov 19.08.2025  
			if ll_sign_elec = 1 and (ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" or ls_action = '$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$') and not lb_diadoc then		
																			//$$HEX7$$270438044204300435043c042000$$ENDHEX$$email $$HEX14$$3804200021041d0418041b04210420003004330435043d0442043004$$ENDHEX$$
				select ltrim(ed.entity_email), ltrim(p.pensionary)
				into :ls_AGENT_EMAIL, :ls_SNILS
				FROM dbo.ais_report ar
				inner join dbo.ais_entity ae on ae.entity_id = ar.entity_id
				inner join dbo.ais_entity_data ed on ed.entity_id = ar.entity_id and ed.date_to is null
				left join mis.dbo.person p on (p.subj_id = ae.subj_id)
				where ar.rep_id = :ll_rep_id								//1397133
				using SQLCA;
				if sqlca.sqlcode <> 0 then
					ls_Status_Load = ls_Status_Load + "$$HEX60$$1e044804380431043a04300420003f043e043b044304470435043d0438044f04200021041d0418041b04210420003804200030043404400435044104300420004d043b0435043a04420440043e043d043d043e04390420003f043e04470442044b0420003f043e0441044004350434043d0438043a043004$$ENDHEX$$. $$HEX26$$1e0442043f044004300432043a04300420003d04300420002d0426041f0420003d04350432043e0437043c043e0436043d043004$$ENDHEX$$."								
					li_Ret = 4 													//$$HEX27$$120432043e04340438043c0420003d043e0432044b04390420003a043e043404200040043504370443043b044c044204300442043004$$ENDHEX$$, $$HEX40$$3f043e0420004d0442043e043c04430420003a043e043404430420003d04300434043e042000340435043b04300442044c0420003d043e0432044b04350420003e043f04350440043004460438043804$$ENDHEX$$
					goto Next_Step
				end if
																					//$$HEX14$$1f0440043e043204350440043a043004200021041d0418041b042104$$ENDHEX$$
				if nvl(ls_SNILS, "") = "" then
					ls_Status_Load = ls_Status_Load + "$$HEX28$$230420003f043e0441044004350434043d0438043a04300420003d043504200043043a043004370430043d04200021041d0418041b042104$$ENDHEX$$. $$HEX26$$1e0442043f044004300432043a04300420003d04300420002d0426041f0420003d04350432043e0437043c043e0436043d043004$$ENDHEX$$."								
					li_Ret = 4
					goto Next_Step
				end if
																					//$$HEX48$$14043b044f04200021041d0418041b04210420003f043e043a04300420003f0440043e043204350440044f0435043c04200042043e043b044c043a043e042000440430043a0442042000350433043e0420003d0430043b043804470438044f04$$ENDHEX$$. $$HEX43$$1f0440043004320438043b044c043d043e04410442044c042000410430043c043e0433043e04200021041d0418041b04210420003f043e043a04300420003d04350420003f0440043e043204350440044f0435043c04$$ENDHEX$$. 
																					//$$HEX15$$21041d0418041b042104200038043c043504350442042000320438043404$$ENDHEX$$: $$HEX1$$ab00$$ENDHEX$$XXX-XXX-XXX YY$$HEX1$$bb00$$ENDHEX$$, $$HEX4$$3304340435042000$$ENDHEX$$XXX-XXX-XXX $$HEX18$$1420200041043e04310441044204320435043d043d043e0420003d043e043c0435044004$$ENDHEX$$, $$HEX2$$30042000$$ENDHEX$$YY $$HEX19$$142020003a043e043d04420440043e043b044c043d043e04350420004704380441043b043e04$$ENDHEX$$. 
																					//$$HEX52$$10043b0433043e044004380442043c04200044043e0440043c04380440043e04320430043d0438044f0420003a043e043d04420440043e043b044c043d043e0433043e0420004704380441043b043004200021041d0418041b0421042000420430043a043e043204$$ENDHEX$$: 
																					//1.$$HEX90$$1f0440043e043204350440043a04300420003a043e043d04420440043e043b044c043d043e0433043e0420004704380441043b0430042000210442044004300445043e0432043e0433043e0420003d043e043c0435044004300420003f0440043e0432043e0434043804420441044f04200042043e043b044c043a043e04200034043b044f0420003d043e043c04350440043e043204200031043e043b044c044804350420003d043e043c043504400430042000$$ENDHEX$$001-001-998
																					//2.$$HEX56$$1a043e043d04420440043e043b044c043d043e04350420004704380441043b043e04200021041d0418041b042104200040043004410441044704380442044b04320430043504420441044f04200041043b043504340443044e04490438043c0420003e0431044004300437043e043c04$$ENDHEX$$:
																					//1.$$HEX53$$1a0430043604340430044f04200046043804440440043004200021041d0418041b042104200043043c043d043e04360430043504420441044f0420003d04300420003d043e043c04350440042000410432043e043504390420003f043e04370438044604380438042000$$ENDHEX$$($$HEX29$$3f043e043704380446043804380420003e04420441044704380442044b04320430044e04420441044f042000410420003a043e043d0446043004$$ENDHEX$$)
																					//2.$$HEX35$$1f043e043b044304470435043d043d044b04350420003f0440043e043804370432043504340435043d0438044f042000410443043c043c043804400443044e04420441044f04$$ENDHEX$$
																					//3.$$HEX18$$150441043b0438042000410443043c043c04300420003c0435043d044c04480435042000$$ENDHEX$$100, $$HEX38$$42043e0420003a043e043d04420440043e043b044c043d043e04350420004704380441043b043e0420004004300432043d043e042000410430043c043e0439042000410443043c043c043504$$ENDHEX$$
																					//4.$$HEX17$$150441043b0438042000410443043c043c04300420004004300432043d0430042000$$ENDHEX$$100 $$HEX4$$38043b0438042000$$ENDHEX$$101, $$HEX27$$42043e0420003a043e043d04420440043e043b044c043d043e04350420004704380441043b043e0420004004300432043d043e042000$$ENDHEX$$00
																					//5.$$HEX18$$150441043b0438042000410443043c043c043004200031043e043b044c04480435042000$$ENDHEX$$101, $$HEX31$$42043e042000410443043c043c0430042000340435043b043804420441044f0420003f043e0420003e0441044204300442043a04430420003d0430042000$$ENDHEX$$101 $$HEX72$$380420003a043e043d04420440043e043b044c043d043e04350420004704380441043b043e0420003e043f0440043504340435043b044f043504420441044f0420003e0441044204300442043a043e043c0420003e0442042000340435043b0435043d0438044f04200030043d0430043b043e043304380447043d043e0420003f0443043d043a04420430043c042000$$ENDHEX$$2.3 $$HEX2$$38042000$$ENDHEX$$2.4
				
																					//$$HEX40$$1f0440043e043204350440043a0430042000300434044004350441043004200030043404400435044104300420004d043b0435043a04420440043e043d043d043e04390420003f043e04470442044b04$$ENDHEX$$
				if nvl(ls_AGENT_EMAIL, "") = "" then
					ls_Status_Load = ls_Status_Load + "$$HEX46$$230420003f043e0441044004350434043d0438043a04300420003d043504200043043a043004370430043d0420003004340440043504410420004d043b0435043a04420440043e043d043d043e04390420003f043e04470442044b04$$ENDHEX$$. $$HEX26$$1e0442043f044004300432043a04300420003d04300420002d0426041f0420003d04350432043e0437043c043e0436043d043004$$ENDHEX$$."								
					li_Ret = 4
					goto Next_Step
				end if
																					//$$HEX83$$1b043e043a0430043b044c043d0430044f04200047043004410442044c04200030043404400435044104300420004d043b0435043a04420440043e043d043d043e04390420003f043e04470442044b0420003c043e043604350442042000380441043f043e043b044c0437043e043204300442044c0420003b044e0431043e04390420003804370420004d044204380445042000410438043c0432043e043b043e0432042000$$ENDHEX$$ASCII:
																					//$$HEX37$$3f0440043e043f04380441043d044b0435042000380420004104420440043e0447043d044b04350420003b043004420438043d0441043a04380435042000310443043a0432044b042000$$ENDHEX$$A to Z $$HEX2$$38042000$$ENDHEX$$a to z
																					//$$HEX6$$46043804440440044b042000$$ENDHEX$$0 to 9
																					//$$HEX6$$42043e0447043a0430042000$$ENDHEX$$., $$HEX11$$3f04400438042000430441043b043e04320438043804$$ENDHEX$$, $$HEX48$$470442043e0420003e043d0420003d04350420004f0432043b044f043504420441044f0420003f043504400432044b043c04200038043b04380420003f043e0441043b04350434043d0438043c042000410438043c0432043e043b043e043c04$$ENDHEX$$, $$HEX19$$30042000420430043a043604350420003f04400438042000430441043b043e04320438043804$$ENDHEX$$, $$HEX36$$470442043e0420003e043d0420003d04350420003f043e044f0432043b044f043504420441044f0420003f043e0441043b04350434043e0432043004420435043b044c043d043e04$$ENDHEX$$
																					//$$HEX20$$41043f0435044604380430043b044c043d044b0435042000410438043c0432043e043b044b042000$$ENDHEX$$!#$%&'*+-/=?^_`{|}~
																					//$$HEX7$$3f0440043e04310435043b042000$$ENDHEX$$($$HEX12$$3f0440043e0441044204400430043d044104420432043e04$$ENDHEX$$) $$HEX2$$38042000$$ENDHEX$$"(),:;<>@[\] $$HEX34$$410438043c0432043e043b044b04200040043004370440043504480435043d044b042000410420003e043304400430043d043804470435043d0438044f043c0438042000$$ENDHEX$$
																					//($$HEX46$$3e043d043804200040043004370440043504480435043d044b04200042043e043b044c043a043e04200032043d04430442044004380420004104420440043e043a0438042000410420003a04300432044b0447043a0430043c043804$$ENDHEX$$, $$HEX25$$3a0430043a0420003e043f043804410430043d043e0420003204200030043104370430044604350420003d04380436043504$$ENDHEX$$, $$HEX12$$380420003a0440043e043c043504200042043e0433043e04$$ENDHEX$$, 
																					//$$HEX83$$3e0431044004300442043d043e04390420003a043e0441043e043904200047043504400442043504200038043b0438042000340432043e0439043d043e04390420003a04300432044b0447043a043504200034043e043b0436043d04300420003f04400435043404480435044104420432043e043204300442044c0420003e0431044004300442043d0430044f0420003a043e04410430044f04200047043504400442043004$$ENDHEX$$);
																					//$$HEX72$$3a043e043c043c0435043d0442043004400438043804200040043004370440043504480435043d044b042000410420003a044004430433043b044b043c043804200041043a043e0431043a0430043c04380420003d04300420003b044e0431043e043c0420003a043e043d044604350420003b043e043a0430043b044c043d043e043904200047043004410442043804$$ENDHEX$$; 
																					//$$HEX9$$3d0430043f04400438043c04350440042000$$ENDHEX$$john.smith(comment)@example.com $$HEX2$$38042000$$ENDHEX$$(comment)john.smith@example.com 
																					//$$HEX17$$3e043104300420004d043a0432043804320430043b0435043d0442043d043e042000$$ENDHEX$$john.smith@example.com
																	
																					//$$HEX8$$38043d044204350440043d0435044204$$ENDHEX$$-$$HEX10$$4104420430043d0434043004400442044b042000$$ENDHEX$$($$HEX19$$370430043f0440043e04410420003a043e043c043c0435043d04420430044004380435043204$$ENDHEX$$) $$HEX27$$34043b044f0420003f0440043e0442043e043a043e043b043e04320420003f044004350434043f04380441044b04320430044e044204$$ENDHEX$$, 
																					//$$HEX62$$470442043e0420003c04350442043a043804200038043c0435043d043804200045043e0441044204300420003a043e043c043f043e043d0435043d044204300420003c043e04330443044204200041043e043404350440043604300442044c04200042043e043b044c043a043e042000310443043a0432044b042000$$ENDHEX$$ASCII a $$HEX6$$470435044004350437042000$$ENDHEX$$z ($$HEX18$$310435043704200043044704350442043004200040043504330438044104420440043004$$ENDHEX$$),
																					//$$HEX6$$46043804440440044b042000$$ENDHEX$$0 $$HEX6$$470435044004350437042000$$ENDHEX$$9, $$HEX8$$38042000340435044404380441042000$$ENDHEX$$(-). 
																					//$$HEX36$$1804410445043e0434043d0430044f04200041043f04350446043804440438043a043004460438044f04200038043c0435043d04200045043e04410442043e043204200032042000$$ENDHEX$$RFC 952, $$HEX10$$3f044004350434043f043804410430043d043e04$$ENDHEX$$, $$HEX49$$470442043e0420003c04350442043a04380420003d04350420003c043e0433044304420420003d043004470438043d04300442044c0441044f0420004104200046043804440440044b04200038043b04380420003404350444043804410430042000$$ENDHEX$$
																					//$$HEX33$$380420003d043504200034043e043b0436043d044b042000370430043a0430043d04470438043204300442044c0441044f042000340435044404380441043e043c04$$ENDHEX$$. 
																					//$$HEX32$$1e0434043d0430043a043e0420003f043e0441043b043504340443044e04490430044f04200041043f04350446043804440438043a043004460438044f042000$$ENDHEX$$(RFC 1123) $$HEX47$$40043004370440043504480435043d043d044b04350420003c04350442043a043804200038043c0435043d04200045043e04410442043e04320420003d043004470438043d0430044e04420441044f042000410420004604380444044004$$ENDHEX$$. 
																					//$$HEX37$$1d043504200034043e043f04430441043a0430044e04420441044f0420003d0438043a0430043a043804350420003404400443043304380435042000410438043c0432043e043b044b04$$ENDHEX$$, $$HEX28$$37043d0430043a04380420003f04400435043f0438043d0430043d0438044f04200038043b04380420003f0440043e04310435043b044b04$$ENDHEX$$.					
																					
																					// $$HEX21$$4104420440043e0438043c0420004104420440043e043a04430420004804300431043b043e043d043004$$ENDHEX$$
																					// $$HEX13$$3b043e043a0430043b044c043d043e043504200038043c044f04$$ENDHEX$$
																					//^[^\.]		- $$HEX13$$3d043004470430043b043e0420004104420440043e043a043804$$ENDHEX$$, $$HEX28$$4104420440043e043a04300420003d04350420003d043004470438043d0430043504420441044f0420004104200042043e0447043a043804$$ENDHEX$$
																					//[A-Za-z0-9\.!#\$%&'\*\+\-/=\^\_`{|}~]+[^\.]	- $$HEX27$$3c043e04360435044204200041043e04340435044004300442044c0420004d04420438042000410438043c0432043e043b044b042000$$ENDHEX$$
																					//$$HEX35$$320420003b044e0431043e043c0420003c043504410442043504200038042000320420003b044e0431044b04450420003a043e043b0438044704350441044204320430044504$$ENDHEX$$, $$HEX23$$380420003d04350420003a043e043d04470430043504420441044f0420003d043004200042043e0447043a044304$$ENDHEX$$
																					//@
																					//$$HEX9$$38043c044f04200045043e04410442043004$$ENDHEX$$
																					//[^\-]						- $$HEX23$$3d04350420003d043004470438043d0430043504420441044f04200041043e04200037043d0430043a0430042000$$ENDHEX$$'-'
																					//[A-Za-z0-9\-]+[^\-]		- $$HEX16$$3c043e04360435044204200041043e043404350440043604300442044c042000$$ENDHEX$$,$$HEX5$$310443043a0432044b04$$ENDHEX$$, $$HEX8$$46043804440440044b04200038042000$$ENDHEX$$'-'  $$HEX35$$320420003b044e0431043e043c0420003c043504410442043504200038042000320420003b044e0431044b04450420003a043e043b0438044704350441044204320430044504$$ENDHEX$$, $$HEX23$$3d043e0420003d0435042000370430043a0430043d0447043804320430043504420441044f0420003d0430042000$$ENDHEX$$'-'
																					//$$HEX54$$2104420440043e043a043004200032044b044804350420004104470438044204300435044204200038043c044f04200045043e044104420430042000410420003404320443043c044f042000310443043a04320430043c04380420003d0435043204350440043d044b043c04$$ENDHEX$$! $$HEX7$$12043c043504410442043e042000$$ENDHEX$$+ $$HEX7$$410442043004320438043c042000$$ENDHEX$$* 
																					//[A-Za-z0-9\-]*[^\-]		- $$HEX16$$3c043e04360435044204200041043e043404350440043604300442044c042000$$ENDHEX$$,$$HEX5$$310443043a0432044b04$$ENDHEX$$, $$HEX8$$46043804440440044b04200038042000$$ENDHEX$$'-'  $$HEX35$$320420003b044e0431043e043c0420003c043504410442043504200038042000320420003b044e0431044b04450420003a043e043b0438044704350441044204320430044504$$ENDHEX$$, $$HEX23$$3d043e0420003d0435042000370430043a0430043d0447043804320430043504420441044f0420003d0430042000$$ENDHEX$$'-'
																					//$$HEX59$$14043e0431043004320438043b04200042043e0447043a04430420003204200041043f04380441043e043a04200040043004370440043504480435043d043d044b0445042000410438043c0432043e043b043e043204200034043b044f04200038043c0435043d043804200045043e04410442043004$$ENDHEX$$, $$HEX12$$38043d043004470435042000300434044004350441042000$$ENDHEX$$IKelus@spb.renins.com $$HEX18$$410447043804420430043504420441044f0420003d0435043204350440043d044b043c04$$ENDHEX$$.  
																					//[A-Za-z0-9\-]*[^\-\.]
																					//\.[A-Za-z][A-Za-z]+$;				- $$HEX16$$340430043b043504350420003804340451044204200042043e0447043a043004$$ENDHEX$$, $$HEX19$$310443043a0432044b04200038043c0435043d043804200034043e043c0435043d0430042000$$ENDHEX$$($$HEX13$$3d04350420003c0435043d043504350420003404320443044504$$ENDHEX$$) $$HEX14$$380420003a043e043d043504460420004104420440043e043a043804$$ENDHEX$$.
																					//$$HEX22$$120441044f0420004104420440043e043a0430042000310443043404350442042000420430043a043e043904$$ENDHEX$$:
																					//			   "^[^\.][A-Za-z0-9\.!#\$%&'\*\+\-/=\^\_`{|}~]+[^\.]@[^\-][A-Za-z0-9\-]*[^\-]\.[A-Za-z][A-Za-z]+$"
																					//ls_Match = "^[^\.][A-Za-z0-9\.!#\$%&'\*\+\-/=\^\_`{|}~]+[^\.]@[^\-][A-Za-z0-9\-]*[^\-]\.[A-Za-z][A-Za-z]+$"
																					//$$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 28.08.2020 $$HEX1$$3304$$ENDHEX$$.
																					//$$HEX38$$23043104400430043b0420003804370420004804300431043b043e043d04300420003f0440043e043204350440043a04430420003f043504400432043e043904200042043e0447043a043804$$ENDHEX$$, $$HEX37$$38043d0430044704350420003d04350420003f0440043e043f04430441043a0430043504420420003b043e043a0430043b044c043d043e043504200038043c044f042000380437042000$$ENDHEX$$2 $$HEX8$$410438043c0432043e043b043e043204$$ENDHEX$$.
																					//ls_Match = "^[A-Za-z0-9\.!#\$%&'\*\+\-/=\^\_`{|}~]+[^\.]@[^\-][A-Za-z0-9\-\.]*[^\-]\.[A-Za-z][A-Za-z]+$"
																					//$$HEX53$$2104420440043e043a043004200032044b044804350420004104470438044204300435044204200038043c044f04200045043e044104420430042000410420003e0434043d043e0439042000310443043a0432043e04390420003d0435043204350440043d044b043c04$$ENDHEX$$! $$HEX2$$12042000$$ENDHEX$$~]+[^\.]@ $$HEX7$$12043c043504410442043e042000$$ENDHEX$$+ $$HEX7$$410442043004320438043c042000$$ENDHEX$$* 2022-11-08 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.
				ls_Match = "^[A-Za-z0-9\.!#\$%&'\*\+\-/=\^\_`{|}~]*[^\.]@[^\-][A-Za-z0-9\-\.]*[^\-]\.[A-Za-z][A-Za-z]+$"
																					//$$HEX63$$220435043f04350440044c04200034043e0431043004320438043c042000430441043b043e0432043804350420003d04300420003e0442044104430442044104420432043804350420003204200030043404400435044104350420003404320443044504200042043e04470435043a0420003f043e04340440044f043404$$ENDHEX$$.
				if Match(lower(trim(ls_AGENT_EMAIL)) , ls_Match) and Not Match(ls_AGENT_EMAIL, "[\.][\.]") and left(lower(trim(ls_AGENT_EMAIL)),1)<>'.' then
				else
					ls_Status_Load = ls_Status_Load + "$$HEX36$$1d0435043f0440043004320438043b044c043d044b04390420003004340440043504410420004d043b0435043a04420440043e043d043d043e04390420003f043e04470442044b04$$ENDHEX$$: '" + ls_AGENT_EMAIL + "'. $$HEX26$$1e0442043f044004300432043a04300420003d04300420002d0426041f0420003d04350432043e0437043c043e0436043d043004$$ENDHEX$$."								
					li_Ret = 4
					goto Next_Step
				end if	
			end if				
			
																					//$$HEX54$$1f043504400435043d043504410451043c04200041044e043404300420003f0440043e043204350440043a04430420003a043004420430043b043e0433043e043204200034043b044f04200041043e044504400430043d0435043d0438044f04200010043a0442043e043204$$ENDHEX$$.
																					//$$HEX32$$1d043504200041044b0441043b043004200044043e0440043c04380440043e043204300442044c0420004404300439043b044b04200030043a0442043e043204$$ENDHEX$$, $$HEX44$$350441043b04380420003804450420003d0435042000430434043004410442044c0441044f04200041043e044504400430043d04380442044c042000320420003d04430436043d044b04350420003c043504410442043004$$ENDHEX$$.
																					//$$HEX33$$1f043e043b044304470438043c0420003f04430442044c04200034043b044f04200041043e044504400430043d0435043d0438044f0420004404300439043b043004$$ENDHEX$$, $$HEX21$$3a04430434043004200031044304340435043c0420003a043e043f04380440043e043204300442044c04$$ENDHEX$$.
			if ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" or ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" &
			   or ls_action = '$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$' then 
				
				if ll_sign_elec = 1 											/*and (lb_diadoc or lb_LK)$$HEX18$$3804370431044b0442043e0447043d043e0435042000430441043b043e04320438043504$$ENDHEX$$*/ then	//$$HEX21$$14043b044f0420002d043b0435043a04420440043e043d043d044b044504200010043a0442043e043204$$ENDHEX$$
																				/*					
																					// SYBASE-11290 $$HEX12$$11043e04330430043a043e04320441043a04380439042000$$ENDHEX$$27.06.2023. $$HEX6$$1d043004470430043b043e04$$ENDHEX$$.
																					// $$HEX9$$1f0440043e043204350440044f0435043c04$$ENDHEX$$, $$HEX39$$38043c0435043504420441044f0420003b0438042000430420003f043e0441044004350434043d0438043a043004200041043504400442043804440438043a043004420420001f042d041f042000$$ENDHEX$$(doctype_id = 'Q' )
																					SELECT COUNT(*)
																						INTO :li_cntr
																						 FROM mis.dbo.subject_document sd , dbo.ais_report ar, dbo.ais_entity ae
																					  WHERE sd.subj_id = ae.subj_id
																						AND ar.entity_id = ae.entity_id
																						 AND ar.rep_id = :ll_rep_id
																						 AND sd.doctype_id = 'Q'
																					  USING SQLCA;
																					if sqlca.sqlcode <> 0 then
																						ls_Status_Load = ls_Status_Load + "$$HEX54$$1e044804380431043a04300420003f0440043504340435043b0435043d0438044f0420003d0430043b043804470438044f042000430420003f043e0441044004350434043d0438043a043004200041043504400442043804440438043a0430044204300420001f042d041f04$$ENDHEX$$."
																						li_Ret = 1
																						goto Next_Step
																					end if
																					
																					// $$HEX37$$150441043b0438042000430420003f043e0441044004350434043d0438043a04300420003504410442044c04200041043504400442043804440438043a043004420420001f042d041f04$$ENDHEX$$, $$HEX14$$42043e0420003e0442043f044004300432043b044f0435043c042000$$ENDHEX$$PDF $$HEX16$$320420003b04380447043d044b04390420003a043004310438043d0435044204$$ENDHEX$$, $$HEX8$$350441043b04380420003d0435044204$$ENDHEX$$, $$HEX5$$42043e04200032042000$$ENDHEX$$SignMe
																					if li_cntr > 0 then
																						select acl.location_path
																						into :ls_dst_path_eds
																						from ais_cat_pdf_location acl
																						where 1 = 1
																						and acl.our_subj_id = -1
																						and IsNull(acl.flag_not_used,'N') = 'N'
																						and acl.file_type = 'LK_PDF'
																						using SQLCA;
																						
																						if sqlca.sqlcode <> 0 then
																							ls_Status_Load = ls_Status_Load + "$$HEX51$$1e044804380431043a04300420003f043e043b044304470435043d0438044f0420003a043004420430043b043e043304300420003e0442043f044004300432043a0438042000320420003b04380447043d044b04390420003a043004310438043d0435044204$$ENDHEX$$."
																							li_Ret = 1
																							goto Next_Step
																						end if
																					else
																					// SYBASE-11290 $$HEX12$$11043e04330430043a043e04320441043a04380439042000$$ENDHEX$$27.06.2023. $$HEX9$$1e043a043e043d04470430043d0438043504$$ENDHEX$$.
																	*/				
																						// $$HEX40$$34043e043b04360435043d04200031044b0442044c04200041043f0435044604380430043b044c043d043e0420003e0431044304470435043d043d044b04390420003a043004420430043b043e043304$$ENDHEX$$, $$HEX31$$3a04430434043004200032044b043a043b04300434044b04320430043504420441044f0420003a043e043f0438044f0420004404300439043b0430042000$$ENDHEX$$PDF
																						// $$HEX15$$34043b044f0420003e0442043f044004300432043a043804200032042000$$ENDHEX$$ESB $$HEX22$$3d04300420004d043b0435043a04420440043e043d043d0443044e0420003f043e0434043f04380441044c04$$ENDHEX$$.
																						//SYBASE-6077/6082 2020-04-24 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. ($$HEX10$$1f0440043e0435043a04420420002d0426041f04$$ENDHEX$$).
																						
																						//ls_dst_path_eds = lnv_golden.uf_get_location_pdf_by_rep_id (ll_rep_id, 'EDS_PDF')
																						// $$HEX30$$1f0440043e044604350434044304400443042000380441043f043e043b0437043e043204300442044c0420003d043504200031044304340435043c04$$ENDHEX$$, $$HEX29$$420430043c042000320441043504330434043004200032043e043704320440043004490430043504420441044f0420003a0430043a043e043904$$ENDHEX$$-$$HEX14$$3d0438043104430434044c0420003a043004420430043b043e043304$$ENDHEX$$,
																						// $$HEX50$$100420003d0430043c0420003d04300434043e0420003f0440043e04320435044004380442044c0420003d0430043b04380447043804350420003a043e043d043a044004350442043d043e0433043e0420003a043004420430043b043e04330430042000$$ENDHEX$$'w:\Common\SignMe'
						if lb_diadoc then 
							ls_file_type = 'DDC_PDF'
						else
							ls_file_type = 'EDS_PDF'
						end if
						
						select acl.location_path
						into :ls_dst_path_eds
						from ais_cat_pdf_location acl
						where 1 = 1
						and acl.our_subj_id = -1
						and IsNull(acl.flag_not_used,'N') = 'N'
						and acl.file_type = :ls_file_type						//'EDS_PDF'    //--:file_type
						using SQLCA;
						if sqlca.sqlcode <> 0 then
							ls_Status_Load = ls_Status_Load + "$$HEX42$$1e044804380431043a04300420003f043e043b044304470435043d0438044f0420003a043004420430043b043e043304300420003e0442043f044004300432043a043804200034043b044f0420002d0426041f04$$ENDHEX$$."								
							li_Ret = 1
							goto Next_Step
						end if
						if nvl(ls_dst_path_eds, '') = '' then
																					// $$HEX62$$14043b044f0420004d0442043e0433043e0420003e044204470435044204300420003204200041043f044004300432043e0447043d0438043a04350420003d043504420420003a043004420430043b043e0433043004200034043b044f0420003e0442043f044004300432043a04380420004404300439043b043004$$ENDHEX$$.
																					//ls_dst_path - $$HEX30$$14043b044f0420004d0442043e0433043e04200031044b0442044c0420003f044304410442043e0420003d043504200034043e043b0436043d043e04$$ENDHEX$$, $$HEX40$$320441043504330434043004200034043e043b0436043d043e04200031044b0442044c04200037043d043004470435043d043804350420003f043e04200043043c043e043b04470430043d0438044e04$$ENDHEX$$.
							ls_Status_Load = ls_Status_Load + "$$HEX52$$1204200041043f044004300432043e0447043d0438043a04350420003d043504420420003a043004420430043b043e0433043004200034043b044f0420003e0442043f044004300432043a04380420004404300439043b04300420003d04300420002d0426041f04$$ENDHEX$$."
							li_Ret = 1
							goto Next_Step
						end if
																				// $$HEX42$$1f0440043e0432043504400438043c0420003d0430043b04380447043804350420003a043004420430043b043e043304300420003e0442043f044004300432043a043804200034043b044f0420002d0426041f04$$ENDHEX$$.
																				//$$HEX8$$170430043c0435043d0438043c042000$$ENDHEX$$
																				//W:\
																				//\\mos.renins.com\Public\Workgroups\
						if mid( ls_dst_path_eds, 2, 2 ) = ':\' then &
							ls_dst_path_eds = Replace ( ls_dst_path_eds, 1, 3, "\\mos.renins.com\Public\Workgroups\" )
						
																			// SYBASE-17698  $$HEX35$$1e0442043f044004300432043a04300420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e0432042000320420001b041a0420002000$$ENDHEX$$ABogachenkov 25.08.2025 
																			// $$HEX25$$14043b044f0420004204350441044204380440043e04320430043d0438044f042000370430043c0435043d0438043c042000$$ENDHEX$$Workgroups $$HEX3$$3d0430042000$$ENDHEX$$Transfer
																			//   \\mos.renins.com\Public\Transfer\Common\SignMe\DiaDoc
																			//if lb_test_eds then &
																			//	ls_dst_path_eds = f_global_replace (ls_dst_path_eds, 'Workgroups\', 'Transfer\')
						
						if DirectoryExists (ls_dst_path_eds) then
																			// $$HEX7$$1e043d0420003504410442044c04$$ENDHEX$$!
						else 
							ls_Status_Load = ls_Status_Load + "n$$HEX6$$1e044804380431043a043004$$ENDHEX$$! $$HEX23$$1a043004420430043b043e043304200038043704200041043f044004300432043e0447043d0438043a0430042000$$ENDHEX$$'" + ls_dst_path_eds + "' $$HEX9$$3d04350420003d0430043904340435043d04$$ENDHEX$$!"
							li_Ret = 1
							goto Next_Step
						end if
				end if
				if ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" and ll_sign_elec = 0 then	//$$HEX18$$14043b044f042000110443043c04300436043d044b044504200010043a0442043e043204$$ENDHEX$$
																							//$$HEX36$$1f0440043e0434043e043b043604300435043c0420004004300431043e044204300442044c042000320420003e0431044b0447043d043e043c04200040043504360438043c043504$$ENDHEX$$.
																							// $$HEX15$$2d043b0435043a04420440043e043d043d044b043904200030043a044204$$ENDHEX$$, $$HEX19$$1d04150420003a043b043004340451043c042000320420003a043004420430043b043e043304$$ENDHEX$$, $$HEX25$$3f043e043b044304470435043d043d044b043904200038043704200041043f044004300432043e0447043d0438043a043004$$ENDHEX$$.
																							// SYBASE-6082 $$HEX11$$14043e043f043e043b043d0435043d04380435042000$$ENDHEX$$2. 2020-04-27 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.  
					ls_dst_path = lnv_golden.uf_get_location_pdf_by_rep_id (ll_rep_id, 'PDF')
					if lb_debug then
																							// $$HEX33$$1204200040043504360438043c04350420003e0442043b04300434043a0438042000370430043c0435043d0438043c0420003a043004420430043b043e0433042000$$ENDHEX$$ls_dst_path $$HEX11$$3d043004200042043504410442043e0432044b043904$$ENDHEX$$
						ll_RC = GetFolder("$$HEX27$$12044b0431043e04400420003a043004420430043b043e0433043004200034043b044f04200032044b0433044004430437043a043804$$ENDHEX$$", ls_dst_path)
						if ll_RC = 0 then
							ls_dst_path = "c:\1\Test_SEND_TO_PDF"
						end if
					end if
																							// $$HEX36$$1f0440043e0432043504400438043c0420003d0430043b043804470438043504200032044b043104400430043d043d043e0433043e0420003a043004420430043b043e0433043004$$ENDHEX$$.
					ls_dst_path = Replace ( ls_dst_path, 1, 3, "\\mos.renins.com\Public\Workgroups\" )
					if DirectoryExists (ls_dst_path) then
																							// $$HEX7$$1e043d0420003504410442044c04$$ENDHEX$$!
					else 
						ls_Status_Load = ls_Status_Load + "$$HEX6$$1e044804380431043a043004$$ENDHEX$$! $$HEX8$$1a043004420430043b043e0433042000$$ENDHEX$$'" + ls_dst_path + "' $$HEX9$$3d04350420003d0430043904340435043d04$$ENDHEX$$!"
						if lb_debug then
																					//Return Values: Integer. Returns 1 if the function succeeds, 
																					//0 if the user selects cancel (or the dialog box is closed),
																					//-1 if an error occurs.
							ll_RC = MessageBox("$$HEX27$$1e044804380431043a04300420003f044004380420003e0431044004300431043e0442043a04350420003e0442044704350442043004$$ENDHEX$$.", "$$HEX5$$1e044204470435044204$$ENDHEX$$: " + is_name_rep + &
									'~r~n~r~n' + ls_Status_Load + &
									'~r~n~r~n' + "$$HEX22$$12044b0431044004300442044c04200034044004430433043e04390420003a043004420430043b043e043304$$ENDHEX$$" + &
									'~r~n' + "$$HEX19$$380420003f0440043e0434043e043b043604300442044c0420004004300431043e0442044304$$ENDHEX$$?", Question!, YesNo!, 1)
							if ll_RC = 1 then
								GetFolder("$$HEX27$$12044b0431043e04400420003a043004420430043b043e0433043004200034043b044f04200032044b0433044004430437043a043804$$ENDHEX$$", ls_dst_path)
							else
								li_Ret = 1
								goto Next_Step
							end if	
																					//if ll_RC = -1 then ls_dst_path = "c:\1\Test_SEND_TO_PDF"	//$$HEX32$$22043504410442043e0432044b04390420003a043004420430043b043e043304200034043b044f0420003e0442043f044004300432043a043804200032042000$$ENDHEX$$PDF
						else
							li_Ret = 1
							goto Next_Step
						end if
					end if
				end if
			end if
			if ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' or ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$' then
																				// SYBASE-14808 $$HEX60$$1e0442043f044004300432043a04300420003804200041043e044504400430043d0435043d04380435042000320420003f0430043f043a04430420003e0442044704350442043e04320420003f043e04200048044204300442043d044b043c0420003f0440043e04340430043204460430043c0420002000$$ENDHEX$$ABogachenkov 12.11.2024
																				// $$HEX19$$3804490435043c0420003204200041043f044004300432043e0447043d0438043a0435042000$$ENDHEX$$email $$HEX60$$34043b044f0420003e0442043f044004300432043a0438042000380420003a043004420430043b043e043304200034043b044f04200041043e044504400430043d0435043d0438044f0420003f043e0420003d04300438043c0435043d043e04320430043d0438044e0420003e0442044704350442043004$$ENDHEX$$
																				// $$HEX21$$1d04300438043c0435043d043e04320430043d043804350420003e044204470435044204300420003404$$ENDHEX$$.$$HEX1$$3104$$ENDHEX$$. $$HEX6$$320420003204380434043504$$ENDHEX$$:  $$HEX3$$21041f041104$$ENDHEX$$_$$HEX3$$26041e041a04$$ENDHEX$$_11_2024 $$HEX8$$38043b04380420001e0420041a041a04$$ENDHEX$$_$$HEX8$$1d0438043a043e043b04300435043204$$ENDHEX$$_11_2024
																				// !!! $$HEX4$$3d043e0420003c04$$ENDHEX$$.$$HEX1$$3104$$ENDHEX$$. $$HEX5$$38042000420430043a04$$ENDHEX$$: $$HEX15$$1e044204470435044204200012043e043b0433043e043304400430043404$$ENDHEX$$_$$HEX3$$1e041a041f04$$ENDHEX$$_11_2024/2
																				//
				if len (ls_rep_number) < 9 then
					ls_Status_Load += "$$HEX42$$1d0435043204350440043d043e043504200038043c044f0420003e0442044704350442043004200034043b044f0420003e043f0435044004300446043804380420003e0442043f044004300432043a0438042000$$ENDHEX$$email: "+ ls_rep_number
					li_Ret = 1
					goto Next_Step
				else
					ll_lpos = lastpos (ls_rep_number, '/')
					if ll_lpos > 0 then
						ls_text = upper (left (ls_rep_number, ll_lpos - 9))
					else
						ls_text = upper (left (ls_rep_number, len (ls_rep_number) - 8))
					end if
				end if
				
				select top 1 recipients, email_list, location_path, isNull (one_email, 0)
				  into :ls_recipients, :ls_email_all, :ls_dst_path, :ll_one_email
				  from ais_sellers_reports_config 
				 where upper (report_name) = :ls_text and email_list is not null ;
				
				choose case sqlca.SQLcode
					case 100
						ls_Status_Load += '$$HEX6$$1e044804380431043a043004$$ENDHEX$$! $$HEX6$$1e0442044704350442042000$$ENDHEX$$'+ ls_rep_number +' $$HEX48$$3d04350420003d0430043904340435043d0420003204200041043f044004300432043e0447043d0438043a04350420003f0440043e0434043004320446043e043204200038043b04380420003d043504200043043a043004370430043d042000$$ENDHEX$$email.'
						li_Ret = 1
						goto Next_Step
						
					case IS < 0
						MessageBox ("$$HEX9$$1e044804380431043a043004200011041404$$ENDHEX$$", '$$HEX6$$1e0442044704350442042000$$ENDHEX$$'+ ls_rep_number +'. $$HEX47$$1e044804380431043a04300420001104140420003f044004380420003e04310440043004490435043d043804380420003a04200041043f044004300432043e0447043d0438043a04430420003f0440043e0434043004320446043e043204$$ENDHEX$$: ~n'+ &
									sqlca.SQLErrText, StopSign!)
						ls_Status_Load += '$$HEX6$$1e0442044704350442042000$$ENDHEX$$'+ ls_rep_number +'. $$HEX47$$1e044804380431043a04300420001104140420003f044004380420003e04310440043004490435043d043804380420003a04200041043f044004300432043e0447043d0438043a04430420003f0440043e0434043004320446043e043204$$ENDHEX$$.'
						li_Ret = 1
						goto Next_Step
						
					case else
						// $$HEX6$$3d04300448043b0438042000$$ENDHEX$$
				end choose
				
																				// $$HEX10$$3f0440043e043204350440044f0435043c042000$$ENDHEX$$email $$HEX12$$34043b044f0420003e0442043f044004300432043a043804$$ENDHEX$$
				ls_email_all = trim (nvl (ls_email_all, ''))
				if ls_email_all = '' then
					ls_Status_Load += '$$HEX6$$1e044804380431043a043004$$ENDHEX$$! $$HEX6$$1e0442044704350442042000$$ENDHEX$$'+ ls_rep_number +'. $$HEX10$$1d043504200043043a043004370430043d042000$$ENDHEX$$email $$HEX23$$3204200041043f044004300432043e0447043d0438043a04350420003f0440043e0434043004320446043e043204$$ENDHEX$$.'
					li_Ret = 1
					goto Next_Step
				end if
				lsa_sel_email = lsa_null									// $$HEX23$$3e0431043d0443043b04380442044c0420003c04300441044104380432042000300434044004350441043e043204$$ENDHEX$$, of_ParseToArray $$HEX21$$3c043004410441043804320420003d04350420003e0431043d0443043b044f0435044204200020002000$$ENDHEX$$ABogachenkov  13.12.2024
				ll_cnt = lnv_string.of_ParseToArray (ls_email_all, ';', lsa_sel_email)
				
				for i=1 to upperBound (lsa_sel_email)
					lsa_sel_email[i] = trim (lsa_sel_email[i])
					if Match (lower (lsa_sel_email[i]), ls_Match) and Not Match (lsa_sel_email[i], "[\.][\.]") and left (lower (lsa_sel_email[i]),1) <> '.' then
						//$$HEX24$$10043404400435044104200043043a043004370430043d0420003f0440043004320438043b044c043d044b0439042000$$ENDHEX$$($$HEX13$$3f043e042000410438043d04420430043a044104380441044304$$ENDHEX$$).
					else
						ls_Status_Load += '$$HEX6$$1e044804380431043a043004$$ENDHEX$$! $$HEX6$$1e0442044704350442042000$$ENDHEX$$'+ ls_rep_number +'. $$HEX36$$1d0435043f0440043004320438043b044c043d044b04390420003004340440043504410420004d043b0435043a04420440043e043d043d043e04390420003f043e04470442044b04$$ENDHEX$$: ' + lsa_sel_email[i] + ". $$HEX12$$1e0442043f044004300432043a04300420003d0430042000$$ENDHEX$$email $$HEX10$$3d04350432043e0437043c043e0436043d043004$$ENDHEX$$."								
						li_Ret = 1
						goto Next_Step
					end if	
				next
																			// SYBASE-15840  ABogachenkov	26.12.2024	$$HEX58$$1e0442043f044004300432043a04300420003e0434043d043e0433043e0420003f04380441044c043c0430042000410420003d04350441043a043e043b044c043a0438043c04380420003e04420447043504420430043c04380420003f043e0420003f0440043e04340430043204460430043c04$$ENDHEX$$
																			// $$HEX48$$350441043b04380420003504410442044c0420003f044004380437043d0430043a0420003e0442043f044004300432043a04380420003e0442044704350442043e04320420003e0434043d0438043c0420003f04380441044c043c043e043c04$$ENDHEX$$, $$HEX21$$3004200030043404400435044104300442043e04320420003d04350441043a043e043b044c043a043e04$$ENDHEX$$, $$HEX17$$42043e04200041043a0438043d0435043c0420003f044004380437043d0430043a04$$ENDHEX$$
				if ll_one_email = 1 and upperBound (lsa_sel_email) > 1 then ll_one_email = 0
				
																			// SYBASE-15837  ABogachenkov	25.12.2024	$$HEX47$$2804300431043b043e043d044b0420003f043804410435043c04200034043b044f0420003e0442043f044004300432043a04380420003e0442044704350442043e04320420003f043e0420003f0440043e04340430043204460430043c04$$ENDHEX$$
																			// $$HEX10$$34043e043104300432043b044f0435043c042000$$ENDHEX$$email $$HEX41$$34043b044f042000410431043e044004300420003a043e043f04380439042000320441043504450420003e0442043f044004300432043b044f0435043c044b04450420003f043804410435043c0409000900$$ENDHEX$$-->>
				lsa_sel_email[upperBound (lsa_sel_email) + 1] = ls_renins_email
																			//   <<--
																			
																			// ... $$HEX21$$380420003f04430442044c04200034043b044f04200041043e044504400430043d0435043d0438044f04$$ENDHEX$$
				ls_dst_path = trim (nvl (ls_dst_path, ''))
				if ls_dst_path = '' then
																			// $$HEX43$$14043b044f0420004d0442043e0433043e0420003e044204470435044204300420003204200041043f044004300432043e0447043d0438043a04350420003d043504420420003a043004420430043b043e0433043004$$ENDHEX$$
					ls_Status_Load += "$$HEX6$$1e044804380431043a043004$$ENDHEX$$! $$HEX52$$1204200041043f044004300432043e0447043d0438043a04350420003f0440043e0434043004320446043e04320420003d043504200043043a043004370430043d0420003a043004420430043b043e043304200034043b044f0420003e0442044704350442043004$$ENDHEX$$: "+ ls_rep_number
					li_Ret = 1
					goto Next_Step
				end if
																			//$$HEX8$$170430043c0435043d0438043c042000$$ENDHEX$$W:\ $$HEX3$$3d0430042000$$ENDHEX$$\\mos.renins.com\Public\Workgroups\
				if left (lower (ls_dst_path), 3) = 'w:\' then &
					ls_dst_path = Replace (ls_dst_path, 1, 3, "\\mos.renins.com\Public\Workgroups\")
				if DirectoryExists (ls_dst_path) then
																		// $$HEX7$$1e043d0420003504410442044c04$$ENDHEX$$!
																		//lnv_golden.is_send_path = ls_dst_path		//???
				else 
					ls_Status_Load += "$$HEX6$$1e044804380431043a043004$$ENDHEX$$! $$HEX33$$1a043004420430043b043e043304200038043704200041043f044004300432043e0447043d0438043a04300420003f0440043e0434043004320446043e0432042000$$ENDHEX$$'" + ls_dst_path + "' $$HEX9$$3d04350420003d0430043904340435043d04$$ENDHEX$$!"
					li_Ret = 1
					goto Next_Step
				end if
				
			end if
			
			if ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" and not (lb_diadoc or lb_LK) then
																	//<!--	 SYBASE-8431
				ls_param_name = '$$HEX3$$130420042104$$ENDHEX$$'
				ls_recep_name = string(dw_list.object.recep_name[ll_row])
				ls_manager_name = trim(string(dw_list.object.manager_name[ll_row]))
				ld_entity_id = dec(dw_list.object.entity_id[ll_row])
				ld_our_subj_id =  dec(dw_list.object.our_subj_id[ll_row])
				ls_file_type = 'Excel'
				If lnv_golden.uf_check_custom_param( ls_param_name, ldt_create_date, ld_entity_id) = 1 Then //$$HEX24$$14043504390441044204320443044e0449043804390420003f043004400430043c043504420440042000130420042104$$ENDHEX$$
					ls_dst_path = lnv_golden.uf_get_report_location (ls_recep_name,ls_file_type,ls_manager_name,ld_entity_id, ld_our_subj_id)
				Else
					ls_Status_Load = ls_Status_Load + "$$HEX28$$230420003f043e0441044004350434043d0438043a04300420003e044204410443044204410442043204430435044204200034043e043f04$$ENDHEX$$. $$HEX29$$3f043004400430043c043504420440042000130420042104200038043b0438042000340430044204300420003e04420447043504420430042000$$ENDHEX$$" + string(ldt_create_date,'dd.mm.yyyy') + " $$HEX22$$3d04350420003f043e043f0430043404300435044204200032042000410440043e043a042000130420042104$$ENDHEX$$."
					li_Ret = 1
					goto Next_Step
				End If		
				if lb_debug then
																						// $$HEX33$$1204200040043504360438043c04350420003e0442043b04300434043a0438042000370430043c0435043d0438043c0420003a043004420430043b043e0433042000$$ENDHEX$$ls_dst_path $$HEX11$$3d043004200042043504410442043e0432044b043904$$ENDHEX$$
					ll_RC = GetFolder("$$HEX27$$12044b0431043e04400420003a043004420430043b043e0433043004200034043b044f04200032044b0433044004430437043a043804$$ENDHEX$$", ls_dst_path)
					if ll_RC = 0 then
						ls_dst_path = "c:\1\Test_SEND_TO_XLS"
					end if
				end if
																				// !!!!!!!!!!!!!!!!!!!!!!!!!!!!
																				//ls_dst_path = "u:\Test\$$HEX10$$12044b043f043b0430044204300420001a041204$$ENDHEX$$\$$HEX8$$12044b043f043b043004420430042000$$ENDHEX$$($$HEX8$$3f0440043e0434043004320446044b04$$ENDHEX$$)"
				
				lnv_golden.is_send_path = ls_dst_path
																				//				ls_dst_path = lnv_golden.uf_get_location_pdf_by_rep_id (ll_rep_id, 'EXCEL')	//$$HEX21$$1a04430434043004200031044304340435043c0420003a043e043f04380440043e043204300442044c04$$ENDHEX$$
																				//-->	
																				// $$HEX36$$1f0440043e0432043504400438043c0420003d0430043b043804470438043504200032044b043104400430043d043d043e0433043e0420003a043004420430043b043e0433043004$$ENDHEX$$.
				if DirectoryExists (ls_dst_path) then
																				// $$HEX7$$1e043d0420003504410442044c04$$ENDHEX$$!
				else 
					ls_Status_Load = ls_Status_Load + "$$HEX6$$1e044804380431043a043004$$ENDHEX$$! $$HEX8$$1a043004420430043b043e0433042000$$ENDHEX$$'" + ls_dst_path + "' $$HEX9$$3d04350420003d0430043904340435043d04$$ENDHEX$$!"
					if lb_debug then
																				//Return Values: Integer. Returns 1 if the function succeeds, 
																				//0 if the user selects cancel (or the dialog box is closed),
																				//-1 if an error occurs.
						ll_RC = MessageBox("$$HEX27$$1e044804380431043a04300420003f044004380420003e0431044004300431043e0442043a04350420003e0442044704350442043004$$ENDHEX$$.", "$$HEX5$$1e044204470435044204$$ENDHEX$$: " + is_name_rep + &
								'~r~n~r~n' + ls_Status_Load + &
								'~r~n~r~n' + "$$HEX22$$12044b0431044004300442044c04200034044004430433043e04390420003a043004420430043b043e043304$$ENDHEX$$" + &
								'~r~n' + "$$HEX19$$380420003f0440043e0434043e043b043604300442044c0420004004300431043e0442044304$$ENDHEX$$?", Question!, YesNo!, 1)
						if ll_RC = 1 then
							GetFolder("$$HEX27$$12044b0431043e04400420003a043004420430043b043e0433043004200034043b044f04200032044b0433044004430437043a043804$$ENDHEX$$", ls_dst_path)
						else
							li_Ret = 1
							goto Next_Step
						end if	
																			//if ll_RC = -1 then ls_dst_path = "c:\1\Test_SEND_TO_PDF"	//$$HEX32$$22043504410442043e0432044b04390420003a043004420430043b043e043304200034043b044f0420003e0442043f044004300432043a043804200032042000$$ENDHEX$$PDF
					else
						li_Ret = 1
						goto Next_Step
					end if
				end if
			end if
			
																									//$$HEX15$$24043e0440043c0438044004430435043c0420003e044204470451044204$$ENDHEX$$.
			li_res = uf_print( ref lnv_golden,  ls_rep_type,  ls_rep_com_type, ll_row, ll_flag_official,  li_copy_count, ref  ls_error )
																									//$$HEX29$$1e0431044004300431043e044204300435043c04200040043504370443043b044c044204300442042000440443043d043a044604380438042000$$ENDHEX$$uf_print. 17.05.2018 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. //$$HEX36$$1f044004380420003e044804380431043a04300445042000440443043d043a04460438044f0420003204350440043d0451044204200037043d043004470435043d04380435042000$$ENDHEX$$(-1)
			if li_res < 0 then
				ls_Status_Load = ls_Status_Load + "$$HEX27$$1e044804380431043a04300420003f044004380420003e0431044004300431043e0442043a04350420003e0442044704350442043004$$ENDHEX$$. " + ls_error
				if ll_sign_elec = 1 and ib_auto then										//$$HEX62$$14043b044f04200040043504360438043c04300420003004320442043e043c043004420438044704350441043a043e04390420003e0431044004300431043e0442043a04380420004d043b0435043a04420440043e043d043d044b044504200030043a0442043e04320420004304310438044004300435043c042000$$ENDHEX$$MessageBox.
					li_Ret = 1
				else
																								//$$HEX8$$170430044f0432043a04300420001621$$ENDHEX$$10599546 $$HEX2$$14202000$$ENDHEX$$AIS. $$HEX27$$1e044804380431043a04300420003f044004380420003e0431044004300431043e0442043a04350420003e0442044704350442043004$$ENDHEX$$. 
																								//$$HEX40$$1a0430043604340443044e04200032044b0433044004430437043a0443042000320441043f043b044b04320430043504420420003f043e0434043e0431043d043e04350420003e043a043d043e044e04$$ENDHEX$$. //$$HEX40$$17043004200032044b0433044004430437043a04430420003c043e043604350442042000320441043f043b044b043204300442044c0420003d0435043e0434043d043e043a044004300442043d043e04$$ENDHEX$$, $$HEX37$$3c043e0436043d043e042000470442043e0431044b0420003d04300420003004320442043e043c043004420435042000410430043c0420003d043004360438043c0430043b042000ab00$$ENDHEX$$yes$$HEX1$$bb00$$ENDHEX$$, $$HEX27$$470442043e0431044b0420003d043504200042043e0440043c043e043704380442044c04200032044b0433044004430437043a044304$$ENDHEX$$?
																								//2021-12-15 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.  $$HEX8$$2304310438044004300435043c042000$$ENDHEX$$MessageBox $$HEX20$$3804200034043b044f042000310443043c04300436043d044b044504200030043a0442043e043204$$ENDHEX$$.
																								//li_Ret = MessageBox("$$HEX27$$1e044804380431043a04300420003f044004380420003e0431044004300431043e0442043a04350420003e0442044704350442043004$$ENDHEX$$.", "$$HEX5$$1e044204470435044204$$ENDHEX$$: " + is_name_rep + &
																								//				'~r~n~r~n' + ls_error + &
																								//				'~r~n~r~n' + "$$HEX27$$1f0440043e0434043e043b043604300442044c0420003e0431044004300431043e0442043a044304200041043f04380441043a043004$$ENDHEX$$?", Question!, YesNo!, 1)
					li_Ret = 1																//$$HEX26$$1a0430043a04200031044b0420003f043e043b044c0437043e0432043004420435043b044c0420003d043004360430043b042000$$ENDHEX$$"Yes"
				end if
				goto Next_Step
			end if
			
																							//$$HEX8$$240443043d043a04460438044f042000$$ENDHEX$$uf_print $$HEX18$$3e0442044004300431043e04420430043b0430042000430441043f04350448043d043e04$$ENDHEX$$, $$HEX17$$3e0442044704510442042000410444043e0440043c04380440043e04320430043d04$$ENDHEX$$, $$HEX37$$3f0440043e0434043e043b04360438043c04200032044b043f043e043b043d044f0442044c04200037043004340430043d043d043e043504200034043504390441044204320438043504$$ENDHEX$$.
																							//$$HEX17$$1f04430442044c0420003804200038043c044f0420004404300439043b0430042000$$ENDHEX$$Excel $$HEX21$$41043e043704340430043d043d043e0433043e0420003e04420447045104420430042000380437042000$$ENDHEX$$lnv_golden
																							//is_file_path			// $$HEX31$$1a043004420430043b043e043304200041043e044504400430043d0435043d0438044f0420004404300439043b04300420003e0442044704510442043004$$ENDHEX$$
																							//is_file_name			// $$HEX30$$18043c044f04200041043e044504400430043d0451043d043d043e0433043e0420004404300439043b04300420003e04420447045104420430042000$$ENDHEX$$($$HEX21$$31043504370420003f0443044204380420003804200040043004410448043804400435043d0438044f04$$ENDHEX$$)
																							//is_file_name_my		// $$HEX43$$18043c044f0420003804200040043004410448043804400435043d0438043504200041043e044504400430043d0451043d043d043e0433043e0420004404300439043b04300420003e04420447045104420430042000$$ENDHEX$$($$HEX8$$31043504370420003f04430442043804$$ENDHEX$$)
																							//is_file_Full_Name	// $$HEX37$$1f043e043b043d043e043504200038043c044f04200041043e044504400430043d0451043d043d043e0433043e0420004404300439043b04300420003e04420447045104420430042000$$ENDHEX$$Excel ($$HEX25$$32043a043b044e04470430044f0420003f04430442044c0420003804200040043004410448043804400435043d0438043504$$ENDHEX$$)
																							
																							// $$HEX32$$1f0440043804200032044b0437043e043204350420004d0442043e0439042000440443043d043a0446043804380420003804370420003e043a043d0430042000$$ENDHEX$$"$$HEX14$$21043f04380441043e043a0420003e0442044704510442043e043204$$ENDHEX$$" $$HEX25$$34043b044f0420003b044e0431043e04390420003e043f0435044004300446043804380420003a0440043e043c0435042000$$ENDHEX$$"$$HEX15$$1f043504470430044204300442044c0420003e0442044704350442044b04$$ENDHEX$$" li_copy_count = 0. 
																							// $$HEX5$$150441043b0438042000$$ENDHEX$$li_copy_count > 0, $$HEX23$$42043e0420004d0442043e0420001f0435044704300442044c04200034043e043a0443043c0435043d0442043004$$ENDHEX$$. 
																							//$$HEX32$$12044b043f043e043b043d044f043504420441044f04200042043e043b044c043a043e04200034043b044f0420003e043f043504400430044604380438042000$$ENDHEX$$"$$HEX15$$1f043504470430044204300442044c0420003e0442044704350442044b04$$ENDHEX$$" $$HEX8$$3804370420003e043a043d0430042000$$ENDHEX$$"$$HEX14$$21043f04380441043e043a0420003e0442044704510442043e043204$$ENDHEX$$".
																							//$$HEX54$$120420004d0442043e043c04200041043b04430447043004350420003d043504200041043c043e044204400438043c0420003d0430042000320438043404200030043a044204300420003804200040043504360438043c0420003e0431044004300431043e0442043a043804$$ENDHEX$$, $$HEX7$$3f0435044704300442044c042000$$ENDHEX$$- $$HEX10$$4d0442043e0420003f0435044704300442044c04$$ENDHEX$$.
																							// or ls_action = "$$HEX15$$1f043504470430044204300442044c0420003e0442044704350442044b04$$ENDHEX$$"
			if li_copy_count > 0 then	
				ll_page_count = lnv_golden.inv_oleobject.WorkBooks(1).Sheets(1).HPageBreaks.Count 
				IF ll_page_count > 100 THEN									// $$HEX49$$1f0440043504340443043f04400435043604340435043d043804350420003f044004380420003f043e043f044b0442043a04350420003f0435044704300442043804200031043e043b044c0448043e0433043e0420003e0442044704350442043004$$ENDHEX$$
					ll_RC = MessageBox("$$HEX9$$12043d0438043c0430043d04380435042000$$ENDHEX$$($$HEX6$$31043e043b04350435042000$$ENDHEX$$100 $$HEX14$$41044204400430043d043804460420003f0435044704300442043804$$ENDHEX$$)", "$$HEX3$$10043a044204$$ENDHEX$$-$$HEX8$$3e044204470435044204200016212000$$ENDHEX$$" +  is_name_rep + &
									"~r~n$$HEX8$$42044004350431044304350442042000$$ENDHEX$$" + string(ll_page_count) + " $$HEX3$$410442044004$$ENDHEX$$. $$HEX6$$3f0435044704300442043804$$ENDHEX$$.~r~n~r~n" + & 
									"$$HEX10$$12044b042000430432043504400435043d044b04$$ENDHEX$$, $$HEX23$$470442043e04200045043e0442043804420435042000350433043e0420003f043504470430044204300442044c04$$ENDHEX$$?", Question!, YesNo!)
				ELSE
					ll_RC = 1
				END IF
																					//$$HEX25$$21043e04310441044204320435043d043d043e0420003f0435044704300442044c0420003e0442044704350442043e043204$$ENDHEX$$
				if ll_RC = 1 then
					for  li_printed_count = 1 to li_copy_count
						lnv_golden.inv_oleobject.WorkBooks(1).PrintOut
					next
					ls_Status_Load = "$$HEX23$$1f0435044704300442044c0420003e0442044704510442043004200032044b043f043e043b043d0435043d043004$$ENDHEX$$. $$HEX4$$2404300439043b04$$ENDHEX$$: "  + lnv_golden.is_file_Full_Name
				else
					ls_Status_Load = "$$HEX37$$1f0435044704300442044c0420003e044204470451044204300420003e0442043c0435043d0435043d04300420003f043e043b044c0437043e0432043004420435043b0435043c042000$$ENDHEX$$($$HEX6$$31043e043b04350435042000$$ENDHEX$$100 $$HEX7$$41044204400430043d0438044604$$ENDHEX$$).  $$HEX4$$2404300439043b04$$ENDHEX$$: " + lnv_golden.is_file_Full_Name
				end if
				GOTO Next_Step											//$$HEX20$$17043404350441044c0420003c044b04200032044104510420004104340435043b0430043b043804$$ENDHEX$$, $$HEX21$$3804340451043c0420003d043004200041043b043504340443044e044904380439042000480430043304$$ENDHEX$$.
			end if																// li_copy_count > 0 
			
																				//if ls_action = "$$HEX21$$12044b0432043e04340420003e0442044704350442043e0432042000320420004404300439043b044b04$$ENDHEX$$" then
																	
																				//<!-- SYBASE-8168
																				//$$HEX31$$150441043b043804200043043a043004370430043d043004200032044b0433044004430437043a04300420003204200044043e043c043004420435042000$$ENDHEX$$PDF, $$HEX11$$4104340435043b04300435043c0420004d0442043e04$$ENDHEX$$.
																				//$$HEX7$$1f044204380447043a0438042000$$ENDHEX$$xls $$HEX2$$38042000$$ENDHEX$$pdf $$HEX33$$3c043e0433044304420420004104420430043204380442044c0441044f0420003d04300420003404320443044504200034043504390441044204320438044f044504$$ENDHEX$$. 
			If (ddlb_action.text =  "$$HEX21$$12044b0432043e04340420003e0442044704350442043e0432042000320420004404300439043b044b04$$ENDHEX$$" or ddlb_action.text = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" and not (lb_diadoc or lb_LK)) and cbx_pdf.checked and not li_res < 0 Then
				ls_file_name = lnv_golden.is_file_name	// $$HEX30$$18043c044f04200041043e044504400430043d0451043d043d043e0433043e0420004404300439043b04300420003e04420447045104420430042000$$ENDHEX$$($$HEX21$$31043504370420003f0443044204380420003804200040043004410448043804400435043d0438044f04$$ENDHEX$$)
				
																			//"$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" $$HEX24$$3c044b04200037043404350441044c042000340435043b04300442044c0420003d043504200031044304340435043c04$$ENDHEX$$, $$HEX9$$42043e043b044c043a043e04200032042000$$ENDHEX$$PDF $$HEX8$$41043e044504400430043d0438043c04$$ENDHEX$$.  
																			//If ddlb_action.text = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" Then
																			//	//ls_file_path = lnv_golden.is_send_path //$$HEX14$$38043704200041043f044004300432043e0447043d0438043a043004$$ENDHEX$$
																			//Else
																				//ls_file_path = lnv_golden.is_file_path
					ls_path_1 = lnv_golden.is_file_path
																			//End If
																			//$$HEX52$$14043e0431043004320438043c0420003f043e043b043d044b04390420003f04430442044c04200034043b044f0420004404300439043b04300420003804200040043004410448043804400435043d0438043504200034043b044f0420004404300439043b043004$$ENDHEX$$, $$HEX51$$3a043e0442043e0440044b043904200031044304340435044204200041043e044504400430043d0451043d04200032042000420435043a04430449043804390420003a043004420430043b043e04330420003204200044043e0440043c043004420435042000$$ENDHEX$$PDF.
				ls_file_name = ls_file_name + ".pdf"
				ls_path_1 = ls_path_1 + "\" + ls_file_name		// + ".pdf"		

																			//ls_file_name = ls_file_path + '\' + ls_file_name_noext +  '.pdf'
															
																			//lnv_oleobject.DisplayAlerts = False
																			//lnv_oleobject.ActiveWorkBook.ExportAsFixedFormat(0, ls_file_name ,0)
																			//lnv_oleobject.DisplayAlerts = True
				li_Ret = 0
				TRY
																																	//$$HEX23$$21043e04310441044204320435043d043d043e04200021043e044504400430043d044f0435043c04200032042000$$ENDHEX$$pdf.
						lnv_golden.inv_oleobject.DisplayAlerts = False													//$$HEX34$$270442043e0431044b0420004404300439043b0420003c043e0436043d043e04200031044b043b043e0420003f04350440043504370430043f0438044104300442044c04$$ENDHEX$$, $$HEX22$$350441043b04380420003e043d04200043043604350420004104430449043504410442043204430435044204$$ENDHEX$$.
																																	// SYBASE-11042  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.  12.12.2025 $$HEX25$$410432043e043904200041044204300440044b043904200041043a04400438043f04420420004304340430043b0438043b04$$ENDHEX$$
						lnv_golden.inv_oleobject.WorkBooks(1).ExportAsFixedFormat(0, ls_path_1, 0)		// $$HEX15$$2d043a0441043f043e044004420438044004430435043c04200032042000$$ENDHEX$$pdf  $$HEX12$$3204350441044c0420003f043504400432044b0439042000$$ENDHEX$$sheet
						lnv_golden.inv_oleobject.DisplayAlerts = True
					catch ( OLERuntimeError e2_OLE )
																		//$$HEX5$$2404300439043b042000$$ENDHEX$$PDF $$HEX19$$370430043f0438044104300442044c0420003d04350420004304340430043b043e0441044c04$$ENDHEX$$. $$HEX22$$1c043e0436043504420420003e043a0440044b04420420003e043d04200043043604350420003a0435043c04$$ENDHEX$$-$$HEX14$$42043e04200038043b04380420003504490451042000470442043e04$$ENDHEX$$-$$HEX10$$3b04380431043e042000410420003d0438043c04$$ENDHEX$$...
						ls_info = Left(e2_OLE.description, 16000)
						ls_Status_Load = ls_Status_Load + "~r~n$$HEX5$$2404300439043b042000$$ENDHEX$$" + ls_file_name + " $$HEX20$$41043e044504400430043d04380442044c0420003d04350420004304340430043b043e0441044c04$$ENDHEX$$, $$HEX19$$32043e0437043c043e0436043d043e0420003e043d04200043043604350420003a0435043c04$$ENDHEX$$-$$HEX8$$42043e0420003e043a0440044b044204$$ENDHEX$$. PDF Error: " &
							+ "~r~nMy OLERuntimeError: " + e2_OLE.GetMessage() &
							+ "~r~n$$HEX15$$1e043f043804410430043d043804350420003e044804380431043a043804$$ENDHEX$$: " + ls_info &
							+ "~r~n$$HEX16$$1f043e043b043d043e043504200038043c044f0420004404300439043b043004$$ENDHEX$$: " + ls_path_1
						li_Ret = 1
					
					catch ( RuntimeError e2_RE )
						ls_Status_Load = ls_Status_Load + "~r~n$$HEX5$$2404300439043b042000$$ENDHEX$$" + ls_file_name + " $$HEX20$$41043e044504400430043d04380442044c0420003d04350420004304340430043b043e0441044c04$$ENDHEX$$. PDF Error: " &
							+ "~r~nMy RuntimeError: " + e2_RE.GetMessage() &
							+ "~r~n$$HEX16$$1f043e043b043d043e043504200038043c044f0420004404300439043b043004$$ENDHEX$$: " + ls_path_1
						li_Ret = 1
						
					catch ( throwable e2_T )
						ls_Status_Load = ls_Status_Load + "~r~n$$HEX5$$2404300439043b042000$$ENDHEX$$" + ls_file_name + " $$HEX20$$41043e044504400430043d04380442044c0420003d04350420004304340430043b043e0441044c04$$ENDHEX$$. PDF Error: " &
						+ "~r~nMy Thowable: " + e2_T.GetMessage() + "~r~n$$HEX16$$1f043e043b043d043e043504200038043c044f0420004404300439043b043004$$ENDHEX$$: " + ls_path_1
						li_Ret = 1
					finally
						//as_error = "Finally_Thowable."
				end try
																				// $$HEX34$$150441043b043804200031044b043b04380420003e044804380431043a04380420003f0440043804200041043e044504400430043d0435043d0438043804200032042000$$ENDHEX$$PDF, $$HEX21$$3804340451043c0420003d043004200041043b043504340443044e044904380439042000480430043304$$ENDHEX$$.
																				//if li_Ret > 0 then goto Next_Step
				if li_Ret = 0 then 
					ls_Status_Load = ls_Status_Load + "~r~n$$HEX14$$12044b04330440044304360435043d0420004404300439043b042000$$ENDHEX$$" + "PDF: "  + ls_path_1
					ls_path = ls_path_1	//$$HEX26$$21043e044504400430043d0438043c0420003f043e043b043d043e043504200038043c044f0420004404300439043b0430042000$$ENDHEX$$PDF, $$HEX26$$350433043e0420003c044b04200031044304340435043c0420003e0442043f044004300432043b044f0442044c04200032042000$$ENDHEX$$Excel "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel"
				end if
				If cbx_xls.checked = false Then					//$$HEX7$$1f044204380447043a0430042000$$ENDHEX$$'.xls' $$HEX14$$3d043504200043044104420430043d043e0432043b0435043d043004$$ENDHEX$$, $$HEX31$$37043d04300447043804420420004404300439043b04200015043a04410435043b044c0420003d04300434043e0420004304340430043b04380442044c04$$ENDHEX$$, $$HEX14$$3d043e04200042043e043b044c043a043e04200034043b044f042000$$ENDHEX$$"$$HEX21$$12044b0432043e04340420003e0442044704350442043e0432042000320420004404300439043b044b04$$ENDHEX$$", $$HEX19$$38043d043004470435042000470442043e042000340435043b04300442044c04200041042000$$ENDHEX$$"$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel"?
																			//$$HEX19$$20043004370420003f043e043a0430042000320441045104200045043e0440043e0448043e04$$ENDHEX$$, $$HEX14$$370430043a0440043e0435043c0420003a043d043804330443042000$$ENDHEX$$Excel. $$HEX40$$18043d0430044704350420003d04350437043b044c0437044f0420003a043e043f04380440043e043204300442044c042000380420004304340430043b044f0442044c0420004404300439043b044b04$$ENDHEX$$.
																			//SYBASE-8377 $$HEX3$$100418042104$$ENDHEX$$. $$HEX42$$14043e044004300431043e0442043a043004200032044b0433044004430437043a043804200030043a0442043e0432042000380420001404210420003f043e0420003a043004420430043b043e04330430043c04$$ENDHEX$$.  $$HEX12$$1f043e04200034043504390441044204320438044e042000$$ENDHEX$$"$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" $$HEX22$$3d04300434043e0420003e0442043f044004300432043b044f0442044c0420004404300439043b044b042000$$ENDHEX$$PDF $$HEX1$$3804$$ENDHEX$$/$$HEX4$$38043b0438042000$$ENDHEX$$XLS 
					if isValid(lnv_golden.inv_oleobject) then 
						ll_RC = lnv_golden.inv_oleobject.WorkBooks.Count	//$$HEX22$$2704380441043b043e0420003e0442043a0440044b0442044b04450420003a043d0438043304200032042000$$ENDHEX$$Excel ($$HEX16$$14043e043b0436043d043004200031044b0442044c0420003e0434043d043004$$ENDHEX$$!)
						if ll_RC > 0 then
							lnv_golden.inv_oleobject.WorkBooks(1).Close(FALSE)
						end if
					end if
																		//FileDelete(ls_file_name)
																		//$$HEX29$$2304340430043b0438043c0420004404300439043b0420003e044204470451044204300420003204200044043e0440043c043004420435042000$$ENDHEX$$Excel.
					FileDelete(lnv_golden.is_file_Full_Name)
				Else
					ls_path_1 = lnv_golden.is_file_Full_Name		// $$HEX17$$1f043e043b043d043e043504200038043c044f0420004404300439043b0430042000$$ENDHEX$$Excel. $$HEX33$$270442043e04200031044304340435043c0420003a043e043f04380440043e043204300442044c0420003f044004380420003e0442043f044004300432043a043504$$ENDHEX$$.
					ls_Status_Load = ls_Status_Load + "~r~n$$HEX14$$12044b04330440044304360435043d0420004404300439043b042000$$ENDHEX$$" + "XLS: "  + ls_path_1
				End If
			Else
																				//$$HEX8$$1f044204380447043a04300420002000$$ENDHEX$$and cbx_pdf.checked $$HEX14$$3d043504200043044104420430043d043e0432043b0435043d043004$$ENDHEX$$, $$HEX34$$42043e0420004004300431043e044204300435043c04200042043e043b044c043a043e042000410420004404300439043b043e043c04200015043a04410435043b044c04$$ENDHEX$$.
				 if Not cbx_pdf.checked then
					ls_path_1 = lnv_golden.is_file_Full_Name		// $$HEX17$$1f043e043b043d043e043504200038043c044f0420004404300439043b0430042000$$ENDHEX$$Excel. $$HEX33$$270442043e04200031044304340435043c0420003a043e043f04380440043e043204300442044c0420003f044004380420003e0442043f044004300432043a043504$$ENDHEX$$.
					ls_file_name = lnv_golden.is_file_name			// $$HEX30$$18043c044f04200041043e044504400430043d0451043d043d043e0433043e0420004404300439043b04300420003e04420447045104420430042000$$ENDHEX$$($$HEX21$$31043504370420003f0443044204380420003804200040043004410448043804400435043d0438044f04$$ENDHEX$$)
					ls_Status_Load = ls_Status_Load + "~r~n$$HEX14$$12044b04330440044304360435043d0420004404300439043b042000$$ENDHEX$$" + "XLS: " + ls_path_1
				 end if
			End If																// cbx_pdf.checked 
			//-->
			if ls_action = "$$HEX21$$12044b0432043e04340420003e0442044704350442043e0432042000320420004404300439043b044b04$$ENDHEX$$" then
																				// $$HEX26$$150441043b043804200012044b0432043e04340420003e0442044704350442043e0432042000320420004404300439043b044b04$$ENDHEX$$, $$HEX23$$3804340451043c0420003a04200041043b043504340443044e0449043504390420004104420440043e043a043504$$ENDHEX$$, $$HEX14$$34043b044f0420001e0442043f04400430043204380442044c042000$$ENDHEX$$Excel, $$HEX19$$3f0440043e0434043e043b043604300435043c04200040043004370433043e0432043e044004$$ENDHEX$$.
				GOTO Next_Step			
			end if
																				//<!-- SYBASE-17401 20250818 Gronskiy
			string ls_distination_path, ls_distination_path_pdf
			string ls_source_path
			
			if ls_action = "$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$" and ll_sign_elec <> 1 then
																			// SYBASE-17698  $$HEX35$$1e0442043f044004300432043a04300420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e0432042000320420001b041a0420002000$$ENDHEX$$ABogachenkov 20.08.2025  $$HEX15$$14043e0431043004320438043b042000430441043b043e04320438043504$$ENDHEX$$:  and ll_sign_elec <> 1
				ls_Status_Load = 'OK'
				ls_error = ''
				li_err = 0
				
				ls_source_path = lnv_golden.is_file_full_name //$$HEX16$$3f043e043b043d043e043504200038043c044f0420004404300439043b043004$$ENDHEX$$
				If not IsValid(lnv_golden) Then
					lnv_golden = create n_cst_golden
				End If	
				
				ls_file_name = lnv_golden.is_file_name + '.xlsx'
				
				//<!-- SUPRT-15173 20251125 Gronskiy
				//$$HEX52$$1c043e044204380432043004460438043e043d043d044b043504200030043a0442044b042000310440043e043a04350440043e04320420003f0440043804200032044b043f043e043b043d0435043d0438043804200034043504390441044204320438044f042000$$ENDHEX$$"$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$" 
				//$$HEX30$$3d04350420003d04300445043e0434044f04420420003f04430442044c0420003204200041043f044004300432043e0447043d0438043a0435042000$$ENDHEX$$"$$HEX20$$10043404400435044104300420003f043e043404400430043704340435043b0435043d0438043904$$ENDHEX$$...." $$HEX17$$380420003f043004340430044e0442042000320420003f0430043f043a0443042000$$ENDHEX$$"$$HEX17$$1d0435043e04420441043e0440044204380440043e04320430043d043d044b043504$$ENDHEX$$"
				ls_recep_name = string(dw_list.object.recep_name[ll_row])
				ld_our_subj_id =  dec(dw_list.object.our_subj_id[ll_row])
				ls_distination_path = lnv_golden.uf_get_report_location (ls_recep_name,ld_our_subj_id)
				//ls_distination_path = lnv_golden.uf_get_location_pdf_by_rep_id (ll_rep_id, 'Excel')
																								//				ls_distination_path = lnv_string.of_GlobalReplace( ls_distination_path, "\\MOS.RENINS.COM\PUBLIC\WORKGROUPS", "T:")
																								//				ls_distination_path = lnv_string.of_GlobalReplace( ls_distination_path, "W:", "T:")
				//-->
				ls_distination_path = lnv_string.of_GlobalReplace( ls_distination_path, "\\MOS.RENINS.COM\PUBLIC\WORKGROUPS", "W:")
								
				ls_distination_path = ls_distination_path + '\$$HEX9$$1c043e044204380432043004460438044f04$$ENDHEX$$'
				lnv_golden.of_createdirectorytree(ls_distination_path)
				ll_RC = FileCopy(ls_source_path, ls_distination_path + '\' + ls_file_name , true)
								
				If ll_RC = 1 Then 
					ls_file_name = lnv_golden.is_file_name + '.pdf'
					lnv_golden.inv_oleobject.DisplayAlerts = False			//$$HEX34$$270442043e0431044b0420004404300439043b0420003c043e0436043d043e04200031044b043b043e0420003f04350440043504370430043f0438044104300442044c04$$ENDHEX$$, $$HEX22$$350441043b04380420003e043d04200043043604350420004104430449043504410442043204430435044204$$ENDHEX$$.
					lnv_golden.inv_oleobject.WorkBooks(1).ExportAsFixedFormat(0, ls_file_name, 0)
					lnv_golden.inv_oleobject.DisplayAlerts = True
					ls_source_path = lnv_string.of_GlobalReplace( ls_source_path, ".xlsx", ".pdf")
					ll_RC = FileCopy(ls_source_path, ls_distination_path + '\' + ls_file_name , true)
					
					If ll_RC = 1 Then
						dw_list.SetItem(ll_row, "send_state", 'S')
					Else
						li_err = ll_RC
						ls_error = '$$HEX25$$1e044804380431043a04300420003a043e043f04380440043e04320430043d0438044f0420004404300439043b0430042000$$ENDHEX$$' + string(li_err)
					End If	
				Else
					li_err = ll_RC
					ls_error = '$$HEX24$$1e044804380431043a04300420003a043e043f04380440043e04320430043d0438044f0420004404300439043b043004$$ENDHEX$$' + string(li_err)
				End If
				
				dw_list.SetItem(ll_row, "send_path", ls_distination_path)
				dw_list.SetItem(ll_row, "rep_full_name", ls_file_name)
				
				If ls_error > '' Then ls_Status_Load = ls_error
				dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)
				
				dw_list.Update()
				GOTO Next_Step		
			End If	
																						//-->
			
			if ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' or ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$' then
																						// SYBASE-14808 $$HEX60$$1e0442043f044004300432043a04300420003804200041043e044504400430043d0435043d04380435042000320420003f0430043f043a04430420003e0442044704350442043e04320420003f043e04200048044204300442043d044b043c0420003f0440043e04340430043204460430043c0420002000$$ENDHEX$$ABogachenkov 12.11.2024
																						// $$HEX17$$1f04430442044c0420003804200038043c044f0420004404300439043b0430042000$$ENDHEX$$Excel $$HEX21$$41043e043704340430043d043d043e0433043e0420003e04420447045104420430042000380437042000$$ENDHEX$$lnv_golden
																						// is_file_path			// $$HEX31$$1a043004420430043b043e043304200041043e044504400430043d0435043d0438044f0420004404300439043b04300420003e0442044704510442043004$$ENDHEX$$
																						// is_file_name			// $$HEX30$$18043c044f04200041043e044504400430043d0451043d043d043e0433043e0420004404300439043b04300420003e04420447045104420430042000$$ENDHEX$$($$HEX21$$31043504370420003f0443044204380420003804200040043004410448043804400435043d0438044f04$$ENDHEX$$)
																						// is_file_name_my		// $$HEX43$$18043c044f0420003804200040043004410448043804400435043d0438043504200041043e044504400430043d0451043d043d043e0433043e0420004404300439043b04300420003e04420447045104420430042000$$ENDHEX$$($$HEX8$$31043504370420003f04430442043804$$ENDHEX$$)
																						// is_file_Full_Name		// $$HEX37$$1f043e043b043d043e043504200038043c044f04200041043e044504400430043d0451043d043d043e0433043e0420004404300439043b04300420003e04420447045104420430042000$$ENDHEX$$Excel ($$HEX25$$32043a043b044e04470430044f0420003f04430442044c0420003804200040043004410448043804400435043d0438043504$$ENDHEX$$)
				
				ls_path_1 = lnv_golden.is_file_Full_Name					// $$HEX17$$1f043e043b043d043e043504200038043c044f0420004404300439043b0430042000$$ENDHEX$$Excel. $$HEX33$$270442043e04200031044304340435043c0420003a043e043f04380440043e043204300442044c0420003f044004380420003e0442043f044004300432043a043504$$ENDHEX$$.
				ls_file_name = lnv_golden.is_file_name_my					// $$HEX23$$18043c044f0420003804200040043004410448043804400435043d043804350420004404300439043b0430042000$$ENDHEX$$Excel ($$HEX8$$31043504370420003f04430442043804$$ENDHEX$$)	
				
																						// $$HEX14$$370430043a0440043e0435043c0420003a043d043804330443042000$$ENDHEX$$Excel. $$HEX39$$18043d0430044704350420003d0435043b044c0437044f0420003a043e043f04380440043e043204300442044c042000380420004304340430043b044f0442044c0420004404300439043b044b04$$ENDHEX$$.
				if isValid (lnv_golden.inv_oleobject) then 
					ll_RC = lnv_golden.inv_oleobject.WorkBooks.Count	//$$HEX22$$2704380441043b043e0420003e0442043a0440044b0442044b04450420003a043d0438043304200032042000$$ENDHEX$$Excel ($$HEX16$$14043e043b0436043d043004200031044b0442044c0420003e0434043d043004$$ENDHEX$$!)
					if ll_RC > 0 then
						lnv_golden.inv_oleobject.WorkBooks(1).Close (FALSE)
					end if
				end if
																						// $$HEX11$$3e0442043f044004300432043b044f0435043c042000$$ENDHEX$$email $$HEX21$$3f043e0420003004340440043504410430043c0420003804370420003c04300441044104380432043004$$ENDHEX$$: lsa_sel_email[]
																						
																						// SYBASE-15837  ABogachenkov	23.12.2024	$$HEX47$$2804300431043b043e043d044b0420003f043804410435043c04200034043b044f0420003e0442043f044004300432043a04380420003e0442044704350442043e04320420003f043e0420003f0440043e04340430043204460430043c04$$ENDHEX$$
																						// $$HEX50$$370430043c0435043d044f0435043c0420004204350433043804200032042000420435043c043504200038042000420435043b04350420003f04380441044c043c043004200038043704200041043f044004300432043e0447043d0438043a0430042000$$ENDHEX$$ls_mail_subject_tmpl, ls_mail_body_tmpl $$HEX11$$3d0430042000340430043d043d044b04350420002000$$ENDHEX$$-->>
				ls_mail_subject = lnv_string.of_GlobalReplace (ls_mail_subject_tmpl, '|REP_NUMBER|', ls_rep_number)
																						/*
																						if ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' then
																							ls_mail_body = lnv_string.of_GlobalReplace (ls_mail_body_tmpl, '|DATE_RESULT|', ls_date4mail)
																							
																						else
																							ls_mail_body = lnv_string.of_GlobalReplace (ls_mail_body_tmpl, '|TIME_AGREED|', mid (ls_date4mail, 13, 5))
																							ls_mail_body = lnv_string.of_GlobalReplace (ls_mail_body, '|DATE_AGREED|', left (ls_date4mail, 10))
																						end if
																						*/
				lsa_files4email[1] = ls_path_1
				
																						/*
																						if ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' then
																							ls_mail_subject = '$$HEX21$$1f044004350434043204300440043804420435043b044c043d044b04390420003e044204470435044204$$ENDHEX$$. $$HEX18$$28044204300442043d044b043504200041043e0442044004430434043d0438043a043804$$ENDHEX$$. '+ ls_rep_number
																							ls_mail_body = '$$HEX11$$14043e04310440044b0439042000340435043d044c04$$ENDHEX$$! ~r~n~r~n' + &
																									'$$HEX38$$12043e04200032043b043e04360435043d043804380420003e04420447043504420420003f043e04200048044204300442043d044b043c0420003f0440043e04340430043204460430043c04$$ENDHEX$$.~r~n' + &
																									'$$HEX28$$120441044e04200038043d0444043e0440043c043004460438044e0420003e04200041043e0442044004430434043d0438043a0430044504$$ENDHEX$$, $$HEX25$$3a043e0442043e0440044b043c0420003d04350420003d04430436043d043e0420003f043e0420003a0430043a0438043c04$$ENDHEX$$-$$HEX14$$3b04380431043e0420003f0440043804470438043d0430043c042000$$ENDHEX$$($$HEX18$$32043a043b044e04470430044f042000430432043e043b044c043d0435043d0438043504$$ENDHEX$$) $$HEX12$$3d0430044704380441043b044f0442044c0420001a041204$$ENDHEX$$, '+ &
																									'$$HEX62$$30042000420430043a04360435042000370430043f0440043e0441044b0420003d0430042000380441043a043b044e04470435043d043804350420003804200034043e0433044004430437043a044304200034043e0433043e0432043e0440043e0432042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$, $$HEX27$$3f0440043e0441044c043104300420003d0430043f044004300432043b044f0442044c0420003d04300420004f04490438043a042000$$ENDHEX$$'+ &
																									'$$HEX36$$12044b043f043b0430044204300420003a043e043c0438044104410438043e043d043d043e0433043e04200032043e0437043d0430043304400430043604340435043d0438044f04$$ENDHEX$$. ~r~n~r~n' + &
																									'$$HEX31$$180442043e0433043e0432044b04390420003e04420447043504420420003104430434043504420420003d0430043f044004300432043b0435043d042000$$ENDHEX$$'+ ls_date4mail +' $$HEX1$$3304$$ENDHEX$$. ~r~n~r~n' + &
																									'$$HEX36$$1f0440043e0441044c043104300420003d04350420003e044204320435044704300442044c0420003d0430042000340430043d043d043e04350420003f04380441044c043c043e04$$ENDHEX$$, $$HEX1$$4204$$ENDHEX$$.$$HEX1$$3a04$$ENDHEX$$. $$HEX30$$3e043d043e042000410444043e0440043c04380440043e04320430043d043e0420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$. '+ &
																									'$$HEX64$$1f043e04200032043e043f0440043e04410430043c042000410432044f04370430043d043d044b043c042000410420003e0442044704350442043e043c0420003d0435043e04310445043e04340438043c043e0420003e043104400430044904300442044c0441044f0420003f043e0420003004340440043504410443042000$$ENDHEX$$InfoCommissions@renins.com'
																						else
																							ls_mail_subject = '$$HEX14$$180442043e0433043e0432044b04390420003e044204470435044204$$ENDHEX$$. $$HEX18$$28044204300442043d044b043504200041043e0442044004430434043d0438043a043804$$ENDHEX$$. '+ ls_rep_number
																							ls_mail_body = '$$HEX11$$14043e04310440044b0439042000340435043d044c04$$ENDHEX$$! ~r~n~r~n' + &
																									'$$HEX44$$1d0430043f044004300432043b044f0435043c0420003d043004200041043e0433043b04300441043e04320430043d04380435042000380442043e0433043e04320443044e04200032044b0433044004430437043a044304$$ENDHEX$$.~r~n' + &
																									'$$HEX33$$1f044004350434043e0441044204300432043b0435043d0438043504200041043e0433043b04300441043e04320430043d0438044f0420001320200034043e042000$$ENDHEX$$'+ mid (ls_date4mail, 13, 5) + ' $$HEX7$$3f043e0420001c0421041a042000$$ENDHEX$$'+ left (ls_date4mail, 10) +' $$HEX1$$3304$$ENDHEX$$. ~r~n~r~n' + &
																									'$$HEX10$$1d0430043f043e043c0438043d04300435043c04$$ENDHEX$$, $$HEX68$$470442043e04200031043504370420003f043e04340442043204350440043604340435043d0438044f042000380442043e0433043e0432043e043904200032044b0433044004430437043a04380420004104200012041b041e04160415041d04180415041c0420003204200043043a043004370430043d043d044b0439042000410440043e043a04$$ENDHEX$$, $$HEX33$$340430043d043d044b04350420003d04300420003e043f043b0430044204430420003f04400438043d044f0442044b0420003d043504200031044304340443044204$$ENDHEX$$.~r~n~r~n' + &
																									'$$HEX36$$1f0440043e0441044c043104300420003d04350420003e044204320435044704300442044c0420003d0430042000340430043d043d043e04350420003f04380441044c043c043e04$$ENDHEX$$, $$HEX1$$4204$$ENDHEX$$.$$HEX1$$3a04$$ENDHEX$$. $$HEX30$$3e043d043e042000410444043e0440043c04380440043e04320430043d043e0420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$. '+ &
																									'$$HEX64$$1f043e04200032043e043f0440043e04410430043c042000410432044f04370430043d043d044b043c042000410420003e0442044704350442043e043c0420003d0435043e04310445043e04340438043c043e0420003e043104400430044904300442044c0441044f0420003f043e0420003004340440043504410443042000$$ENDHEX$$InfoCommissions@renins.com'
																						end if	*/
																						
																						// !!! !!!!
				if ll_one_email = 1 then
																						// SYBASE-15840 $$HEX61$$1e0442043f044004300432043a04300420003e0434043d043e0433043e0420003f04380441044c043c0430042000410420003d04350441043a043e043b044c043a0438043c04380420003e04420447043504420430043c04380420003f043e0420003f0440043e04340430043204460430043c04200020002000$$ENDHEX$$ABogachenkov 27.12.2024
																						// $$HEX40$$150441043b043804200032044104350420003e0442044704350442044b0420003e0442043f044004300432043b044f0435043c0420003e0434043d0438043c0420003f04380441044c043c043e043c04$$ENDHEX$$, $$HEX39$$42043e04200032043c043504410442043e0420003e0442043f044004300432043a0438042000370430043f043e043b043d044f0435043c04200041044204400443043a0442044304400443042000$$ENDHEX$$str_one_email:
																						//	string	email			- email $$HEX10$$3f043e043b04430447043004420435043b044f04$$ENDHEX$$
																						//	string	subject		- $$HEX11$$420435043c04300420003f04380441044c043c043004$$ENDHEX$$
																						//	string	body			- $$HEX12$$420435043a044104420420003f04380441044c043c043004$$ENDHEX$$
																						// string   sending_status - $$HEX22$$41044204300442044304410420003e0442043f044004300432043a04380420003e0442044704350442043004$$ENDHEX$$
																						//	string	files[]		- $$HEX17$$4404300439043b044b042000410420003e04420447043504420430043c0438042000$$ENDHEX$$($$HEX4$$38043c044f042000$$ENDHEX$$+ $$HEX4$$3f04430442044c04$$ENDHEX$$)
																						//	string	file_name[]	- $$HEX12$$38043c0435043d04300420004404300439043b043e043204$$ENDHEX$$
																						//	string	dst_path[]	- $$HEX26$$3f04430442044c04200034043b044f04200041043e044504400430043d0435043d0438044f0420004404300439043b043e043204$$ENDHEX$$
																						//	long		row[]			- $$HEX18$$162120004104420440043e043a04380420003e0442044704350442043004200032042000$$ENDHEX$$dw
					j=0
					for i=1 to upperBound (lstr_1e)
						if lower (lstr_1e[i].email) = trim (lower (lsa_sel_email[1])) then
							j=i
							exit
						end if
					next
					if j = 0 then 
						j = upperBound (lstr_1e) + 1 
						ls_email_all = trim (lsa_sel_email[1])
						lstr_1e[j].email = ls_email_all
						ls_one_email_subject=''
						
						select top 1 email_subject into :ls_one_email_subject from ais_sellers_reports_config 
						 where email_subject is not Null and ltrim (rtrim (email_list)) = :ls_email_all and one_email = 1 ;

						lstr_1e[j].subject = lnv_string.of_GlobalReplace (ls_mail_subject_tmpl, '|REP_NUMBER|', nvl (ls_one_email_subject,''))
						lstr_1e[j].body = ls_mail_body
						lstr_1e[j].sending_status = ls_Status_Load
					end if
					i = upperBound (lstr_1e[j].files) + 1
					lstr_1e[j].files[i] = ls_path_1
					lstr_1e[j].file_name[i] = ls_file_name
					lstr_1e[j].dst_path[i] = ls_dst_path
					lstr_1e[j].row[i] = ll_row
					li_Ret = 9
					
				else
																								// $$HEX42$$350441043b04380420003e0442043f044004300432043a04300420003a043004360434043e0433043e0420003e044204470435044204300420003e0434043d0438043c0420003f04380441044c043c043e043c04$$ENDHEX$$, $$HEX19$$42043e0420003e0442043f044004300432043b044f0435043c04200041044004300437044304$$ENDHEX$$
					li_Ret = parent.uf_send_email (ls_mail_body, ls_mail_subject, is_frommail, lsa_sel_email, lsa_files4email, ls_errors)
					if li_Ret <> 0 then
						ls_Status_Load += ' '+ ls_errors
						li_Ret = 1
						ll_sending_err ++
					else
						ll_reports_sent ++
																							// $$HEX24$$3a043e043f0438044004430435043c0420003e0442044704350442042000320420003a043004420430043b043e043304$$ENDHEX$$, $$HEX23$$43043a043004370430043d043d044b04390420003204200041043f044004300432043e0447043d0438043a043504$$ENDHEX$$
						if right (ls_dst_path, 1) <> '\' then ls_path_2 = ls_dst_path + '\' else ls_path_2 = ls_dst_path
						if ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' then
																								// $$HEX50$$34043b044f0420003f044004350434043204300440043804420435043b044c043d043e0433043e0420003e0442044704350442043004200034043e0431043004320438043c0420003a04200038043c0435043d04380420004404300439043b0430042000$$ENDHEX$$"$$HEX15$$3f044004350434043204300440043804420435043b044c043d044b043904$$ENDHEX$$"
							ll_lpos = lastpos (ls_file_name, '.')
							ls_file_name = left (ls_file_name, ll_lpos - 1) + '_$$HEX15$$3f044004350434043204300440043804420435043b044c043d044b043904$$ENDHEX$$' + mid (ls_file_name, ll_lpos)
						end if
						ll_RC = FileCopy (ls_path_1, ls_path_2 + ls_file_name, true)
						choose case ll_RC
							case -1
								ls_Status_Load += "~r~n$$HEX19$$1e044804380431043a04300420004704420435043d0438044f0420004404300439043b043004$$ENDHEX$$: " + ls_path_1
								li_Ret = 1
							case -2
								ls_Status_Load += "~r~n$$HEX19$$1e044804380431043a0430042000370430043f0438044104380420004404300439043b043004$$ENDHEX$$: " + ls_path_2 + ls_file_name
								li_Ret = 1
							case 1
																									//$$HEX42$$1f0440043e043204350440044f0435043c0420003d0430043b04380447043804350420004404300439043b0430042000320420003f0430043f043a04350420003d04300437043d043004470435043d0438044f04$$ENDHEX$$
								if FileExists (ls_path_2 + ls_file_name) then	
																						/*if ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' then
																							//$$HEX26$$3c0435043d044f0435043c04200041044204300442044304410420003e0442043f044004300432043a04380420003d0430042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$
																							ls_send_state = 'P'
																						else
																							// Email $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$
																							ls_send_state = 'F'
																						end if	*/
									ls_send_state = ls_send_state_new
									
																						//$$HEX40$$2304340430043b044f0435043c0420003804410445043e0434043d044b04390420004404300439043b0420003f043e0441043b04350420003a043e043f04380440043e04320430043d0438044f042000$$ENDHEX$$
									FileDelete (ls_path_1)
								else
									ls_Status_Load += "~r~n$$HEX6$$1e044804380431043a043004$$ENDHEX$$!: $$HEX6$$4404300439043b0430042000$$ENDHEX$$'" + ls_file_name + "' $$HEX25$$3d04350442042000320420003a043004420430043b043e043304350420003d04300437043d043004470435043d0438044f04$$ENDHEX$$: " + ls_dst_path
									li_Ret = 1
								end if
						end choose
					end if
				end if
				//   <<--
				GOTO Next_Step			
			end if																						// ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' or ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$'
			
			if ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" and not lb_diadoc or ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" and lb_LK &
			  or ls_action = '$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$' and lb_LK then			// SYBASE-17698  $$HEX35$$1e0442043f044004300432043a04300420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e0432042000320420001b041a0420002000$$ENDHEX$$ABogachenkov 20.08.2025
																										//$$HEX37$$1e043f0440043504340435043b0438043c04200038043c044f0420004404300439043b043004200034043b044f04200041043e044504400430043d0435043d0438044f04200032042000$$ENDHEX$$pdf.
				ls_file_name = lnv_golden.is_file_name										// $$HEX10$$18043c044f0420004404300439043b0430042000$$ENDHEX$$Excel, $$HEX14$$310435043704200040043004410448043804400435043d0438044f04$$ENDHEX$$.
				
																										// SYBASE-6082 $$HEX10$$14043e043f043e043b043d0435043d0438044f04$$ENDHEX$$. 2020-04-27 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.  
																										//$$HEX68$$18043c044f0420004404300439043b04300420004d043b0435043a04420440043e043d043d043e0433043e04200030043a044204300420003f044004380420003e0442043f044004300432043a04350420003d04300420003f043e0434043f04380441044c04200034043e043b0436043d043e04200031044b0442044c0420003204380434043004$$ENDHEX$$: $$HEX24$$11043e0439043a043e0432043004200015041b0415041d041004200021041504200413041504150412041d0410042000$$ENDHEX$$8993_20 $$HEX7$$30043e042000140412041e042304$$ENDHEX$$.
				if ll_sign_elec = 1 then															//$$HEX21$$14043b044f0420002d043b0435043a04420440043e043d043d044b044504200010043a0442043e043204$$ENDHEX$$
					if ls_action = '$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$' then
																										// SYBASE-17698  $$HEX48$$14043b044f0420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e043204200034043e043104300432043b044f0435043c0420003a04200038043c0435043d04380420004404300439043b0430042000$$ENDHEX$$'$$HEX2$$1c041004$$ENDHEX$$' ABogachenkov 20.08.2025
						ls_file_name = ls_file_name + " $$HEX2$$1c041004$$ENDHEX$$"
					else
																										// $$HEX32$$1e043f0440043504340435043b044f0435043c042000420438043f04200034043e0433043e0432043e04400430042000320420003e0442044704510442043504$$ENDHEX$$
						select eb.basis_type_id
						into :ll_RC
						from dbo.ais_entity_basis eb
						where eb.mis_ag_id = :ld_mis_ag_id 								//in (65377141, 65377156)
						using SQLCA;
																										// $$HEX50$$3804200034043e043104300432043b044f0435043c0420003a04200038043c0435043d04380420004404300439043b0430042000420438043f04200034043e0433043e0432043e0440043004200010041404200038043b0438042000140412041e042304$$ENDHEX$$
						choose case ll_RC
																										// $$HEX11$$1c043e043b043e0447043d0438043a043e0432042000$$ENDHEX$$S-13698 15.02.24
							case 151
								ls_file_name = ls_file_name + " $$HEX5$$1004140420001e041004$$ENDHEX$$"
							case 51
								ls_file_name = ls_file_name + " $$HEX2$$10041404$$ENDHEX$$"
							case 99, 107 
								if right (ls_file_name, len(" $$HEX4$$140412041e042304$$ENDHEX$$")) <> " $$HEX4$$140412041e042304$$ENDHEX$$" then
									ls_file_name = ls_file_name + " $$HEX4$$140412041e042304$$ENDHEX$$"
								end if
						end choose
					end if 
				end if					
				ls_file_name = ls_file_name + ".pdf"		// $$HEX28$$14043e0431043004320438043c04200040043004410448043804400435043d0438043504200034043b044f0420004404300439043b043004$$ENDHEX$$, $$HEX51$$3a043e0442043e0440044b043904200031044304340435044204200041043e044504400430043d0451043d04200032042000420435043a04430449043804390420003a043004420430043b043e04330420003204200044043e0440043c043004420435042000$$ENDHEX$$PDF.
				
				// $$HEX72$$1f0435044004350438043c0435043d043e04320430043d043804350420004404300439043b04300420003d0438043604350420003e0442043c0435043d0435043d043e0420003d043e0420003f043e04360435043b0430043d0438044e0420003f043e043b044c0437043e0432043004420435043b0435043904200021043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2020-04-24
				//if ll_sign_elec = 1 then	
				//	//$$HEX21$$14043b044f0420002d043b0435043a04420440043e043d043d044b044504200010043a0442043e043204$$ENDHEX$$. $$HEX31$$18043c044f0420004404300439043b043004200030043a044204300420003c0435043d044f0435043c0420003d043004200034044004430433043e043504$$ENDHEX$$
				//	ls_file_name = "R_" + string(ll_rep_id, "0") + ".pdf"
				//end if					
				
				ls_path_1 = lnv_golden.is_file_path + "\" + ls_file_name		//$$HEX29$$14043e0431043004320438043c0420003f043e043b043d044b04390420003f04430442044c04200034043b044f0420004404300439043b043004$$ENDHEX$$, $$HEX37$$3a043e0442043e0440044b043904200031044304340435043c0420003a043e043f04380440043e043204300442044c0420003f044004380420003e0442043f044004300432043a043504$$ENDHEX$$.
				//expression.ExportAsFixedFormat(Type, Filename, Quality,	...., IncludeDocProperties, IgnorePrintAreas, From, To, OpenAfterPublish, FixedFormatExtClassPtr)
				TRY
					lnv_golden.inv_oleobject.DisplayAlerts = False			//$$HEX34$$270442043e0431044b0420004404300439043b0420003c043e0436043d043e04200031044b043b043e0420003f04350440043504370430043f0438044104300442044c04$$ENDHEX$$, $$HEX22$$350441043b04380420003e043d04200043043604350420004104430449043504410442043204430435044204$$ENDHEX$$.
					lnv_golden.inv_oleobject.WorkBooks(1).ExportAsFixedFormat(0, ls_file_name, 0)
					lnv_golden.inv_oleobject.DisplayAlerts = True
				catch ( OLERuntimeError e1_OLE )
					//$$HEX5$$2404300439043b042000$$ENDHEX$$PDF $$HEX19$$370430043f0438044104300442044c0420003d04350420004304340430043b043e0441044c04$$ENDHEX$$. $$HEX22$$1c043e0436043504420420003e043a0440044b04420420003e043d04200043043604350420003a0435043c04$$ENDHEX$$-$$HEX14$$42043e04200038043b04380420003504490451042000470442043e04$$ENDHEX$$-$$HEX10$$3b04380431043e042000410420003d0438043c04$$ENDHEX$$...
					ls_info = Left(e1_OLE.description, 16000)
					ls_Status_Load = ls_Status_Load + "~r~n$$HEX5$$2404300439043b042000$$ENDHEX$$" + ls_file_name + " $$HEX20$$41043e044504400430043d04380442044c0420003d04350420004304340430043b043e0441044c04$$ENDHEX$$. PDF Error: " &
						+ "~r~nMy OLERuntimeError: " + e1_OLE.GetMessage() &
						+ "~r~n$$HEX15$$1e043f043804410430043d043804350420003e044804380431043a043804$$ENDHEX$$: " + ls_info &
						+ "~r~n$$HEX16$$1f043e043b043d043e043504200038043c044f0420004404300439043b043004$$ENDHEX$$: " + ls_path_1
					li_Ret = 1
				
				catch ( RuntimeError e1_RE )
					ls_Status_Load = ls_Status_Load + "~r~n$$HEX5$$2404300439043b042000$$ENDHEX$$" + ls_file_name + " $$HEX20$$41043e044504400430043d04380442044c0420003d04350420004304340430043b043e0441044c04$$ENDHEX$$. PDF Error: " &
						+ "~r~nMy RuntimeError: " + e1_RE.GetMessage() &
						+ "~r~n$$HEX16$$1f043e043b043d043e043504200038043c044f0420004404300439043b043004$$ENDHEX$$: " + ls_path_1
					li_Ret = 1
					
				catch ( throwable e1_T )
					ls_Status_Load = ls_Status_Load + "~r~n$$HEX5$$2404300439043b042000$$ENDHEX$$" + ls_file_name + " $$HEX20$$41043e044504400430043d04380442044c0420003d04350420004304340430043b043e0441044c04$$ENDHEX$$. PDF Error: " &
					+ "~r~nMy Thowable: " + e1_T.GetMessage() + "~r~n$$HEX16$$1f043e043b043d043e043504200038043c044f0420004404300439043b043004$$ENDHEX$$: " + ls_path_1
					li_Ret = 1
				finally
				end try
			end if																		// ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" and not lb_diadoc
																						// $$HEX34$$150441043b043804200031044b043b04380420003e044804380431043a04380420003f0440043804200041043e044504400430043d0435043d0438043804200032042000$$ENDHEX$$PDF, $$HEX21$$3804340451043c0420003d043004200041043b043504340443044e044904380439042000480430043304$$ENDHEX$$.
			if li_Ret > 0 then goto Next_Step
			
																						//$$HEX2$$12042000$$ENDHEX$$PDF $$HEX9$$41043e044504400430043d0438043b043804$$ENDHEX$$, $$HEX35$$420435043f04350440044c0420003d04300434043e04200041043e044504400430043d04380442044c0420004404300439043b044b042000320420003c043504410442043e04$$ENDHEX$$, $$HEX23$$43043a043004370430043d043d043e04350420003204200041043f044004300432043e0447043d0438043a043504$$ENDHEX$$.
			IF ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" or ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" &
			  or ls_action = '$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$' then		// SYBASE-17698  $$HEX35$$1e0442043f044004300432043a04300420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e0432042000320420001b041a0420002000$$ENDHEX$$ABogachenkov 20.08.2025
																						//$$HEX19$$20043004370420003f043e043a0430042000320441045104200045043e0440043e0448043e04$$ENDHEX$$, $$HEX14$$370430043a0440043e0435043c0420003a043d043804330443042000$$ENDHEX$$Excel. $$HEX40$$18043d0430044704350420003d04350437043b044c0437044f0420003a043e043f04380440043e043204300442044c042000380420004304340430043b044f0442044c0420004404300439043b044b04$$ENDHEX$$.
				if isValid(lnv_golden.inv_oleobject) then 
					ll_RC = lnv_golden.inv_oleobject.WorkBooks.Count	//$$HEX22$$2704380441043b043e0420003e0442043a0440044b0442044b04450420003a043d0438043304200032042000$$ENDHEX$$Excel ($$HEX16$$14043e043b0436043d043004200031044b0442044c0420003e0434043d043004$$ENDHEX$$!)
					if ll_RC > 0 then
						lnv_golden.inv_oleobject.WorkBooks(1).Close(FALSE)
					end if
				end if
		
																					//$$HEX14$$14043b044f04200030043a0442043004200032043804340430042000$$ENDHEX$$"$$HEX11$$2d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$" $$HEX39$$3d04300434043e04200041043a043e043f04380440043e043204300442044c0420004404300439043b042000320420003f0430043f043a04430420003e0431043c0435043d043004200041042000$$ENDHEX$$ESB
																					//
																					//$$HEX27$$1004200032043e04420420004d0442043e0420003f0440043e04410438043b04380420003d0435042000340435043b04300442044c04$$ENDHEX$$! 	
																					//$$HEX11$$380420001f043e0434043f0430043f043a0443042000$$ENDHEX$$EDS $$HEX18$$3a043004420430043b043e043304300420003e0442043f044004300432043a0438042000$$ENDHEX$$PDF.  
																					// SYBASE-6082 $$HEX11$$14043e043f043e043b043d0435043d04380435042000$$ENDHEX$$2. 2020-04-27 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.  
																					//$$HEX34$$21043d043004470430043b04300420003a043e043f0438044004430435043c042000320420003f0430043f043a04430420003e0431043c0435043d043004200041042000$$ENDHEX$$ESB.
				If ll_sign_elec = 1 and (ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" and not lb_diadoc or ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" and lb_LK  &
			  				or ls_action = '$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$' and lb_LK) then	// SYBASE-17698  $$HEX35$$1e0442043f044004300432043a04300420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e0432042000320420001b041a0420002000$$ENDHEX$$ABogachenkov 20.08.2025

					if right(ls_dst_path_eds, 1) <> '\' then ls_path_2 = ls_dst_path_eds + '\' else ls_path_2 = ls_dst_path_eds
					ll_RC = FileCopy(ls_path_1, ls_path_2 + ls_file_name, true)
					choose case ll_RC
						case -1
							ls_Status_Load = ls_Status_Load + "~r~n$$HEX26$$1e044804380431043a04300420004704420435043d0438044f0420004404300439043b043004200034043b044f0420002d041f04$$ENDHEX$$: " + ls_path_1
							li_Ret = 1
						case -2
							ls_Status_Load = ls_Status_Load + "~r~n$$HEX26$$1e044804380431043a0430042000370430043f0438044104380420004404300439043b043004200034043b044f0420002d041f04$$ENDHEX$$: " + ls_path_2 + ls_file_name
							li_Ret = 1
						case 1
							if FileExists(ls_path_2 + ls_file_name) then	//$$HEX42$$1f0440043e043204350440044f0435043c0420003d0430043b04380447043804350420004404300439043b0430042000320420003f0430043f043a04350420003d04300437043d043004470435043d0438044f04$$ENDHEX$$, $$HEX16$$3d0430042000320441044f043a0438043904200041043b044304470430043904$$ENDHEX$$.
																					//$$HEX16$$17043404350441044c042000320441045104200045043e0440043e0448043e04$$ENDHEX$$
																					//ls_Status_Load = "(" + ls_dst_path_eds + "); "		//$$HEX21$$3f043804480435043c0420003f04430442044c04200041043e044504400430043d0435043d0438044f04$$ENDHEX$$.
								ls_send_state = 'S'							//$$HEX27$$1f043804480435043c04200041044204300442044304410420003e0442043f044004300432043a043804200030043a04420430042000$$ENDHEX$$"$$HEX9$$1e0442043f044004300432043b0435043d04$$ENDHEX$$"
								ls_state_new = 'S'								//$$HEX18$$1f043804480435043c042000410442043004420443044104200030043a04420430042000$$ENDHEX$$"$$HEX16$$1e0442043f044004300432043b0435043d0420003d04300420002d0426041f04$$ENDHEX$$"
																					//$$HEX88$$2304340430043b044f0442044c0420004404300439043b044b04200031044304340435043c042000340430043b043504350420003f043e0441043b04350420003a043e043f04380440043e04320430043d0438044f042000320420003a043004420430043b043e04330420003f043e0420003c04350441044204430420003d04300437043d043004470435043d0438044f04200038043704200041043f044004300432043e0447043d0438043a043004$$ENDHEX$$.
																					//FileDelete(lnv_golden.is_file_Full_Name)
																					//if ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" then 
																					//	FileDelete(ls_path_1)					//$$HEX32$$2304340430043b044f0435043c0420003804410445043e0434043d044b04390420004404300439043b0420003204200044043e0440043c043004420435042000$$ENDHEX$$PDF
																					//end if
								if lb_LK then 
																					// SYBASE-16790 $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 15-05-2025$$HEX1$$3304$$ENDHEX$$. $$HEX46$$2304340430043b0435043d043804350420003204400435043c0435043d043d044b04450420004404300439043b043e04320420003f043e0441043b04350420003a043e043f04380440043e04320430043d0438044f04200032042000$$ENDHEX$$..\SignMe\..							
									FileDelete(ls_path_1)					
									if FileExists(lnv_golden.is_file_Full_Name) then	
																					//$$HEX29$$2304340430043b0438043c0420004404300439043b0420003e044204470451044204300420003204200044043e0440043c043004420435042000$$ENDHEX$$Excel.
										FileDelete(lnv_golden.is_file_Full_Name)
									end if											// FileExists
								end if
																					//
																					// $$HEX43$$2404300439043b042000430441043f04350448043d043e0420003f043e043b043e04360438043b0438042000320420003f0430043f043a044304200034043b044f0420003e0431043c0435043d043004200041042000$$ENDHEX$$ESB
																					//, $$HEX42$$420435043f04350440044c0420003c043e0436043d043e0420003804200034043b044f04200041043504400432043804410430042000340430043d043d044b04350420003f043504400435043404300442044c04$$ENDHEX$$.
																					// $$HEX8$$4204300431043b043804460430042000$$ENDHEX$$ais_report_ecp_request
																					// $$HEX37$$2d044204300420003e043f04350440043004460438044f04200032044b043f043e043b043d044f043504420441044f042000320420004204400438043304330435044004350420002000$$ENDHEX$$tu_ais_report
							else
								ls_Status_Load = ls_Status_Load + "~r~n$$HEX6$$1e044804380431043a043004$$ENDHEX$$!: $$HEX14$$4404300439043b0430042000200034043b044f0420002d041f042000$$ENDHEX$$'" + ls_file_name + "' $$HEX25$$3d04350442042000320420003a043004420430043b043e043304350420003d04300437043d043004470435043d0438044f04$$ENDHEX$$:" + ls_dst_path
								li_Ret = 1
							end if
					end choose
				
				ElseIf ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" and not (lb_diadoc or lb_LK) Then
					ls_file_name = lnv_golden.is_file_name			// $$HEX30$$18043c044f04200041043e044504400430043d0451043d043d043e0433043e0420004404300439043b04300420003e04420447045104420430042000$$ENDHEX$$($$HEX21$$31043504370420003f0443044204380420003804200040043004410448043804400435043d0438044f04$$ENDHEX$$)
																				//ls_path_1 = lnv_golden.is_file_Full_Name		// $$HEX17$$1f043e043b043d043e043504200038043c044f0420004404300439043b0430042000$$ENDHEX$$Excel. $$HEX33$$270442043e04200031044304340435043c0420003a043e043f04380440043e043204300442044c0420003f044004380420003e0442043f044004300432043a043504$$ENDHEX$$.
																				//ls_path_1 = ls_path									// $$HEX17$$1f043e043b043d043e043504200038043c044f0420004404300439043b0430042000$$ENDHEX$$Excel $$HEX4$$38043b0438042000$$ENDHEX$$PDF. $$HEX33$$270442043e04200031044304340435043c0420003a043e043f04380440043e043204300442044c0420003f044004380420003e0442043f044004300432043a043504$$ENDHEX$$.
					if cbx_pdf.checked and cbx_xls.checked then
																				//$$HEX17$$150441043b04380420003d0430042000340435043904410442043204380438042000$$ENDHEX$$"$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" $$HEX22$$3f0440043e0441044204300432043b0435043d044b0420003e043104350420003f044204380447043a043804$$ENDHEX$$, $$HEX28$$42043e0420003d04300434043e0420003e0442043f04400430043204380442044c0420003e043104300420004404300439043b0430042000$$ENDHEX$$xls $$HEX2$$38042000$$ENDHEX$$pdf
																				//$$HEX31$$1f043e0420003a043e043404430420003d0438043604350420003e0442043f044004300432043804420441044f04200042043e043b044c043a043e042000$$ENDHEX$$xls, $$HEX25$$3f043e044d0442043e043c044304200041043d043004470430043b04300420003e0442043f0440043004320438043c042000$$ENDHEX$$pdf
																				//$$HEX13$$14043b044f0420003e0442043f044004300432043a0438042000$$ENDHEX$$pdf $$HEX25$$32043e0441043f043e043b044c043704430435043c0441044f0420003f043504400435043c0435043d043d043e0439042000$$ENDHEX$$ls_path // $$HEX17$$1f043e043b043d043e043504200038043c044f0420004404300439043b0430042000$$ENDHEX$$PDF. $$HEX33$$270442043e04200031044304340435043c0420003a043e043f04380440043e043204300442044c0420003f044004380420003e0442043f044004300432043a043504$$ENDHEX$$.
						ls_file_name = ls_file_name + ".pdf"
						if right(ls_dst_path, 1) <> '\' then ls_path_2 = ls_dst_path + '\' else ls_path_2 = ls_dst_path
						ll_RC = FileCopy(ls_path, ls_path_2 + ls_file_name, true)
						
						if ll_RC = -1 then 
							ls_Status_Load = ls_Status_Load + "~r~n$$HEX19$$1e044804380431043a04300420004704420435043d0438044f0420004404300439043b043004$$ENDHEX$$: " + ls_path
							li_Ret = 1
						end if
						if ll_RC = -2 then 
							ls_Status_Load = ls_Status_Load + "~r~n$$HEX19$$1e044804380431043a0430042000370430043f0438044104380420004404300439043b043004$$ENDHEX$$: " + ls_path_2 + ls_file_name
							li_Ret = 1
						end if
						if ll_RC = 1 then 										// $$HEX35$$2404300439043b04200034043e043b04360435043b04200031044b0442044c04200041043a043e043f04380440043e04320430043d042000430441043f04350448043d043e04$$ENDHEX$$.
							if FileExists(ls_path_2 + ls_file_name) then	//$$HEX42$$1f0440043e043204350440044f0435043c0420003d0430043b04380447043804350420004404300439043b0430042000320420003f0430043f043a04350420003d04300437043d043004470435043d0438044f04$$ENDHEX$$, $$HEX16$$3d0430042000320441044f043a0438043904200041043b044304470430043904$$ENDHEX$$.
																					//ls_Status_Load = ls_dst_path		//$$HEX17$$17043404350441044c042000320441045104200045043e0440043e0448043e042000$$ENDHEX$$- $$HEX21$$3f043804480435043c0420003f04430442044c04200041043e044504400430043d0435043d0438044f04$$ENDHEX$$.
								ls_send_state = 'S'
																					//$$HEX29$$2304340430043b0438043c0420004404300439043b0420003e044204470451044204300420003204200044043e0440043c043004420435042000$$ENDHEX$$PDF
									FileDelete(ls_path)							//$$HEX32$$2304340430043b044f0435043c0420003804410445043e0434043d044b04390420004404300439043b0420003204200044043e0440043c043004420435042000$$ENDHEX$$PDF
							else
								ls_Status_Load = ls_Status_Load + "~r~n$$HEX6$$1e044804380431043a043004$$ENDHEX$$!: $$HEX6$$4404300439043b0430042000$$ENDHEX$$'" + ls_file_name + "' $$HEX25$$3d04350442042000320420003a043004420430043b043e043304350420003d04300437043d043004470435043d0438044f04$$ENDHEX$$:" + ls_dst_path
								li_Ret = 1
							end if
						end if
					end if
																					//PDF $$HEX17$$3e0442043f0440043004320438043b043804200038043b04380420003d0435044204$$ENDHEX$$, $$HEX18$$3f0435044004350445043e04340438043c0420003a04200015043a04410435043b044e04$$ENDHEX$$.
					ls_file_name = lnv_golden.is_file_name_my			// $$HEX23$$18043c044f0420003804200040043004410448043804400435043d043804350420004404300439043b0430042000$$ENDHEX$$Excel ($$HEX8$$31043504370420003f04430442043804$$ENDHEX$$)

				ElseIf lb_diadoc Then 
					ls_path_1 = lnv_golden.is_file_Full_Name			// $$HEX17$$1f043e043b043d043e043504200038043c044f0420004404300439043b0430042000$$ENDHEX$$Excel. $$HEX33$$270442043e04200031044304340435043c0420003a043e043f04380440043e043204300442044c0420003f044004380420003e0442043f044004300432043a043504$$ENDHEX$$.
					ls_dst_path = ls_dst_path_eds 
					ls_file_name = lnv_golden.is_file_name				// $$HEX10$$18043c044f0420004404300439043b0430042000$$ENDHEX$$Excel, $$HEX14$$310435043704200040043004410448043804400435043d0438044f04$$ENDHEX$$.
					
					if ls_action = '$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$' then
																					// SYBASE-17776  $$HEX48$$14043b044f0420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e043204200034043e043104300432043b044f0435043c0420003a04200038043c0435043d04380420004404300439043b0430042000$$ENDHEX$$'$$HEX2$$1c041004$$ENDHEX$$' ABogachenkov 20.08.2025
						ls_file_name = ls_file_name + " $$HEX2$$1c041004$$ENDHEX$$"
					else
																					// SYBASE-6082 $$HEX10$$14043e043f043e043b043d0435043d0438044f04$$ENDHEX$$. 2020-04-27 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.  
																					//$$HEX68$$18043c044f0420004404300439043b04300420004d043b0435043a04420440043e043d043d043e0433043e04200030043a044204300420003f044004380420003e0442043f044004300432043a04350420003d04300420003f043e0434043f04380441044c04200034043e043b0436043d043e04200031044b0442044c0420003204380434043004$$ENDHEX$$: $$HEX24$$11043e0439043a043e0432043004200015041b0415041d041004200021041504200413041504150412041d0410042000$$ENDHEX$$8993_20 $$HEX7$$30043e042000140412041e042304$$ENDHEX$$.
																					// $$HEX32$$1e043f0440043504340435043b044f0435043c042000420438043f04200034043e0433043e0432043e04400430042000320420003e0442044704510442043504$$ENDHEX$$
						select eb.basis_type_id
						into :ll_RC
						from dbo.ais_entity_basis eb
						where eb.mis_ag_id = :ld_mis_ag_id 			//in (65377141, 65377156)
						using SQLCA;
																					// $$HEX50$$3804200034043e043104300432043b044f0435043c0420003a04200038043c0435043d04380420004404300439043b0430042000420438043f04200034043e0433043e0432043e0440043004200010041404200038043b0438042000140412041e042304$$ENDHEX$$
						choose case ll_RC
																					// $$HEX11$$1c043e043b043e0447043d0438043a043e0432042000$$ENDHEX$$S-13698 15.02.24
							case 151
								ls_file_name = ls_file_name + " $$HEX5$$1004140420001e041004$$ENDHEX$$"
							case 51
								ls_file_name = ls_file_name + " $$HEX2$$10041404$$ENDHEX$$"
							case 99, 107 
								if right (ls_file_name, len(" $$HEX4$$140412041e042304$$ENDHEX$$")) <> " $$HEX4$$140412041e042304$$ENDHEX$$" then
									ls_file_name = ls_file_name + " $$HEX4$$140412041e042304$$ENDHEX$$"
								end if
						end choose
					end if
	
					ls_file_name =Replace( lnv_golden.is_file_name_my, 1, len(lnv_golden.is_file_name), ls_file_name )	// $$HEX43$$1d043e0432043e043504200038043c044f0420004404300439043b043004200041042000410443044904350441044204320443044e04490438043c04200040043004410448043804400435043d04380435043c042000$$ENDHEX$$
				End If 															// lb_diadoc 
				
																					//$$HEX51$$220435043f04350440044c0420003a043e043f0438044004430435043c0420003b044e0431043e04390420004404300439043b04200030043a044204300420003f043e0420003c04350441044204430420003d04300437043d043004470435043d0438044f04$$ENDHEX$$, $$HEX29$$41042000370430043c0435043d043e0439042000410443044904350441044204320443044e044904350433043e0420004404300439043b043004$$ENDHEX$$
																					//, $$HEX11$$3a0440043e043c043504200032043804340430042000$$ENDHEX$$"$$HEX11$$2d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$" PDF. 
																					//SYBASE-6082 $$HEX11$$14043e043f043e043b043d0435043d04380435042000$$ENDHEX$$2. 2020-04-24 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.
				if Not (ll_sign_elec = 1 and (ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" and not lb_diadoc or ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" and lb_LK  &
					or ls_action = '$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$' and lb_LK)) then		
																					// SYBASE-17698  $$HEX35$$1e0442043f044004300432043a04300420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e0432042000320420001b041a0420002000$$ENDHEX$$ABogachenkov 20.08.2025  $$HEX8$$14043e0431043004320438043b042000$$ENDHEX$$'$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$'

					if right(ls_dst_path, 1) <> '\' then ls_path_2 = ls_dst_path + '\' else ls_path_2 = ls_dst_path
					
					ll_RC = FileCopy(ls_path_1, ls_path_2 + ls_file_name, true)
					
					if ll_RC = -1 then 
						ls_Status_Load = ls_Status_Load + "~r~n$$HEX19$$1e044804380431043a04300420004704420435043d0438044f0420004404300439043b043004$$ENDHEX$$: " + ls_path_1
						li_Ret = 1
					end if
					if ll_RC = -2 then 
						ls_Status_Load = ls_Status_Load + "~r~n$$HEX19$$1e044804380431043a0430042000370430043f0438044104380420004404300439043b043004$$ENDHEX$$: " + ls_path_2 + ls_file_name
						li_Ret = 1
					end if
					if ll_RC = 1 then 										// $$HEX35$$2404300439043b04200034043e043b04360435043b04200031044b0442044c04200041043a043e043f04380440043e04320430043d042000430441043f04350448043d043e04$$ENDHEX$$.
						if FileExists(ls_path_2 + ls_file_name) then	//$$HEX42$$1f0440043e043204350440044f0435043c0420003d0430043b04380447043804350420004404300439043b0430042000320420003f0430043f043a04350420003d04300437043d043004470435043d0438044f04$$ENDHEX$$, $$HEX16$$3d0430042000320441044f043a0438043904200041043b044304470430043904$$ENDHEX$$.
							ls_send_state = 'S'
							if lb_diadoc then 
								ls_state_new = 'S'							//$$HEX18$$1f043804480435043c042000410442043004420443044104200030043a04420430042000$$ENDHEX$$"$$HEX16$$1e0442043f044004300432043b0435043d0420003d04300420002d0426041f04$$ENDHEX$$"
							end if 											//	lb_diadoc 
																				//$$HEX29$$2304340430043b0438043c0420004404300439043b0420003e044204470451044204300420003204200044043e0440043c043004420435042000$$ENDHEX$$Excel.
							FileDelete(lnv_golden.is_file_Full_Name)
							if ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" then 
								FileDelete(ls_path_1)						//$$HEX32$$2304340430043b044f0435043c0420003804410445043e0434043d044b04390420004404300439043b0420003204200044043e0440043c043004420435042000$$ENDHEX$$PDF
							end if
						else
							ls_Status_Load = ls_Status_Load + "~r~n$$HEX6$$1e044804380431043a043004$$ENDHEX$$!: $$HEX6$$4404300439043b0430042000$$ENDHEX$$'" + ls_file_name + "' $$HEX25$$3d04350442042000320420003a043004420430043b043e043304350420003d04300437043d043004470435043d0438044f04$$ENDHEX$$:" + ls_dst_path
							li_Ret = 1
						end if
					end if
				end if
				if li_Ret > 0 then goto Next_Step							//$$HEX24$$1f044004380420003e044804380431043a04300445042000320420003f0435044004350441044b043b043a0435042000$$ENDHEX$$PDF
			END IF																// ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" or ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" 
			
Next_Step:
																					//$$HEX14$$170430043a0440043e0435043c0420003a043d043804330443042000$$ENDHEX$$Excel. $$HEX56$$1f0440043e043104430435043c0420004d0442043e0420004104340435043b04300442044c0420003f044004380420003b044e0431043e043c04200040043504370443043b044c04420430044204350420004004300431043e0442044b042000440443043d043a044604380438042000$$ENDHEX$$uf_print.
																					//$$HEX37$$14043e044004300431043e0442043a043004200032044104350445042000440443043d043a0446043804390420003f043504470430044204380420003d0430042000420435043c044304$$ENDHEX$$: $$HEX21$$170430043f0438044104300442044c04200038043c044f0420004404300439043b043004200032042000$$ENDHEX$$lnv_golden $$HEX23$$38042000430431044004300442044c042000370430043a0440044b0442043804350420003a043d04380433043804$$ENDHEX$$. 
		If isvalid(lnv_golden) Then
			if isValid(lnv_golden.inv_oleobject) then 
				ll_RC = lnv_golden.inv_oleobject.WorkBooks.Count	//$$HEX22$$2704380441043b043e0420003e0442043a0440044b0442044b04450420003a043d0438043304200032042000$$ENDHEX$$Excel ($$HEX16$$14043e043b0436043d043004200031044b0442044c0420003e0434043d043004$$ENDHEX$$!)
				if ll_RC > 0 then
					lnv_golden.inv_oleobject.WorkBooks(1).Close(FALSE)
																					//lnv_golden.inv_oleobject.ActiveWorkbook.Close(FALSE)
				end if
			end if
			lnv_golden.uf_set_state_send( false,false)
		End If		
			
																					//$$HEX35$$12043e043f0440043e0441043e04320420003f044004380420003e0431044004300431043e0442043a04350420003d043504200032043e0437043d0438043a0430043b043e04$$ENDHEX$$.
			if li_ret = 0 and (ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" or ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel"  &
			  or ls_action = "$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$" and ll_sign_elec = 1) then
																					// SYBASE-17698  $$HEX35$$1e0442043f044004300432043a04300420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e0432042000320420001b041a0420002000$$ENDHEX$$ABogachenkov 20.08.2025 $$HEX25$$17043404350441044c0420003e043104400430043104300442044b043204300435043c04200042043e043b044c043a043e04$$ENDHEX$$
																					// $$HEX11$$4d043b0435043a04420440043e043d043d044b043504$$ENDHEX$$, $$HEX52$$3e0431044004300431043e0442043a0430042000310443043c04300436043d044b04450420004004350430043b04380437043e04320430043d043004200032044b0448043504200032042000400430043c043a043004450420003704300434043004470438042000$$ENDHEX$$SYBASE-17401
																					
																					//$$HEX36$$170430043f043804480435043c042000340430043d043d044b04350420003e043f0435044004300446043804380420003f043e0420003e0442044704510442044304200032042000$$ENDHEX$$DW
				if ll_sign_elec = 1 then										//$$HEX14$$14043b044f04200030043a0442043004200032043804340430042000$$ENDHEX$$"$$HEX11$$2d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$"
					l_status = dw_list.GetItemStatus(ll_row, 0, Primary!)
					ll_ed_sign = dw_list.ModifiedCount()
																					//$$HEX24$$1c0435043d044f0435043c04200041044204300442044304410420003e044204470451044204300420003d0430042000$$ENDHEX$$"$$HEX16$$1e0442043f044004300432043b0435043d0420003d04300420002d0426041f04$$ENDHEX$$" ID = 7 rep_state_code = 'S'
					dw_list.SetItem(ll_row, "rep_state", ls_state_new)
																					//dw_list.SetItem(ll_row, "send_path", ls_dst_path + "\" +  ls_subfolder)
																					//SYBASE-6082 $$HEX11$$14043e043f043e043b043d0435043d04380435042000$$ENDHEX$$2. 2020-04-24 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.
																					//dw_list.SetItem(ll_row, "send_path", ls_dst_path_eds)
																					// $$HEX24$$12043c043504410442043e0420003f0443044204380420003f043804480435043c042000440440043004370443042000$$ENDHEX$$
					dw_list.SetItem(ll_row, "send_path", "$$HEX32$$1e0442043f044004300432043b0435043d0420003d04300420002d043b0435043a04420440043e043d043d0443044e0420003f043e0434043f04380441044c04$$ENDHEX$$.")
					
																					//$$HEX8$$1a043e043b043e043d043a0443042000$$ENDHEX$$"Cdp filial id" $$HEX2$$32042000$$ENDHEX$$dw_list $$HEX18$$3f0435044004350438043c0435043d043e0432044b043204300435043c04200032042000$$ENDHEX$$"$$HEX20$$140430044204300420003e0442043f044004300432043a04380420003d04300420002d0426041f04$$ENDHEX$$" 
																					//$$HEX23$$38042000370430043f04380441044b043204300435043c042000320420003d043504350420003404300442044304$$ENDHEX$$, $$HEX62$$3a043e04330434043004200030043a04420420003a0430043a04200031044b0420003e0442043f0440043004320438043b04380420003d04300420003f043e0434043f04380441044c04200034043b044f042000320438043704430430043b044c043d043e0433043e04200032043e043d04420440043e043b044f04$$ENDHEX$$.. 
																					//$$HEX71$$1d0430042000410430043c043e043c042000340435043b043504200041043504390447043004410420003c044b04200042043e043b044c043a043e0420003f043e043b043e04360438043b04380420004404300439043b04200030043a04420430042000320420003a043004420430043b043e04330420003d04300420003e0442043f044004300432043a044304$$ENDHEX$$. 
																					//$$HEX16$$210430043c04300420003e0442043f044004300432043a043004200032042000$$ENDHEX$$ESB $$HEX16$$3f0440043e04380437043e04390434045104420420003f043e04370436043504$$ENDHEX$$, 
																					//$$HEX81$$3f043e0441043b04350420003e043a043e043d04470430043d0438044f042000460438043a043b04300420003e0431044004300431043e0442043a0438042000320441043504450420003e0442044704510442043e043204200034043e043b0436043d04300420003f0440043e043904420438042000370430043f04380441044c042000380437043c0435043d0435043d0438043904200032042000110414042000$$ENDHEX$$(update),
																					//$$HEX27$$3f044004380420004d0442043e043c04200041044004300431043e044204300435044204200042044004380433043304350440042000$$ENDHEX$$tu_ais_report $$HEX31$$38042000340430043d043d044b04350420003f043e0420003e0442043f044004300432043b044f0435043c043e043c044304200030043a04420443042000$$ENDHEX$$
																					//$$HEX25$$310443043404430442042000370430043f043804410430043d044b042000320420004204300431043b043804460443042000$$ENDHEX$$ais_report_ecp_request. $$HEX27$$150441043b0438042000370430043f04380441044c0420003f0440043e0439043404510442042000430441043f04350448043d043e04$$ENDHEX$$, 
																					//$$HEX13$$42043e042000320420003a043e043b043e043d043a0443042000$$ENDHEX$$"Cdp filial id" $$HEX20$$320420004204300431043b04380446044b0420003e0442044704350442043e04320420003c044b04$$ENDHEX$$, $$HEX41$$3d0430043a043e043d04350446042000370430043f043804480435043c042000340430044204430420003e0442043f044004300432043a043804200010043a044204300420003d04300420002d0426041f04$$ENDHEX$$. 
																					//$$HEX20$$140430043b043504350420003f043e0420004004300441043f043804410430043d0438044e042000$$ENDHEX$$($$HEX7$$3a043004360434044b0435042000$$ENDHEX$$5 $$HEX5$$3c0438043d0443044204$$ENDHEX$$) $$HEX29$$48043504340443043b043504400420003f0440043e0447043804420430043504420420004d04420443042000370430043f04380441044c042000$$ENDHEX$$
																					//$$HEX18$$380420003e0442043f04400430043204380442042000340430043d043d044b0435042000$$ENDHEX$$($$HEX11$$380420004404300439043b04200030043a0442043004$$ENDHEX$$) $$HEX2$$32042000$$ENDHEX$$ESB $$HEX20$$47043504400435043704200032044b04370432043e04320420004104350440043204380441043004$$ENDHEX$$, $$HEX47$$32043e044204200042043e043b044c043a043e04200042043e04330434043004200030043a04420420003104430434043504420420003e0442043f044004300432043b0435043d0420003d04300420003f043e0434043f04380441044c04$$ENDHEX$$,
																					//$$HEX12$$3504410442043504410441044204320435043d043d043e04$$ENDHEX$$, $$HEX54$$3f044004380420003f043e043b043e0436043804420435043b044c043d043e043c04200040043504370443043b044c044204300442043504200032044b043f043e043b043d0435043d0438044f04200032044b0437043e043204300420004104350440043204380441043004$$ENDHEX$$. 
					ls_send_to_EDS = String(Today(), "yyyy-mm-dd hh:mm:ss")
					dw_list.SetItem(ll_row, "cdp_filial_id", ls_send_to_EDS)
																					// $$HEX5$$1f043e043b0435042000$$ENDHEX$$"cdp_filial_id" $$HEX18$$3d04350420003e0431043d043e0432043b044f043504420441044f042000380437042000$$ENDHEX$$DW, $$HEX33$$3e0431043d043e0432043b0435043d043804350420003f0440043e043804410445043e04340438044204200032042000420440043804330433043504400435042000$$ENDHEX$$tu_ais_report 
																					//$$HEX50$$3f0440043804200041043c0435043d04350420004104420430044204430441043004200010043a04420430042000410420001d043e0432044b04390420003d04300420001e0442043f044004300432043b0435043d0420003d04300420002d0426041f04$$ENDHEX$$.
																					//l_status = dw_list.GetItemStatus(ll_row, 0, Primary!)
																					//ll_ed_sign = dw_list.ModifiedCount()
				else
																					//if ll_sign_elec = 0 then		//$$HEX14$$14043b044f04200030043a0442043004200032043804340430042000$$ENDHEX$$"$$HEX8$$110443043c04300436043d044b043904$$ENDHEX$$"
																					//$$HEX23$$41044204300442044304410420003e044204470451044204300420003d04350420003c0435043d044f0435043c04$$ENDHEX$$, $$HEX16$$3f044304410442044c0420003e044104420430043d043504420441044f042000$$ENDHEX$$"$$HEX5$$1d043e0432044b043904$$ENDHEX$$" //dw_list.SetItem(ll_row, "rep_state", ls_state)
																					//$$HEX33$$21043e044504400430043d0438043c0420003f04430442044c0420003e0442043f044004300432043a04380420004404300439043b043004200030043a0442043004$$ENDHEX$$
					dw_list.SetItem(ll_row, "send_path", ls_dst_path)
				end if
																					//$$HEX29$$1c0435043d044f0435043c04200041044204300442044304410420003e0442043f044004300432043a04380420003e0442044704510442043004$$ENDHEX$$
				dw_list.SetItem(ll_row, "send_state", ls_send_state)
																					//$$HEX27$$1f043804480435043c0420003f043e043b043d043e043504200038043c044f0420004404300439043b043004200030043a0442043004$$ENDHEX$$
				dw_list.SetItem(ll_row, "rep_full_name", ls_file_name)
																					//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
				dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)
				lb_update = True

																					// SYBASE-6544 $$HEX3$$100418042104$$ENDHEX$$. $$HEX3$$2d0426041f04$$ENDHEX$$. $$HEX11$$14043e043104300432043b0435043d04380435042000$$ENDHEX$$e-mail $$HEX35$$3004330435043d044204300420003f044004380420003e0442043f044004300432043a043504200030043a044204300420003d04300420003f043e0434043f04380441044c04$$ENDHEX$$.
																					//$$HEX67$$200430043d043504350420003c044b0420003204320435043b04380420003d043e0432044b04350420003a043e0434044b04200040043504370443043b044c044204300442043004200034043e043f043e043b043d043804420435043b044c043d043e0433043e0420003a043e043d04420440043e043b044f04200030043a0442043e043204$$ENDHEX$$:
																					//li_ret = 4 - $$HEX20$$40043504370443043b044c0442043004420420003f0440043e043204350440043a04380420002000$$ENDHEX$$email $$HEX9$$38043b043804200021041d0418041b042104$$ENDHEX$$.
																					//li_ret = 5 - $$HEX41$$40043504370443043b044c0442043004420420003f0440043e043204350440043a0438042000410442043004420443044104300420004d043a0441043f043e044004420430042000320420001e0421042104$$ENDHEX$$
																					//$$HEX50$$1f0440043804200032043e0437043d0438043a043d043e04320435043d04380438042000420430043a043804450420003e044804380431043e043a04200030043a0442044b0420003d043004200044043e0440043c043804400443044e04420441044f04$$ENDHEX$$,
																					//$$HEX71$$3d043e0420003f043e0420004d04420438043c0420003a043e04340430043c0420003d04300434043e042000340435043b04300442044c04200041043f0435044604380430043b044c043d044b04350420003e043f04350440043004460438043804200034043b044f0420002d043b0435043a04420440043e043d043d044b044504200030043a0442043e043204$$ENDHEX$$.	
				
			elseif (li_ret = 4 or li_ret = 5) and ll_sign_elec = 1 and (ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" or ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel"  &
				 or ls_action = '$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$') then	// SYBASE-17698  $$HEX35$$1e0442043f044004300432043a04300420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e0432042000320420001b041a0420002000$$ENDHEX$$ABogachenkov 20.08.2025	
																					//$$HEX10$$120420003a043e043b043e043d043a0443042000$$ENDHEX$$"$$HEX15$$1f04430442044c04200041043e044504400430043d0435043d0438044f04$$ENDHEX$$" (send_path ) $$HEX12$$38042000320420003a043e043b043e043d043a0443042000$$ENDHEX$$"$$HEX33$$18043d0444043e0440043c043004460438044f0420003f043e04200032044b043f043e043b043d0435043d0438044e04200034043504390441044204320438044f04$$ENDHEX$$" $$HEX16$$440438043a04410438044004430435043c0420003e044804380431043a044304$$ENDHEX$$. 
				dw_list.SetItem(ll_row, "send_path", ls_Status_Load)
				dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)
				
																					//$$HEX30$$150441043b043804200031044b043b04300420003e044804380431043a04300420003f044004380420003f0440043e043204350440043a0430042000$$ENDHEX$$email $$HEX9$$38043b043804200021041d0418041b042104$$ENDHEX$$
				if li_ret = 4 then	
																					//$$HEX3$$10043a044204$$ENDHEX$$-$$HEX25$$3e04420447043504420420003f0435044004350432043e04340438043c042000320420004104420430044204430441042000$$ENDHEX$$"$$HEX10$$1f0440043e0431043b0435043c043d044b043904$$ENDHEX$$". ($$HEX24$$1c0435043d044f0435043c04200041044204300442044304410420003e044204470451044204300420003d0430042000$$ENDHEX$$"$$HEX10$$1f0440043e0431043b0435043c043d044b043904$$ENDHEX$$" ID = 6 rep_state_code = 'X')
					ls_state_new = 'X'
					dw_list.SetItem(ll_row, "rep_state", ls_state_new)
				end if
																					//$$HEX46$$150441043b04380420003f0440043e043204350440043a0430042000410442043004420443044104300420004d043a0441043f043e044004420430042000320420001e042104210420003d04350420003f0440043e0448043b043004$$ENDHEX$$, $$HEX21$$410442043004420443044104200030043a044204300420003d04350420003c0435043d044f0435043c04$$ENDHEX$$.
																					//$$HEX20$$1d043e0432043e043504200037043d043004470435043d043804350420003f043e043b044f042000$$ENDHEX$$"export_status" $$HEX2$$32042000$$ENDHEX$$dw_list $$HEX38$$31044b043b043e04200043044104420430043d043e0432043b0435043d043e042000400430043d04350435042000320420003a043e043404350420003f0440043e043204350440043a043804$$ENDHEX$$.
																					//dw_list.SetItem(ll_row, "export_status", 0)
																					
																					//$$HEX42$$1204370432043e04340438043c04200044043b0430043304200034043b044f0420003e0431043d043e0432043b0435043d0438044f042000340430043d043d044b04450420003f043e04200030043a0442044304$$ENDHEX$$.
				lb_update = True

																					//$$HEX11$$1204350440043d0451043c04200034043b044f042000$$ENDHEX$$li_ret $$HEX27$$3e0431044b0447043d043e043504200037043d043004470435043d0438043504200034043b044f0420003e044804380431043a043804$$ENDHEX$$. 
				li_ret = 1
				
			elseif li_ret = 0 and (ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' or ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$') then
																					// SYBASE-14808 $$HEX60$$1e0442043f044004300432043a04300420003804200041043e044504400430043d0435043d04380435042000320420003f0430043f043a04430420003e0442044704350442043e04320420003f043e04200048044204300442043d044b043c0420003f0440043e04340430043204460430043c0420002000$$ENDHEX$$ABogachenkov 13.11.2024
																					// send_state - $$HEX16$$2104420430044204430441044b0420003e0442043f044004300432043a043804$$ENDHEX$$: 'P' $$HEX31$$3e0442043f044004300432043b0435043d0420003f044004350434043204300440043804420435043b044c043d044b04390420003e044204470435044204$$ENDHEX$$, 'F' - $$HEX18$$3e0442043f044004300432043b0435043d042000380442043e0433043e0432044b043904$$ENDHEX$$
																					// rep_full_name - $$HEX9$$38043c044f0420004404300439043b043004$$ENDHEX$$, 
																					// send_path - $$HEX15$$3f04430442044c04200041043e044504400430043d0435043d0438044f04$$ENDHEX$$
																					// cdp_filial_id varchar(32) - $$HEX41$$380441043f043e043b044c04370443043504420441044f04200034043b044f04200041043e044504400430043d0435043d0438044f0420003404300442044b0420003e0442043f044004300432043a043804$$ENDHEX$$:
																					//		DATE_RESULT - $$HEX37$$140430044204300420003f044004350434043e0441044204300432043b0435043d0438044f042000380442043e0433043e0432043e0433043e0420003e04420447043504420430042000$$ENDHEX$$($$HEX7$$3f043504400432044b0435042000$$ENDHEX$$10 $$HEX8$$410438043c0432043e043b043e043204$$ENDHEX$$),
																					//		DATE_AGREED $$HEX2$$38042000$$ENDHEX$$TIME_AGREED  - $$HEX41$$14043004420430042000380420003204400435043c044f0420003f044004350434043e0441044204300432043b0435043d0438044f04200041043e0433043b04300441043e04320430043d0438044f042000$$ENDHEX$$(_A + $$HEX5$$34043004420430042000$$ENDHEX$$+ $$HEX6$$3204400435043c044f042000$$ENDHEX$$= 2 + 17 )
				
				dw_list.object.send_state[ll_row] = ls_send_state
				dw_list.object.rep_full_name[ll_row] = ls_file_name
				dw_list.object.send_path[ll_row] = ls_dst_path
																					// $$HEX14$$340430044204300420003e0442043f044004300432043a0438042000$$ENDHEX$$ls_date4mail
				if ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' then
					ls_text = ls_date4mail
				else
																					// $$HEX14$$37043d043004470435043d043804350420003f043e043b044f042000$$ENDHEX$$cdp_filial_id $$HEX23$$3c043e043604350442042000380437043c0435043d04380442044c0441044f042000340432043004360434044b04$$ENDHEX$$: $$HEX52$$350441043b04380420003f043e0441043b04350420003e0442043f044004300432043a04380420003f044004350434043204300440043804420435043b044c043d043e0433043e0420004104400430043704430420003e0442043f04400430043204380442044c04$$ENDHEX$$
																					// $$HEX15$$380442043e0433043e0432044b04390420003e0442044704350442042000$$ENDHEX$$($$HEX29$$4004350430043b044c043d043e042000420430043a043e0433043e04200031044b0442044c0420003d043504200034043e043b0436043d043e04$$ENDHEX$$, $$HEX23$$42043e043b044c043a043e0420003f044004380420004204350441044204380440043e04320430043d0438043804$$ENDHEX$$!). $$HEX26$$120420004d0442043e043c04200041043b04430447043004350420003f044004380420003e0442043f044004300432043a043504$$ENDHEX$$
																					// $$HEX27$$380442043e0433043e0432043e0433043e04200032043e0437043d0438043a043d043504420420003e044804380431043a0430042000$$ENDHEX$$($$HEX62$$4404300439043b0420003f043e04470442043e0432043e0433043e04200032043b043e04360435043d0438044f04200031043b043e043a043804400443043504420441044f0420003f043e04470442043e0432044b043c0420003a043b04380435043d0442043e043c0420003d04300420003a0430043a043e043504$$ENDHEX$$-$$HEX9$$42043e0420003204400435043c044f042000$$ENDHEX$$- $$HEX3$$34043e042000$$ENDHEX$$2-$$HEX3$$450420004704$$ENDHEX$$.),
																					// $$HEX16$$3804200037043d043004470435043d043804350420003f043e043b044f042000$$ENDHEX$$cdp_filial_id $$HEX31$$4104310440043e0441043804420441044f0420003a0420003804410445043e0434043d043e043c044304200037043d043004470435043d0438044e042000$$ENDHEX$$''. $$HEX12$$1204200040043504370443043b044c044204300442043504$$ENDHEX$$, $$HEX32$$3f043e0441043b043504200043043404300447043d043e04390420003e0442043f044004300432043a0438042000380442043e0433043e0432043e0433043e04$$ENDHEX$$
																					// $$HEX7$$3f04380441044c043c0430042000$$ENDHEX$$($$HEX28$$350441043b04380420003d043504200031044304340435043c042000370430043a0440044b043204300442044c0420003e043a043d043e04$$ENDHEX$$) $$HEX48$$3204200011041404200041043e044504400430043d043804420441044f04200042043e043b044c043a043e04200034043004420430042000380420003204400435043c044f042000380437042000380442043e0433043e0432043e0433043e04$$ENDHEX$$.
																					// select cdp_filial_id into :ls_text from ais_report where rep_id = :ll_rep_id  ; 
					
					ls_text = trim (nvl (dw_list.object.cdp_filial_id[ll_row], ''))
					if ls_text = '' or left (ls_text +'__', 2) = '_A' then
						ls_text = '_A'+ ls_date4mail
					else
						ls_text = left (ls_text + space(10), 10) + '_A'+ ls_date4mail
					end if
				end if
				dw_list.object.cdp_filial_id[ll_row] = ls_text
				ls_date_in_letter = ls_text
																					//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
				dw_list.object.oper_info[ll_row] = ls_Status_Load
				
				lb_update = True
				
			elseif li_ret = 9 and (ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' or ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$') then
																				// SYBASE-15840 $$HEX60$$1e0442043f044004300432043a04300420003e0434043d043e0433043e0420003f04380441044c043c0430042000410420003d04350441043a043e043b044c043a0438043c04380420003e04420447043504420430043c04380420003f043e0420003f0440043e04340430043204460430043c0420002000$$ENDHEX$$ABogachenkov 27.12.2024
																				// $$HEX17$$1e0442044704350442042000410444043e0440043c04380440043e04320430043d04$$ENDHEX$$, $$HEX27$$340430043d043d044b04350420003f043e0420003d0435043c04430420003204200041044204400443043a0442044304400435042000$$ENDHEX$$str_one_email. $$HEX9$$140430043d043d044b043504200032042000$$ENDHEX$$dw $$HEX39$$3e0431043d043e04320438043c0420003f043e0441043b04350420003e0442043f044004300432043a04380420003f04380441044c043c043004200041043e0420003204410435043c0438042000$$ENDHEX$$
																				// $$HEX8$$3e04420447043504420430043c043804$$ENDHEX$$
				
				lb_update = false
				goto _end_choose

			else 
																			//$$HEX12$$14043b044f0420003e043f04350440043004460438043904$$ENDHEX$$: if ls_action = "$$HEX21$$12044b0432043e04340420003e0442044704350442043e0432042000320420004404300439043b044b04$$ENDHEX$$" or ls_action = "$$HEX15$$1f043504470430044204300442044c0420003e0442044704350442044b04$$ENDHEX$$" then,
																			//$$HEX12$$38043b0438042000350441043b0438042000470442043e04$$ENDHEX$$-$$HEX16$$42043e0420003f043e0448043b043e0420003d0435042000420430043a042000$$ENDHEX$$(li_ret <> 0), $$HEX4$$34043b044f042000$$ENDHEX$$(ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF" or ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel"),
																			//$$HEX25$$3d043e0420003c044b0420003f0440043e0434043e043b043604300435043c04200040043004370433043e0432043e044004$$ENDHEX$$, $$HEX7$$3f043e043b044f04200032042000$$ENDHEX$$DW $$HEX10$$3d0435042000420440043e043304300435043c04$$ENDHEX$$, $$HEX6$$3a0440043e043c0435042000$$ENDHEX$$"oper_info".
				dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)	//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
																			//$$HEX12$$18042000340435043b04300435043c042000320438043404$$ENDHEX$$, $$HEX31$$470442043e0420003d0438044704350433043e042000320420004104420440043e043a04350420003d04350420003c0435043d044f043b043e0441044c04$$ENDHEX$$.
																			//dwcontrol.SetItemStatus ( long row, integer column,     dwbuffer dwbuffer, dwitemstatus status )
				dw_list.SetItemStatus( ll_row, 0, Primary!, NotModified! )				
				lb_update = False
			end if
			
			l_status = dw_list.GetItemStatus(ll_row, 0, Primary!)
			ll_ed_sign = dw_list.ModifiedCount()
			
																					///////////////////////////////////////////////
																					//SYBASE-6796 $$HEX3$$2d0426041f04$$ENDHEX$$. $$HEX30$$1e044804380431043a04380420003804200030043b0433043e044004380442043c0420003804450420003e0431044004300431043e0442043a043804$$ENDHEX$$. 2020-07-02 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.
																					//Update $$HEX27$$3d04300434043e042000340435043b04300442044c0420003f043e0420003a043004360434043e043c044304200030043a0442044304$$ENDHEX$$, $$HEX20$$300420003d04350420003f043e0420003204410435043c044304200041043f04380441043a044304$$ENDHEX$$. 
																					//$$HEX39$$18043d0430044704350420003e044804380431043a04300420003204200042044004380433043304350440043504200034043b044f0420003e0434043d043e0433043e04200030043a0442043004$$ENDHEX$$, $$HEX36$$3e0442043a0430044204380442042000380437043c0435043d0435043d0438044f04200034043b044f042000320441043504450420003e044104420430043b044c043d044b044504$$ENDHEX$$!
			SetNull(ldt_now)													// SYBASE-15331 $$HEX23$$12044b0433044004430437043a043004200030043a0442043e04320420003204200014043804300434043e043a04$$ENDHEX$$; $$HEX13$$3f0443044104420430044f0420003c04350442043a0430042000$$ENDHEX$$- $$HEX26$$3d0435044204200041043e044504400430043d0435043d0438044f042000320420004204300431043b0438044604300445042000$$ENDHEX$$ais_diadoc_report_ecp_request(_file) $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 17-02-2025
			if lb_update then
																					// SYBASE-15331 $$HEX23$$12044b0433044004430437043a043004200030043a0442043e04320420003204200014043804300434043e043a04$$ENDHEX$$; $$HEX35$$3c04350442043a04300420003d043004470430043b043004200041043e044504400430043d0435043d0438044f042000320420004204300431043b0438044604300445042000$$ENDHEX$$ais_diadoc_report_ecp_request(_file) $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 17-02-2025
																					//				if lb_diadoc and (ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF' or ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel') then
					select GETDATE() into :ldt_now from (select 1 as a) T using sqlca;
																					//				end if	// lb_diadoc and (ls_action = ...
																					//if 1 <> dw_list.event pfc_update(true, false) then
																					//$$HEX7$$1c0435043d044f0435043c042000$$ENDHEX$$pfc_update $$HEX11$$3d04300420003f0440043e04410442043e0439042000$$ENDHEX$$update
																					//integer dwcontrol.Update ( { boolean accept {, boolean resetflag } } )
																					//if 1 <> dw_list.update(true, false) then
																					//$$HEX31$$1d04300434043e0420004104310440043e044104380442044c04200044043b04300433042000380437043c0435043d0435043d0438043904200032042000$$ENDHEX$$DW, $$HEX22$$3c044b0420004104420440043e043a044304200043043604350420003e0431043d043e04320438043b043804$$ENDHEX$$! $$HEX33$$1804200031043e043b044c044804350420003d0430043c0420003504510420003e0431043d043e0432043b044f0442044c0420003d04350420003d04300434043e04$$ENDHEX$$! 
				if 1 <> dw_list.update(true, true) then
					SetNull(ldt_now)											// SYBASE-15331 $$HEX23$$12044b0433044004430437043a043004200030043a0442043e04320420003204200014043804300434043e043a04$$ENDHEX$$; $$HEX13$$3f0443044104420430044f0420003c04350442043a0430042000$$ENDHEX$$- $$HEX26$$3d0435044204200041043e044504400430043d0435043d0438044f042000320420004204300431043b0438044604300445042000$$ENDHEX$$ais_diadoc_report_ecp_request(_file) $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 17-02-2025
																					//$$HEX23$$150441043b04380420003f0440043804200032044b0437043e043204350420003c04350442043e04340430042000$$ENDHEX$$update $$HEX17$$3f0440043e04380437043e0448043b04300420003e044804380431043a0430042000$$ENDHEX$$($$HEX26$$3d0430043f04400438043c04350440042000320420004004300431043e0442043504200042044004380433043304350440043004$$ENDHEX$$), $$HEX14$$3e0431044004300431043e044204300435043c042000350451042000$$ENDHEX$$
																					//$$HEX10$$3204200041043e0431044b044204380438042000$$ENDHEX$$dw_list.dberror
																					//ls_error = sqlca.sqlerrtext
					ls_error = is_dberror
					sqlca.of_rollback() 										//$$HEX21$$1c044b0420003c0435043d044f0435043c0420003e0434043d0443042000370430043f04380441044c04$$ENDHEX$$, $$HEX5$$350441043b0438042000$$ENDHEX$$update $$HEX9$$3d04350420003f0440043e04480435043b04$$ENDHEX$$, $$HEX20$$42043e0420003e0442043a04300442044b043204300442044c0420003d0435044704350433043e04$$ENDHEX$$! $$HEX16$$1504410442044c04200035044904350420004204400438043304330435044004$$ENDHEX$$!!!
																					//$$HEX23$$170430043f043804480435043c042000420435043a044104420420003e044804380431043a043804200032042000$$ENDHEX$$DW,
					ls_Status_Load = ls_Status_Load + "~r~n" + Left(ls_error, 1024)
					dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)	//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
																					//$$HEX39$$3204350440043d0451043c04200041044204300440044b043504200037043d043004470435043d0438044f042000380437043c0435043d0451043d043d044b043c0420003f043e043b044f043c04$$ENDHEX$$
																					//dw_list.SetItem(ll_row, "rep_state", dw_list.GetItemString(ll_row, "rep_state", Primary!, True))
					dw_list.SetItem(ll_row, "rep_state", dw_list.GetItemString(ll_row, "rep_state", Primary!, True))
					dw_list.SetItem(ll_row, "send_path", dw_list.GetItemString(ll_row, "send_path", Primary!, True))
					dw_list.SetItem(ll_row, "send_state", dw_list.GetItemString(ll_row, "send_state", Primary!, True))
					dw_list.SetItem(ll_row, "cdp_filial_id", dw_list.GetItemString(ll_row, "cdp_filial_id", Primary!, True))
					dw_list.SetItem(ll_row, "rep_full_name", dw_list.GetItemString(ll_row, "rep_full_name", Primary!, True))
					dw_list.SetItem(ll_row, "export_status", dw_list.GetItemNumber(ll_row, "export_status", Primary!, True))
																					//$$HEX13$$380420004104340435043b04300435043c042000320438043404$$ENDHEX$$, $$HEX31$$470442043e0420003d0438044704350433043e042000320420004104420440043e043a04350420003d04350420003c0435043d044f043b043e0441044c04$$ENDHEX$$.
																					//dwcontrol.SetItemStatus ( long row, integer column,     dwbuffer dwbuffer, dwitemstatus status )
					dw_list.SetItemStatus( ll_row, 0, Primary!, NotModified! )				
				else
					sqlca.of_commit()
					
					if ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' or ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$' then
																					// SYBASE-14808 $$HEX60$$1e0442043f044004300432043a04300420003804200041043e044504400430043d0435043d04380435042000320420003f0430043f043a04430420003e0442044704350442043e04320420003f043e04200048044204300442043d044b043c0420003f0440043e04340430043204460430043c0420002000$$ENDHEX$$ABogachenkov 14.11.2024
																					// $$HEX24$$3e044204340435043b044c043d043e042000370430043d043504410435043c042000320420003f043e043b0435042000$$ENDHEX$$cdp_filial_id varchar(32) $$HEX54$$140430044204430420003f044004350434043e0441044204300432043b0435043d0438044f042000380442043e0433043e0432043e0433043e0420003e0442044704350442043004200038043b043804200034043004420443042000380420003204400435043c044f042000$$ENDHEX$$
																					// $$HEX27$$3f044004350434043e0441044204300432043b0435043d0438044f04200041043e0433043b04300441043e04320430043d0438044f04$$ENDHEX$$, $$HEX1$$4204$$ENDHEX$$.$$HEX1$$3a04$$ENDHEX$$. $$HEX30$$340430043d043d043e04350420003f043e043b04350420003d04350420003e0431043d043e0432043b044f043504420441044f042000380437042000$$ENDHEX$$DW, $$HEX20$$3004200042043e043b044c043a043e04200032042000420440043804330433043504400435042000$$ENDHEX$$tu_ais_report
						
						update ais_report set cdp_filial_id = :ls_date_in_letter where rep_id = :ll_rep_id  ;
						if sqlca.sqlcode <> 0 then
							ls_error = sqlca.sqlerrtext
							sqlca.of_rollback ()
																					// $$HEX35$$340430043d043d0430044f04200038043d0444043e0440043c043004460438044f042000320440043e043404350420003d0435043a04400438044204380447043d0430044f04$$ENDHEX$$, $$HEX35$$3f043e044d0442043e043c04430420003f0440043e04410442043e042000370430043f043804480435043c0420003e044804380431043a0443042000320420003b043e043304$$ENDHEX$$
							ls_Status_Load = Left (ls_Status_Load + " $$HEX6$$1e044804380431043a043004$$ENDHEX$$: " + ls_error, 1024)
							dw_list.object.oper_info[ll_row] = ls_Status_Load	
						else
							sqlca.of_commit ()
						end if
					end if															// ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' or ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$'
				end if																// 1 <> dw_list.update(true, true) 
				lb_retrieve = FALSE
				lb_update = False												//$$HEX22$$210431043e04410438043c04200044043b043004330420003e0431043d043e0432043b0435043d0438044f04$$ENDHEX$$, $$HEX16$$470442043e0431044b0420003d0435042000340435043b04300442044c042000$$ENDHEX$$update $$HEX21$$3f043e0441043b043504200032044b0445043e04340430042000380437042000460438043a043b043004$$ENDHEX$$.
				l_status = dw_list.GetItemStatus(ll_row, 0, Primary!)
				ll_ed_sign = dw_list.ModifiedCount()
			end if																	// lb_update 
			
																					//$$HEX12$$10042000420435043f04350440044c042000470442043e04$$ENDHEX$$-$$HEX12$$42043e0420003d043e04320435043d044c043a043e043504$$ENDHEX$$. $$HEX18$$14043004320430043904420435042000370430043f043804480435043c04200032042000$$ENDHEX$$ais_report_ecp_response_log $$HEX20$$37043d043004470435043d043804350420003f043504400435043c0435043d043d043e0439042000$$ENDHEX$$ls_Status_Load
																					// SYBASE-15331 $$HEX23$$12044b0433044004430437043a043004200030043a0442043e04320420003204200014043804300434043e043a04$$ENDHEX$$; $$HEX21$$3b043e0433043304380440043e04320430043d0438043504200014043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 17-02-2025
																					//		If lb_diadoc and NOT IsNull(ldt_now) Then	
			If lb_diadoc and (ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF' or ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel' &
			  or ls_action = '$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$') Then		// SYBASE-17776  $$HEX39$$1e0442043f044004300432043a04300420003c043e044204380432043004460438043e043d043d044b044504200030043a0442043e04320420003204200014043804300434043e043a0420002000$$ENDHEX$$ABogachenkov 20.08.2025
				insert into dbo.ais_diadoc_report_ecp_response_log 
				(
					ais_package_id
					,rep_id
					,DOC_TYPE
					,register_datetime
					,status
					,errorMessage
					,errorSystem
					,cdpKey
					,errorCode
					,log_Message
					,id_response
					,status_new 
					,rep_state_new
				)
				select top 1 
					IsNull(rq.ais_package_id,0)
					,_rqf.rep_id
					,_rqf.DOC_TYPE
					,GETDATE() as register_datetime
					,IsNull(rq.status,1)
					,Left(:ls_Status_Load, 512)
					,'AIS ' + Left(:ls_action, 28)
					,suser_name()
					,0
					,substring(:ls_Status_Load, 513, 512)
					,NULL
					,NULL
					,:ls_state_new
		
				from ( select rep_id = CAST(:ll_rep_id as numeric(10,0)) , DOC_TYPE = 3 ) _rqf
				left join dbo.ais_diadoc_report_ecp_request_file rqf on rqf.rep_id = _rqf.rep_id and rqf.DOC_TYPE = _rqf.DOC_TYPE
				left join dbo.ais_diadoc_report_ecp_request rq on rq.ais_package_id = rqf.ais_package_id and rq.register_datetime >= :ldt_now 
				order by rq.ais_package_id asc, rqf.ais_package_id asc
				using sqlca;
				
			Else
				insert into ais_report_ecp_response_log (
					rep_id
					,register_datetime
					,status
					,errorMessage
					,errorSystem
					,cdpKey
					,errorCode
					,log_Message
					,id_response
					,status_new 
					,rep_state_new
				)
				values
				(
					:ll_rep_id
					,GetDate()
					,1
					,Left(:ls_Status_Load, 512)
					,'AIS ' + :ls_action
					,suser_name()
					,0
					,substring(:ls_Status_Load, 513, 512)
					,NULL
					,NULL
					,:ls_state_new
				)
				using sqlca;
			End If 																// lb_diadoc not IsNull(dt_now) 
			if sqlca.sqlcode <> 0 then
				ls_error = sqlca.sqlerrtext
				sqlca.of_rollback()
				MessageBox("$$HEX25$$1e044804380431043a043004200041043e044504400430043d0435043d0438044f042000370430043f0440043e0441043004$$ENDHEX$$", ls_error)
			else
				sqlca.of_commit()
			end if
			
			if li_ret = 5 or li_ret = 4 then li_ret = 1
			if li_ret = 0 then ll_Rows_OK = ll_Rows_OK + 1			//$$HEX25$$2104420440043e043a04300420003e0431044004300431043e04420430043d0430042000430441043f04350448043d043e04$$ENDHEX$$
			if li_ret = 1 then ll_Rows_bad = ll_Rows_bad + 1			//$$HEX27$$2104420440043e043a04300420003e0431044004300431043e04420430043d0430042000410420003e044804380431043a043e043904$$ENDHEX$$
			if li_ret = 2 then
				ll_Rows_bad = ll_Rows_bad + 1							//$$HEX27$$2104420440043e043a04300420003e0431044004300431043e04420430043d0430042000410420003e044804380431043a043e043904$$ENDHEX$$
																					// $$HEX18$$1f043e043b044c0437043e0432043004420435043b044c04200040043504480438043b04$$ENDHEX$$, $$HEX29$$470442043e0420003d04300434043e0420003f04400435043a04400430044204380442044c0420003e0431044004300431043e0442043a044304$$ENDHEX$$, $$HEX23$$3f043e04410435043c044304200032044b0445043e04340438043c042000380437042000460438043a043b043004$$ENDHEX$$.
				EXIT
			end if

																					///////////////////////////////////////////////
			
		CASE "$$HEX16$$12044b04320435044004380442044c0420004104420430044204430441042000$$ENDHEX$$~"$$HEX7$$1e043f043b043004470435043d04$$ENDHEX$$~" " 
			
																					//rep_state_code	rep_state_name
																					//N	$$HEX5$$1d043e0432044b043904$$ENDHEX$$
																					//A	$$HEX11$$1f043e04340442043204350440043604340435043d04$$ENDHEX$$
																					//R	$$HEX8$$1a0420003e043f043b04300442043504$$ENDHEX$$
																					//P		$$HEX7$$1e043f043b043004470435043d04$$ENDHEX$$
																					//Q	$$HEX16$$1e043f043b043004470435043d0420004704300441044204380447043d043e04$$ENDHEX$$
																					//X	$$HEX10$$1f0440043e0431043b0435043c043d044b043904$$ENDHEX$$
																					//S	$$HEX16$$1e0442043f044004300432043b0435043d0420003d04300420002d0426041f04$$ENDHEX$$
																					//Z		$$HEX13$$20043004410444043e0440043c04380440043e04320430043d04$$ENDHEX$$
																					// $$HEX27$$1e044204470435044204200034043e043b04360435043d04200031044b0442044c042000320420004104420430044204430441043504$$ENDHEX$$: A	$$HEX11$$1f043e04340442043204350440043604340435043d04$$ENDHEX$$; R	$$HEX8$$1a0420003e043f043b04300442043504$$ENDHEX$$; Q 	$$HEX16$$1e043f043b043004470435043d0420004704300441044204380447043d043e04$$ENDHEX$$
																						
																					//if nvl(ls_state, 'N') = 'N'  or nvl(ls_state, 'N') = 'E'  or nvl(ls_state, 'N') = 'S' then
			if ls_state = 'N' or ls_state = 'S' or ls_state = 'X' or ls_state = 'Z' then
				if MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$: $$HEX16$$12044b04320435044004380442044c0420004104420430044204430441042000$$ENDHEX$$~"$$HEX7$$1e043f043b043004470435043d04$$ENDHEX$$~"", ls_name + "~r$$HEX53$$220435043a044304490438043904200041044204300442044304410420003e044204470435044204300420003d04350420003f043e04370432043e043b044f0435044204200032044b043f043e043b043d04380442044c0420003e043f04350440043004460438044e04$$ENDHEX$$.~r" + & 
								"$$HEX37$$1e044204470451044204200034043e043b04360435043d04200031044b0442044c04200041043d043004470430043b04300420001f043e04340442043204350440043604340451043d04$$ENDHEX$$!~r~r" + &
								"$$HEX35$$1f0440043e0434043e043b043604380442044c0420003e0431044004300431043e0442043a044304200041043f04380441043a04300420003e0442044704510442043e043204$$ENDHEX$$?", Question!, YesNo!) <> 1 then EXIT
				ll_row = dw_list.GetSelectedRow(ll_row)
				CONTINUE
			end if
			
																					//SYBASE-1500 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 02.04.2013 $$HEX42$$1e043f0440043504340435043b0438043c042000410443043c043c04430420003e044204470435044204300420003f043e042000370430043f04380441044f043c04200041042000420438043f043e043c042000$$ENDHEX$$"$$HEX10$$1d0430044704380441043b0435043d0438043504$$ENDHEX$$"
			ld_rep_sum = 0
			SELECT sum(upd_com_sum) INTO :ld_rep_sum
			FROM ais_commission 
			where rep_id = :ll_rep_id  and IsNull(sale_accept, 0) <> 3
			USING sqlca;

																				// $$HEX30$$1f043e043b0443044704300435043c042000420435043a0443044904380435042000340430043d043d044b04350420003e0442044704350442043004$$ENDHEX$$
			 SELECT edit_request_count = max(case when IsNull(r.state, 'E')  <> 'A' then 1 else 0 end),
						pay_request_count = max(case when IsNull(r.state, 'E')  = 'A' then 1 else 0 end)
			 INTO :li_edit_request_count, :li_pay_request_count
			 FROM ais_report rep left outer join ais_report_request rr on (rr.rep_id = rep.rep_id)
			 		 left outer join mis.dbo.mis_request r ON (r.req_id in (rep.req_id , rr.req_id) and r.req_id = IsNull (rr.req_id , rep.req_id) )
			 WHERE rep.rep_id = :ll_rep_id 
			 USING sqlca;

																			// $$HEX51$$1f0440043e043204350440044f0435043c04200034043e043f0443044104420438043c043e04410442044c04200037043004340430043d043d043e0433043e0420003f0435044004350445043e0434043004200041043e04410442043e044f043d0438043904$$ENDHEX$$
			
																			// $$HEX21$$12044b0441044204300432043b044f0435043c04200041043e04410442043e044f043d04380435042000$$ENDHEX$$"$$HEX7$$1e041f041b041004270415041d04$$ENDHEX$$"
			if nvl(li_edit_request_count, 0) = 0 and  nvl(li_pay_request_count, 1) = 1 and nvl(ld_rep_sum, 0) - nvl(dw_list.GEtItemDecimal(ll_row, "paym_sum"), 0) <= 0 then
				dw_list.SetItem(ll_row, "rep_state", "P")
				lb_update = TRUE
				
																			// $$HEX21$$12044b0441044204300432043b044f0435043c04200041043e04410442043e044f043d04380435042000$$ENDHEX$$"$$HEX16$$1e041f041b041004270415041d0420004704300441044204380447043d043e04$$ENDHEX$$"
			elseif nvl(li_pay_request_count, 1) = 1 and  nvl(ld_rep_sum, 0) - nvl(dw_list.GEtItemDecimal(ll_row, "paym_sum"), 0)  > 0 then
				dw_list.SetItem(ll_row, "rep_state", "Q")
				lb_update = TRUE
				
																			// $$HEX21$$12044b0441044204300432043b044f0435043c04200041043e04410442043e044f043d04380435042000$$ENDHEX$$"$$HEX11$$1f043e04340442043204350440043604340435043d04$$ENDHEX$$"
			elseif nvl(li_pay_request_count, 1) = 0 and (nvl(ls_state, 'N') <> 'A' or nvl(ls_state, 'N') <> 'S') then
				dw_list.SetItem(ll_row, "rep_state", "A")
				lb_update = TRUE
			
			end if
			
			select Count(*) into :li_cnt from mis.dbo.mis_request_error_audit where req_id = :ld_req_id and  error_status = 'A' and action = 'S';
			
			if lb_update and not(li_cnt > 0) Then
																					//04.04.2016 PolusVl Sybase-3334
				
				select m.order_number, m.cash_flow_code, req_date, p.paym_date
				into :ls_order_number, :ls_cash_flow_code, :ldt_req_date, :ldt_pay_date
				from mis.dbo.mis_request m
				left outer join mis.dbo.payment_detail pd on pd.req_id = m.req_id
				left outer join mis.dbo.payment p on pd.payment_id = p.payment_id
				where m.req_id = :ld_req_id;
				
				
				
				
																					//04.05.2016 PolusVl Sybase-3334
				If li_attach = 1 Then

					li_row_att = lds_attachment.InsertRow(0)
					lds_attachment.SetItem( li_row_att, "entity_id", ld_entity_id )
					lds_attachment.SetItem( li_row_att, "id_$$HEX7$$370430043f0440043e0441043004$$ENDHEX$$", ld_req_id )
					lds_attachment.SetItem( li_row_att, "$$HEX5$$3d043e043c0435044004$$ENDHEX$$_$$HEX7$$370430043f0440043e0441043004$$ENDHEX$$", ls_order_number )
					lds_attachment.SetItem( li_row_att, "$$HEX5$$3d043e043c0435044004$$ENDHEX$$_$$HEX4$$30043a0442043004$$ENDHEX$$_$$HEX10$$3f043e0441044004350434043d0438043a043004$$ENDHEX$$", ls_external_number )
					lds_attachment.SetItem( li_row_att, "$$HEX4$$3404300442043004$$ENDHEX$$_$$HEX7$$370430043f0440043e0441043004$$ENDHEX$$", string( date(ldt_req_date), "dd.mm.yyyy" ) )
					lds_attachment.SetItem( li_row_att, "$$HEX5$$410443043c043c043004$$ENDHEX$$_$$HEX7$$370430043f0440043e0441043004$$ENDHEX$$", string(ld_rep_sum) )
					lds_attachment.SetItem( li_row_att, "cash_flow_code", ls_cash_flow_code )
					lds_attachment.SetItem( li_row_att, "$$HEX4$$3a043b044e044704$$ENDHEX$$_$$HEX6$$370430043f04380441043804$$ENDHEX$$_cdp", ls_cdp )
					lds_attachment.SetItem( li_row_att, "$$HEX9$$3f043e0441044004350434043d0438043a04$$ENDHEX$$", ls_entity_name )
					lds_attachment.SetItem( li_row_att, "$$HEX4$$3404300442043004$$ENDHEX$$_$$HEX6$$3e043f043b04300442044b04$$ENDHEX$$",  string( date(ldt_pay_date), "dd.mm.yyyy" ) )
					lds_attachment.SetItem( li_row_att, "$$HEX6$$410442043004420443044104$$ENDHEX$$_$$HEX7$$370430043f0440043e0441043004$$ENDHEX$$", "$$HEX7$$3e043f043b043004470435043d04$$ENDHEX$$" )
					
				else	
				
					ls_mess = "ID $$HEX7$$370430043f0440043e0441043004$$ENDHEX$$: "+ string(ld_req_id)+ char(10) + & 
					"$$HEX9$$16212000370430043f0440043e0441043004$$ENDHEX$$: " + ls_order_number + char(10)+ &
					"$$HEX21$$1d043e043c0435044004200030043a044204300420003f043e0441044004350434043d0438043a043004$$ENDHEX$$: " + ls_external_number + char(10) + &
					"$$HEX12$$14043004420430042000370430043f0440043e0441043004$$ENDHEX$$: " + string( date(ldt_req_date), "dd.mm.yyyy" ) + char(10) + &
					"$$HEX13$$210443043c043c0430042000370430043f0440043e0441043004$$ENDHEX$$: " + string(ld_rep_sum) + char(10) + &
					"Cash Flow Code: " + ls_cash_flow_code + char(10) + &
					"$$HEX5$$1a043b044e0447042000$$ENDHEX$$CDP : " + ls_cdp + char(10) + &
					"$$HEX10$$1f043e0441044004350434043d0438043a042000$$ENDHEX$$: " + ls_entity_name + char(10) + &
					"$$HEX11$$140430044204300420003e043f043b04300442044b04$$ENDHEX$$: " + string( date(ldt_pay_date), "dd.mm.yyyy" ) + char(10) + &
					"$$HEX14$$2104420430044204430441042000370430043f0440043e0441043004$$ENDHEX$$: $$HEX8$$3e043f043b043004470435043d042000$$ENDHEX$$"
					
					uf_mail( ld_req_id, ld_entity_id, "$$HEX10$$1f043e043b04430447043004420435043b044c04$$ENDHEX$$: " + ls_name,  ls_mess, "P", ls_err )
					
				end if	
			end if	
			
		CASE "$$HEX23$$1f0440043e04320435044004380442044c0420004d043a0441043f043e04400442042000320420001e0421042104$$ENDHEX$$" 
			ll_export_status_cur = nvl(dw_list.GetItemDecimal(ll_row, "export_status"), 0) 	//$$HEX45$$220435043a044304490438043904200041044204300442044304410420004d043a0441043f043e044004420430042000320420001e0421042104200034043b044f0420004d0442043e0439042000370430043f04380441043804$$ENDHEX$$.
			//if nvl(dw_list.GetItemDecimal(ll_row, "export_status"), 0) <> 0 then
			if 1 = 1 then		//SYBASE-18928 $$HEX1$$3f04$$ENDHEX$$.3 $$HEX39$$1f0440043e043204350440043a04430420004d043a0441043f043e044004420430042000320420001e04210421042000340435043b04300435043c04200032044104350433043404300420002000$$ENDHEX$$2026-04-27 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.
				ll_export_read_status = 0									// $$HEX3$$3a043e043b04$$ENDHEX$$-$$HEX10$$32043e042000370430043f043804410435043904$$ENDHEX$$, $$HEX15$$3f0440043e0447043804420430043d043d044b04450420001e0421042104$$ENDHEX$$-$$HEX2$$3e043c04$$ENDHEX$$
				ll_export_ok_status = 0										// $$HEX3$$3a043e043b04$$ENDHEX$$0$$HEX10$$32043e042000370430043f043804410435043904$$ENDHEX$$, $$HEX30$$430441043f04350448043d043e0420004d043a0441043f043e0440044204380440043e04320430043d043d044b0445042000320420001e0421042104$$ENDHEX$$
				ll_export_error_status = 0									// $$HEX3$$3a043e043b04$$ENDHEX$$-$$HEX10$$32043e042000370430043f043804410435043904$$ENDHEX$$, $$HEX38$$32043e043704320440043004490435043d043d044b04450420003804370420001e04210421042000410420003e044804380431043a043e04390420004d043a0441043f043e04400442043004$$ENDHEX$$
				ll_export_status = 0											// $$HEX3$$3a043e043b04$$ENDHEX$$-$$HEX10$$32043e042000370430043f043804410435043904$$ENDHEX$$, $$HEX18$$3d04350420003f0440043e0447043804420430043d043d044b04450420001e0421042104$$ENDHEX$$
				
				select sum(case when oc.oss_read = 1 then 1 else 0 end) ,
						sum(case when oc.oss_read = 0 then 1 else 0 end) ,
						sum(case when IsNull(cb.state, 0) = 1 then 1 
									  when oc.com_state = 'O' and cb.info  like '%Computation status is %ANNULED%'	then 1
							else 0 end), 
						sum(case when IsNull(cb.state, 0) <= 1  then 0
                                                   when oc.com_state = 'O' and cb.info  like '%Computation status is %ANNULED%'	then 0 
									   else 1 end) 
						into :ll_export_read_status, :ll_export_status, :ll_export_ok_status, :ll_export_error_status
				from oss_gb_commission oc 
					LEFT OUTER JOIN oss_gb_callback cb (INDEX id) ON (cb.id = oc.id )
				where oc.rep_id = :ll_rep_id 
				using sqlca;
				
				if sqlca.SQLCode <> 0  then
					if MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", ls_name + ". $$HEX6$$1e044804380431043a043004$$ENDHEX$$: ~r" + sqlca.sqlerrtext +  & 
									"~r~r$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?", Question!, YEsNo!) <> 1 then EXIT

				elseif  nvl(ll_export_error_status, 0) > 0 then	  											
																				// $$HEX24$$32043e0437043d0438043a043b04380420003e044804380431043a04380420004d043a0441043f043e04400442043004$$ENDHEX$$
					dw_list.SetItem(ll_row, "export_status", 2)
					lb_update = TRUE
					
				elseif  nvl(ll_export_error_status, 0) = 0 and nvl(ll_export_status, 0) = 0 and & 
					nvl(ll_export_read_status, 0) = nvl(ll_export_ok_status, 0) then	
																				// $$HEX30$$4d043a0441043f043e044004420420003f0440043e04480435043b0420003d043e0440043c0430043b044c043d043e042000380420003a043e043b04$$ENDHEX$$-$$HEX23$$32043e0420003f0440043e0447043804420430043d043d044b0445042000370430043f0438044104350439042000$$ENDHEX$$= $$HEX3$$3a043e043b04$$ENDHEX$$-$$HEX19$$320443042000430441043f04350448043d044b0445042000370430043f043804410435043904$$ENDHEX$$
					dw_list.SetItem(ll_row, "export_status", 0)
					lb_update = TRUE
				end if
			end if

																					//SYBASE-5132 $$HEX31$$120441044204300432043a04300420003a043e0434043004200034043b044f04200040043504360438043c04300420003e0442043b04300434043a043804$$ENDHEX$$. $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2018-12-12
			if  lb_debug then
																					//and nvl(ll_export_status, 0) > 0 and nvl(ll_export_error_status, 0) = 0 and nvl(ll_export_read_status, 0) = nvl(ll_export_ok_status, 0) then
																					
																					// ll_export_status - $$HEX3$$3a043e043b04$$ENDHEX$$-$$HEX10$$32043e042000370430043f043804410435043904$$ENDHEX$$, $$HEX19$$3d04350420003f0440043e0447043804420430043d043d044b04450420001e04210421042000$$ENDHEX$$> 0 ($$HEX15$$3f043e044f04320438043b04380441044c0420003d043e0432044b043504$$ENDHEX$$) $$HEX24$$3804200032043a043b044e04470435043d04200040043504360438043c0420003e0442043b04300434043a0438042000$$ENDHEX$$lb_debug = TRUE
																					// $$HEX17$$32044104510420004004300432043d043e042000410442043004320438043c042000$$ENDHEX$$export_status = 0.
																					// $$HEX68$$1204200040043504360438043c04350420003e0442043b04300434043a043804200040043004370440043504480438043c042000380437043c0435043d0435043d043804350420004104420430044204430441043004200034043b044f0420003d04430436043d044b04450420003f043e043b044c0437043e0432043004420435043b0435043904$$ENDHEX$$.
																					//$$HEX5$$1b043e04330438043d04$$ENDHEX$$: SerdyAn, KutyrEk, KocheMa1
				SELECT upper(suser_name())
				INTO :ls_User_Login
				FROM (select 'One' as 'X') T
				using sqlca;	
	
				choose case ls_User_Login									//gs_logid
					case upper('EugeneEv'), upper('SerdyAn'), upper('VarenYu'), upper('KutyrEk'), upper('A_test1'), &
						  upper('Agronsky'), upper('KopteMa'), upper('ABogachenkov'),upper('KarpoOl3'), upper('ButorMa'), upper('LacheEk')
						if li_export_status_OSS_change = 1 then		//$$HEX4$$3f04400438042000$$ENDHEX$$1 - $$HEX22$$41043f04400430043204480438043204300442044c0420003a043004360434044b0439042000400430043704$$ENDHEX$$.
							li_export_status_OSS_change = MessageBox ( "$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", ls_name + "~r$$HEX32$$2d043a0441043f043e044004420420003e04420447043504420430042000320420001e042104210420003d043504200037043004320435044004480435043d04$$ENDHEX$$, $$HEX6$$42043e0447043d0435043504$$ENDHEX$$, $$HEX13$$340430043604350420003d04350420003d043004470430044204$$ENDHEX$$!~r~r" + & 
													"$$HEX24$$1d043e04200032043a043b044e04470435043d04200040043504360438043c0420003e0442043b04300434043a043804$$ENDHEX$$, $$HEX52$$3f043e044d0442043e043c044304200041044204300442044304410420004d043a0441043f043e044004420430042000320420001e042104210420003c043e04360435044204200031044b0442044c042000380437043c0435043d0451043d0420003d0430042000$$ENDHEX$$OK!~r~r" + &
													"Yes - $$HEX18$$34043b044f042000420435043a0443044904350439042000370430043f04380441043804$$ENDHEX$$.~r" + &
													"No - $$HEX16$$34043b044f04200032044104350445042000370430043f043804410435043904$$ENDHEX$$.~r" + &
													"Cancel - $$HEX16$$340430043b044c044804350420003d04350420003c0435043d044f0435043c04$$ENDHEX$$.~r~r" + &
													"$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?", Question!, YesNoCancel!)
						end if
																					//if MessageBox ( "$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", ls_name + "~r$$HEX32$$2d043a0441043f043e044004420420003e04420447043504420430042000320420001e042104210420003d043504200037043004320435044004480435043d04$$ENDHEX$$, $$HEX6$$42043e0447043d0435043504$$ENDHEX$$, $$HEX13$$340430043604350420003d04350420003d043004470430044204$$ENDHEX$$!~r~r" + & 
																					//						"$$HEX24$$1d043e04200032043a043b044e04470435043d04200040043504360438043c0420003e0442043b04300434043a043804$$ENDHEX$$, $$HEX52$$3f043e044d0442043e043c044304200041044204300442044304410420004d043a0441043f043e044004420430042000320420001e042104210420003c043e04360435044204200031044b0442044c042000380437043c0435043d0451043d0420003d0430042000$$ENDHEX$$OK!~r~r" + &
																					//						"$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?", Question!, YesNoCancel!) = 2 then EXIT
						if li_export_status_OSS_change = 3 then EXIT	//$$HEX4$$3f04400438042000$$ENDHEX$$3 - $$HEX14$$32044b0445043e0434042000380437042000460438043a043b043004$$ENDHEX$$.
																					//$$HEX4$$3f04400438042000$$ENDHEX$$2 - $$HEX15$$3c0435043d044f0442044c04200034043b044f0420003204410435044504$$ENDHEX$$.
						dw_list.SetItem(ll_row, "export_status", 0)
						lb_update = TRUE
				end choose
			end if	
		CASE "$$HEX26$$12043e0437043d0430043304400430043604340435043d043804350420003c0435043d04350434043604350440043e0432042000$$ENDHEX$$($$HEX27$$370430043a043e043c043c0435043d0442043004400435043d043e04200013043e043b043e04320430044704350432043e0439042000$$ENDHEX$$20.04.2016)"
			if ls_rep_type = 'S' then
				sqlca.AutoCommit = TRUE
				ll_rowcount = sqlca.usp_create_manager_com_rep (ll_rep_id)
				if sqlca.sqlcode <> 0 or ll_rowcount < 0 then
					ls_error = sqlca.sqlerrtext
					sqlca.of_rollback()
					MessageBox("$$HEX20$$1c043e044204380432043004460438044f0420003c0435043d04350434043604350440043e043204$$ENDHEX$$", ls_name + "~r$$HEX15$$1e044804380431043a043004200040043004410447043504420430042000$$ENDHEX$$~r" + ls_error)
					EXIT
				else
					lb_retrieve = TRUE
					if ll_rowcount  = 0 then
						if MessageBox("$$HEX20$$1c043e044204380432043004460438044f0420003c0435043d04350434043604350440043e043204$$ENDHEX$$",  ls_name+ & 
											  ":~r$$HEX20$$140430043d043d044b04450420003d04350420003e0431043d04300440044304360435043d043e04$$ENDHEX$$.~r~r$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?", Question!, YEsNo!) <> 1 then EXIT
					end if
				end if
				sqlca.AutoCommit = False
			else 
				MessageBox("$$HEX20$$1c043e044204380432043004460438044f0420003c0435043d04350434043604350440043e043204$$ENDHEX$$","$$HEX43$$3c043e0436043d043e04200041043e043704340430043204300442044c04200042043e043b044c043a043e0420003f043e0420003e04420447043504420430043c0420003f0440043e0434043004320446043e043204$$ENDHEX$$!" )
				EXIT
			end if	
			
																					//CASE "$$HEX23$$2304340430043b0435043d0438043504200032043e0437043d0430043304400430043604340435043d0438044f04$$ENDHEX$$"
																						
																						/*if li_state = 2 then			// $$HEX27$$32043e0437043d0430043304400430043604340435043d043804350420004304360435042000320420003e0442044704350442043504$$ENDHEX$$
																							if MessageBox("$$HEX20$$1c043e044204380432043004460438044f0420003c0435043d04350434043604350440043e043204$$ENDHEX$$",  ls_name+ & 
																												  ":~r$$HEX34$$2304340430043b0435043d0438043504200032043e0437043d0430043304400430043604340435043d0438044f0420003d04350432043e0437043c043e0436043d043e04$$ENDHEX$$, $$HEX24$$420430043a0420003a0430043a042000410443044904350441044204320443043504420420003e044204470435044204$$ENDHEX$$.~r~r$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?", Question!, YEsNo!) <> 1 then EXIT
																												  
																						elseif li_state = 1 then		// $$HEX25$$32043e0437043d0430043304400430043604340435043d04380435042000400430044104410447043804420430043d043e04$$ENDHEX$$, $$HEX22$$3d043e0420003d04350420003f043e043b043e04360435043d043e042000320420003e044204470435044204$$ENDHEX$$
																							delete from ais_manager_commission 
																							where manager_id = :ll_sale_id and com_sch_id =:ll_sale_sch_id and com_type = :ls_com_type and period_id = :ll_period_id 
																							using sqlca;
																							if sqlca.sqlcode <> 0 then
																								ls_error = sqlca.sqlerrtext
																								sqlca.of_rollback()
																								MessageBox("$$HEX20$$1c043e044204380432043004460438044f0420003c0435043d04350434043604350440043e043204$$ENDHEX$$", ls_name + "~r$$HEX31$$1e044804380431043a04300420004304340430043b0435043d0438044f04200032043e0437043d0430043304400430043604340435043d0438044f042000$$ENDHEX$$~r" + ls_error)
																								EXIT
																							else
																								sqlca.of_commit()
																								lb_retrieve = TRUE
																							end if
																						end if	*/
			
			
																					//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
																					//Sybase-3417 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 01.04.2016 $$HEX1$$3304$$ENDHEX$$.
																					// $$HEX29$$21043c0435043d043004200034043e0432043504400435043d043d043e0441044204380420003f043e0434043f043804410430043d0442043004$$ENDHEX$$
		CASE '$$HEX29$$21043c0435043d043004200034043e0432043504400435043d043d043e0441044204380420003f043e0434043f043804410430043d0442043004$$ENDHEX$$'
																					//$$HEX36$$1f0440043e0441044204300432043b044f0435043c04200034043e0432043504400435043d043d043e04410442044c0420003f043e0434043f043804410430043d0442043e043204$$ENDHEX$$
			if ll_sign_elec = 1 then
				ls_Status_Load = "$$HEX9$$120438043404200010043a04420430042000$$ENDHEX$$'$$HEX11$$2d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$'. $$HEX24$$1c0435043d044f0442044c0420003f043e0434043f043804410430043d044204300420003d0435043b044c0437044f04$$ENDHEX$$!"
																					//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
				dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)	
																					//$$HEX12$$18042000340435043b04300435043c042000320438043404$$ENDHEX$$, $$HEX31$$470442043e0420003d0438044704350433043e042000320420004104420440043e043a04350420003d04350420003c0435043d044f043b043e0441044c04$$ENDHEX$$.
				dw_list.SetItemStatus(ll_row, 0, Primary!, NotModified!)
			else
				IF ls_state = "N" then
					dw_list.SetItem(ll_row, "id_dover", ldec_id_dover)
					lb_update = TRUE
				else
					ls_Status_Load = "$$HEX25$$21044204300442044304410420003e044204470451044204300420003e0442043b043804470435043d0420003e0442042000$$ENDHEX$$'$$HEX5$$1d043e0432044b043904$$ENDHEX$$'. $$HEX24$$1c0435043d044f0442044c0420003f043e0434043f043804410430043d044204300420003d0435043b044c0437044f04$$ENDHEX$$!"
																					//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
					dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)	
																					//$$HEX12$$18042000340435043b04300435043c042000320438043404$$ENDHEX$$, $$HEX31$$470442043e0420003d0438044704350433043e042000320420004104420440043e043a04350420003d04350420003c0435043d044f043b043e0441044c04$$ENDHEX$$.
					dw_list.SetItemStatus(ll_row, 0, Primary!, NotModified!)
				end if
			end if
			
																					//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
																					
																					//11.05.2016 PolusVl Sybase-3334
		CASE "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$~"$$HEX10$$1f0440043e0431043b0435043c043d044b043504$$ENDHEX$$~" "
			
				IF ls_state = "X" then
					
					select m.order_number, m.cash_flow_code, req_date, p.paym_date
					into :ls_order_number, :ls_cash_flow_code, :ldt_req_date, :ldt_pay_date
					from mis.dbo.mis_request m
					left outer join mis.dbo.payment_detail pd on pd.req_id = m.req_id
					left outer join mis.dbo.payment p on pd.payment_id = p.payment_id
					where m.req_id = :ld_req_id;
					
					ls_errors = uf_get_errors( ll_rep_id )
					
					If li_attach = 1 Then
						li_row_att = lds_attachment.InsertRow(0)
						lds_attachment.SetItem( li_row_att, "entity_id", ld_entity_id )
						lds_attachment.SetItem( li_row_att, "id_$$HEX7$$370430043f0440043e0441043004$$ENDHEX$$", ld_req_id )
						lds_attachment.SetItem( li_row_att, "rep_id", ll_rep_id )
						lds_attachment.SetItem( li_row_att, "$$HEX5$$3d043e043c0435044004$$ENDHEX$$_$$HEX4$$30043a0442043004$$ENDHEX$$_$$HEX10$$3f043e0441044004350434043d0438043a043004$$ENDHEX$$", ls_external_number )
						lds_attachment.SetItem( li_row_att, "$$HEX4$$3404300442043004$$ENDHEX$$_$$HEX7$$370430043f0440043e0441043004$$ENDHEX$$", string( date(ldt_req_date), "dd.mm.yyyy" ) )
					 	lds_attachment.SetItem( li_row_att, "$$HEX4$$3a043b044e044704$$ENDHEX$$_$$HEX6$$370430043f04380441043804$$ENDHEX$$_cdp", ls_cdp )
						lds_attachment.SetItem( li_row_att, "$$HEX9$$3f043e0441044004350434043d0438043a04$$ENDHEX$$", ls_entity_name )
						lds_attachment.SetItem( li_row_att, "$$HEX6$$410442043004420443044104$$ENDHEX$$_$$HEX7$$370430043f0440043e0441043004$$ENDHEX$$", "$$HEX10$$1f0440043e0431043b0435043c043d044b043904$$ENDHEX$$" )
						lds_attachment.SetItem( li_row_att, "$$HEX6$$3e044804380431043a043804$$ENDHEX$$", ls_errors )
																				//lds_attachment.SetItem( li_row_att, "$$HEX4$$3404300442043004$$ENDHEX$$_$$HEX6$$3e043f043b04300442044b04$$ENDHEX$$",  string( date(ldt_pay_date), "dd.mm.yyyy" ) )
																				//lds_attachment.SetItem( li_row_att, "$$HEX5$$3d043e043c0435044004$$ENDHEX$$_$$HEX7$$370430043f0440043e0441043004$$ENDHEX$$", ls_order_number )
																				//lds_attachment.SetItem( li_row_att, "$$HEX5$$410443043c043c043004$$ENDHEX$$_$$HEX7$$370430043f0440043e0441043004$$ENDHEX$$", string(ld_rep_sum) )
																				//lds_attachment.SetItem( li_row_att, "cash_flow_code", ls_cash_flow_code )
						
					else	
					
						ls_mess = "ID $$HEX7$$370430043f0440043e0441043004$$ENDHEX$$: "+ string(ld_req_id)+ char(10) + & 
						"$$HEX21$$1d043e043c0435044004200030043a044204300420003f043e0441044004350434043d0438043a043004$$ENDHEX$$: " + ls_external_number + char(10) + &
						"$$HEX12$$14043004420430042000370430043f0440043e0441043004$$ENDHEX$$: " + string( date(ldt_req_date), "dd.mm.yyyy" ) + char(10) + &
						"$$HEX5$$1a043b044e0447042000$$ENDHEX$$CDP : " + ls_cdp + char(10) + &
						"$$HEX10$$1f043e0441044004350434043d0438043a042000$$ENDHEX$$: " + ls_entity_name + char(10) + &
						"$$HEX14$$2104420430044204430441042000370430043f0440043e0441043004$$ENDHEX$$: $$HEX11$$1f0440043e0431043b0435043c043d044b0439042000$$ENDHEX$$" + char(10) + &
						"$$HEX6$$1e044804380431043a043804$$ENDHEX$$: " + ls_errors
																					//"$$HEX9$$16212000370430043f0440043e0441043004$$ENDHEX$$: " + ls_order_number + char(10)+ &
																					//"$$HEX13$$210443043c043c0430042000370430043f0440043e0441043004$$ENDHEX$$: " + string(ld_rep_sum) + char(10) + &
																					//"Cash Flow Code: " + ls_cash_flow_code + char(10) + &
																					//"$$HEX11$$140430044204300420003e043f043b04300442044b04$$ENDHEX$$: " + string( date(ldt_pay_date), "dd.mm.yyyy" ) + char(10) + &
						
						uf_mail( ll_rep_id, ld_entity_id, "$$HEX14$$1f0440043e0431043b0435043c043d044b043904200030043a044204$$ENDHEX$$: $$HEX10$$1f043e043b04430447043004420435043b044c04$$ENDHEX$$: " + ls_name,  ls_mess, "E", ls_err )
						
					end if	
				end if					
				
																					//----------------------------------------------------------------------------------------------------------------
																					// SYBASE-3330 $$HEX20$$1d043e0432044b043904200041044204300442044304410420003e04420447043504420430042000$$ENDHEX$$"$$HEX10$$1f0440043e0431043b0435043c043d044b043904$$ENDHEX$$". $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 20.04.2016
																					// $$HEX51$$20043004370440043504480435043d043e0420003f0435044004350432043e043404380442044c042000320420003f0440043e0431043b0435043c043d044b043504200042043e043b044c043a043e0420003804370420004104420430044304410430042000$$ENDHEX$$"$$HEX5$$1d043e0432044b043904$$ENDHEX$$" $$HEX10$$380420003d0430043e0431043e0440043e044204$$ENDHEX$$
																					//----------------------------------------------------------------------------------------------------------------
		CASE "$$HEX12$$1f0435044004350432043504410442043804200032042000$$ENDHEX$$~"$$HEX10$$1f0440043e0431043b0435043c043d044b043504$$ENDHEX$$~" ", "$$HEX11$$1204350440043d04430442044c042000380437042000$$ENDHEX$$~"$$HEX10$$1f0440043e0431043b0435043c043d044b044504$$ENDHEX$$~" "
			
			if left(nvl(dw_list.GetItemString(ll_row, "rep_type"), ""),1) = "A" then
				if gnv_app.ib_admin_role or gnv_app.ib_form_report then
				else
						if ls_rep_com_type <> "+" then
							MessageBox('$$HEX3$$100418042104$$ENDHEX$$2','$$HEX48$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d043004200040043504340430043a044204380440043e04320430043d043804350420003e0442044704350442043004$$ENDHEX$$')
							ls_Status_Load = "$$HEX48$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d043004200040043504340430043a044204380440043e04320430043d043804350420003e0442044704350442043004$$ENDHEX$$!"
																					//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
							dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)	
																					//$$HEX12$$18042000340435043b04300435043c042000320438043404$$ENDHEX$$, $$HEX31$$470442043e0420003d0438044704350433043e042000320420004104420440043e043a04350420003d04350420003c0435043d044f043b043e0441044c04$$ENDHEX$$.
							dw_list.SetItemStatus(ll_row, 0, Primary!, NotModified!)
																					//$$HEX27$$12044b0445043e04340438043c042000380437042000460438043a043b04300420003f043e0420003e04420447045104420430043c04$$ENDHEX$$.
							Exit
						end if
				end if	
			end if
			if ll_sign_elec = 1 then
				if  ls_action = "$$HEX12$$1f0435044004350432043504410442043804200032042000$$ENDHEX$$~"$$HEX10$$1f0440043e0431043b0435043c043d044b043504$$ENDHEX$$~" " then
					If lb_debug and ls_state = 'S' Then //SYBASE-18094 20251114 Gronskiy GAA
						ls_Status_Load = "$$HEX9$$120438043404200010043a04420430042000$$ENDHEX$$'$$HEX11$$2d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$'." + ls_action
						dw_list.SetItem(ll_row, "rep_state", "X")
						dw_list.SetItem(ll_row, "send_state", ls_Null)
						lb_update = TRUE
						lb_retrieve = FALSE
					Else
						ls_Status_Load = "$$HEX9$$120438043404200010043a04420430042000$$ENDHEX$$'$$HEX11$$2d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$'. " + ls_action + " $$HEX6$$3d0435043b044c0437044f04$$ENDHEX$$!"
						dw_list.SetItemStatus( ll_row, 0, Primary!, NotModified! )	
					End If
																					//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
					dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)	
					
				end if
				if  ls_action = "$$HEX11$$1204350440043d04430442044c042000380437042000$$ENDHEX$$~"$$HEX10$$1f0440043e0431043b0435043c043d044b044504$$ENDHEX$$~" "	then
					if ls_state = "X" then
																					//SYBASE-6796 $$HEX3$$100418042104$$ENDHEX$$. $$HEX3$$2d0426041f04$$ENDHEX$$. $$HEX30$$1e044804380431043a04380420003804200030043b0433043e044004380442043c0420003804450420003e0431044004300431043e0442043a043804$$ENDHEX$$.
																					//$$HEX33$$1304400443043f043f044b0420003e044804380431043e043a0420003f044004380420003e0442043f044004300432043a04350420003d04300420002d0426041f04$$ENDHEX$$.
																					//1. $$HEX6$$1e044804380431043a043804$$ENDHEX$$, $$HEX40$$3f044004380420003a043e0442043e0440044b04450420003d0435043b044c0437044f0420003d0438044704350433043e042000340435043b04300442044c0420004104200030043a0442043e043c04$$ENDHEX$$, $$HEX15$$3a0440043e043c043504200034043504390441044204320438044f042000$$ENDHEX$$"$$HEX14$$20043004410444043e0440043c04380440043e043204300442044c04$$ENDHEX$$": 5, 14, 15; 
																					//2. $$HEX6$$1e044804380431043a043804$$ENDHEX$$, $$HEX10$$3e0420003a043e0442043e0440044b0445042000$$ENDHEX$$esb $$HEX24$$3d043504200041043c043e04360435044204200041043e043e0431044904380442044c04200032042000100418042104$$ENDHEX$$: 1, 2, 21, 22, 27, 28, 30;
																					//3. $$HEX6$$1e044804380431043a043804$$ENDHEX$$, $$HEX45$$3f043e0420003a043e0442043e0440044b043c0420003c043e0436043d043e0420003f043504400435043e0442043f04400430043204380442044c04200030043a04420420003d04300420003f043e0434043f04380441044c04$$ENDHEX$$: 8, 9, 10, 11, 3, 4, 6, 7, 12, 13, 16, 17, 18, 19, 20, 29;
																					//4. $$HEX6$$1e044804380431043a043804$$ENDHEX$$, $$HEX54$$3f043e0420003a043e0442043e0440044b043c0420003d0435043b044c0437044f0420003f043504400435043e0442043f044004300432043b044f0442044c04200030043a044204200038043704200010041804210420003d04300420003f043e0434043f04380441044c04$$ENDHEX$$, 
																					//    $$HEX34$$3d043e042000320420003b044e0431043e04390420003c043e043c0435043d04420420003c043e0436043504420420003f044004380434044204380420003e0442042000$$ENDHEX$$esb $$HEX28$$41043e043e04490435043d043804350420003e0431042000430441043f04350448043d043e04390420003f043e0434043f04380441043804$$ENDHEX$$: 23, 24, 25, 26.	
																					
																					//$$HEX68$$1a043e043404200038042000220435043a044104420420003e044804380431043a04380420003e0442043f044004300432043a04380420004d043b0435043a04420440043e043d043d043e0433043e04200030043a04420420003d04300420002d0426041f0420004504400430043d043804420441044f042000320420003f043e043b0435042000$$ENDHEX$$"send_path" (ls_send_path)
																					//$$HEX13$$1f04400438043c043504400420003e044804380431043a043804$$ENDHEX$$:
																					//RC=26; $$HEX24$$1e044804380431043a04300420003f043e043b044304470435043d0438044f0420003f043e0434043f04380441043804$$ENDHEX$$; System=SignMe
																					//li_start, li_end, 	ls_err 
						ls_err = ""
						li_start = Pos(ls_send_path, "RC=", 1)			//$$HEX15$$1804490435043c0420003f043e0434044104420440043e043a0443042000$$ENDHEX$$"RC=" - $$HEX19$$3d043004470430043b043e0420003a043e043404300420003e044804380431043a0438042000$$ENDHEX$$
						if li_start >= 1 then
							li_start = li_start + Len("RC=")
							li_end = Pos(ls_send_path, ";", 1)				////$$HEX15$$1804490435043c0420003f043e0434044104420440043e043a0443042000$$ENDHEX$$";" - $$HEX17$$3a043e043d043504460420003a043e043404300420003e044804380431043a043804$$ENDHEX$$
							if li_end > 1 then
								ls_err = Mid (ls_send_path, li_start, li_end - li_start)
							end if
						end if
						ll_RC = Integer (ls_err)
						choose case ll_RC
																					//case 0	//$$HEX6$$1e044804380431043a043804$$ENDHEX$$, $$HEX37$$3f044004380420003a043e0442043e0440044b044504200034043e0420003e0442043f044004300432043a043804200035044904510420003d043504200034043e0448043b043e042000$$ENDHEX$$($$HEX13$$3f0440043204350440043a043004200021041d0418041b042104$$ENDHEX$$, E-MAIL)
							case 0, 8, 9, 10, 11, 3, 4, 6, 7, 12, 13, 16, 17, 18, 19, 20, 29	//$$HEX6$$1e044804380431043a043804$$ENDHEX$$, $$HEX45$$3f043e0420003a043e0442043e0440044b043c0420003c043e0436043d043e0420003f043504400435043e0442043f04400430043204380442044c04200030043a04420420003d04300420003f043e0434043f04380441044c04$$ENDHEX$$
								lb_update = TRUE
							case 1, 2, 21, 22, 27, 28, 30					//$$HEX6$$1e044804380431043a043804$$ENDHEX$$, $$HEX10$$3e0420003a043e0442043e0440044b0445042000$$ENDHEX$$esb $$HEX23$$3c043e0436043504420420003d043504200041043e043e0431044904380442044c04200032042000100418042104$$ENDHEX$$
								lb_update = False
								ls_Status_Load = "$$HEX6$$1e044804380431043a043004$$ENDHEX$$, $$HEX10$$3e0420003a043e0442043e0440043e0439042000$$ENDHEX$$esb $$HEX23$$3c043e0436043504420420003d043504200041043e043e0431044904380442044c04200032042000100418042104$$ENDHEX$$!"
								case 5, 14, 15									//$$HEX6$$1e044804380431043a043804$$ENDHEX$$, $$HEX40$$3f044004380420003a043e0442043e0440044b04450420003d0435043b044c0437044f0420003d0438044704350433043e042000340435043b04300442044c0420004104200030043a0442043e043c04$$ENDHEX$$, $$HEX15$$3a0440043e043c043504200034043504390441044204320438044f042000$$ENDHEX$$"$$HEX14$$20043004410444043e0440043c04380440043e043204300442044c04$$ENDHEX$$" 
									lb_update = False
								ls_Status_Load = "$$HEX31$$10043a04420420003c043e0436043d043e04200042043e043b044c043a043e04200020043004410444043e0440043c04380440043e043204300442044c04$$ENDHEX$$!"
							case 23, 24, 25, 26								//$$HEX6$$1e044804380431043a043804$$ENDHEX$$, $$HEX54$$3f043e0420003a043e0442043e0440044b043c0420003d0435043b044c0437044f0420003f043504400435043e0442043f044004300432043b044f0442044c04200030043a044204200038043704200010041804210420003d04300420003f043e0434043f04380441044c04$$ENDHEX$$
								lb_update = False
								ls_Status_Load = "$$HEX35$$10043a04420420003d0435043b044c0437044f0420003f043504400435043204350441044204380420003204200041044204300442044304410420001d043e0432044b043904$$ENDHEX$$!"
							case else
								ls_Status_Load = "$$HEX21$$1a043e04340420003e044804380431043a04380420003d04350438043704320435044104420435043d04$$ENDHEX$$!"
								lb_update = False
						end choose
																					// SYBASE-16790 $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 15-05-2025$$HEX1$$3304$$ENDHEX$$. $$HEX46$$1204350440043d04430442044c0420003804370420003f0440043e0431043b0435043c043d044b04450420004d043b0435043a04420440043e043d043d044b043504200030043a0442044b04200034043804300434043e043a042000$$ENDHEX$$
						if lb_diadoc then 
							lb_update = True
							ls_Status_Load = ""
						end if
																					//$$HEX84$$14043004340438043c04200032043e0437043c043e0436043d043e04410442044c0420003204200040043504360438043c04350420003e0442043b04300434043a043804200032044b043f043e043b043d044f0442044c0420004d0442043e04200034043504390441044204320438043504200041043f0435044604380430043b044c043d043e0420003e0431044304470435043d043d044b043c0420003b044e0434044f043c04$$ENDHEX$$.
						if lb_debug then
							ll_RC = MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$. $$HEX8$$14043504390441044204320438043504$$ENDHEX$$.", ls_name + "~r" + ls_Status_Load + "~r~r" + & 
										"$$HEX21$$12043a043b044e04470451043d04200040043504360438043c0420003e0442043b04300434043a043804$$ENDHEX$$! $$HEX32$$12044b0420003c043e04360435044204350420003204350440043d04430442044c0420003e044204470451044204430420004104420430044204430441042000$$ENDHEX$$'$$HEX5$$1d043e0432044b043904$$ENDHEX$$'.~r~r$$HEX31$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504200034043504390441044204320438044f042000$$ENDHEX$$'" + ls_action + "'?", Question!, YesNo!)
							if ll_RC = 1 then
								lb_update = True
								ll_RC = 0
							end if
						end if
						
						//SYBASE-18094 20251223 Gronskiy
						//<!--
						If lb_diadoc and not lb_debug Then 
							lb_update = False		
							ls_Status_Load = "$$HEX62$$10043a04420420003c043e04360435044204200031044b0442044c0420003f0435044004350432043504340451043d0420003204200041044204300442044304410420001d043e0432044b043904200042043e043b044c043a043e0420003f0440043804200032043a043b044e04470435043d043d043e043c042000$$ENDHEX$$[$$HEX14$$40043504360438043c04350420003e0442043b04300434043a043804$$ENDHEX$$]"
						End If
						//-->
						
						if lb_update then
							dw_list.SetItem(ll_row, "rep_state", "N")
							dw_list.SetItem(ll_row, "send_state", "")
							dw_list.SetItem(ll_row, "send_path", "")
							ls_Status_Load = "$$HEX28$$10043a04420420003f0435044004350432043504340451043d0420003204200041044204300442044304410420001d043e0432044b043904$$ENDHEX$$!"
							if lb_debug then ls_Status_Load = ls_Status_Load + " $$HEX23$$1204200040043504360438043c0435042000300434043c0438043d043804410442044004300442043e0440043004$$ENDHEX$$."
																					//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
							dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)	
																					//$$HEX7$$140430043b04300435043c042000$$ENDHEX$$update $$HEX14$$420435043a04430449043504390420004104420440043e043a043804$$ENDHEX$$.
							if 1 <> dw_list.update(true, true) then
																					//$$HEX23$$150441043b04380420003f0440043804200032044b0437043e043204350420003c04350442043e04340430042000$$ENDHEX$$update $$HEX17$$3f0440043e04380437043e0448043b04300420003e044804380431043a0430042000$$ENDHEX$$
								ls_error = sqlca.sqlerrtext
								sqlca.of_rollback()
								if ls_error = "" then
																					//$$HEX5$$150441043b0438042000$$ENDHEX$$,$$HEX29$$31044b043b04300420003e044804380431043a0430042000320420004004300431043e0442043504200042044004380433043304350440043004$$ENDHEX$$, $$HEX24$$3e0431044004300431043e044204300435043c0420003504510420003204200041043e0431044b044204380438042000$$ENDHEX$$dw_list.dberror
									ls_error = is_dberror
								end if
								ls_Status_Load = Left(ls_error, 1024)
								dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)	//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
																					//$$HEX39$$3204350440043d0451043c04200041044204300440044b043504200037043d043004470435043d0438044f042000380437043c0435043d0451043d043d044b043c0420003f043e043b044f043c04$$ENDHEX$$
																					//dw_list.SetItem(ll_row, "rep_state", dw_list.GetItemString(ll_row, "rep_state", Primary!, True))
								dw_list.SetItem(ll_row, "rep_state", dw_list.GetItemString(ll_row, "rep_state", Primary!, True))
								dw_list.SetItem(ll_row, "send_path", dw_list.GetItemString(ll_row, "send_path", Primary!, True))
								dw_list.SetItem(ll_row, "send_state", dw_list.GetItemString(ll_row, "send_state", Primary!, True))
																					//$$HEX13$$380420004104340435043b04300435043c042000320438043404$$ENDHEX$$, $$HEX31$$470442043e0420003d0438044704350433043e042000320420004104420440043e043a04350420003d04350420003c0435043d044f043b043e0441044c04$$ENDHEX$$.
								dw_list.SetItemStatus( ll_row, 0, Primary!, NotModified! )				
							else
								sqlca.of_commit()
							end if
							lb_retrieve = FALSE
							lb_update = False									//$$HEX22$$210431043e04410438043c04200044043b043004330420003e0431043d043e0432043b0435043d0438044f04$$ENDHEX$$, $$HEX16$$470442043e0431044b0420003d0435042000340435043b04300442044c042000$$ENDHEX$$update $$HEX21$$3f043e0441043b043504200032044b0445043e04340430042000380437042000460438043a043b043004$$ENDHEX$$.
						else
							dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)	//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
																					//$$HEX11$$4104340435043b04300435043c042000320438043404$$ENDHEX$$, $$HEX31$$470442043e0420003d0438044704350433043e042000320420004104420440043e043a04350420003d04350420003c0435043d044f043b043e0441044c04$$ENDHEX$$.
							dw_list.SetItemStatus( ll_row, 0, Primary!, NotModified! )				
							lb_retrieve = FALSE
						end if
					end if
				end if
			else
				IF ls_action = "$$HEX12$$1f0435044004350432043504410442043804200032042000$$ENDHEX$$~"$$HEX10$$1f0440043e0431043b0435043c043d044b043504$$ENDHEX$$~" " THEN
					IF ls_state = "N" then
						dw_list.SetItem(ll_row, "rep_state", "X")
						lb_update = TRUE
					end if
				ELSE
					IF ls_state = "X" then
						dw_list.SetItem(ll_row, "rep_state", "N")
						lb_update = TRUE
					end if
				END IF
			end if
		CASE "$$HEX37$$1f0440043e04320435044004380442044c04200010043a0442044b0420003d04300420003f044004380437043d0430043a0420002d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$"
			if lb_debug then
				if ll_sign_elec_test = 0 then
																					//$$HEX52$$1d04300420003f043504400432043e043c0420003e0442044704510442043504200041043f0440043e04410438043c0420003e043f0435044004300442043e044004300420003f0440043e042000340430044204430420003f0440043e043204350440043a043804$$ENDHEX$$, $$HEX35$$410420003e044104420430043b044c043d044b043c04380420003e04420447045104420430043c0438042000340435043b04300435043c042000420430043a04200036043504$$ENDHEX$$.
																					// $$HEX40$$1204200040043504360438043c04350420003e0442043b04300434043a04380420003c043e0436043d043e042000380437043c0435043d04380442044c042000320438043404200010043a0442043004$$ENDHEX$$.
																					//$$HEX5$$1b043e04330438043d04$$ENDHEX$$: SerdyAn, KutyrEk, KocheMa1 ($$HEX34$$21043f04380441043e043a0420003b043e04330438043d043e043204200037043004340430045104420441044f0420003204200041043e0431044b044204380438042000$$ENDHEX$$constructor for u_report_list)
					ll_sign_elec_test2 = MessageBox ( "$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$. $$HEX21$$12043a043b044e04470435043d04200040043504360438043c0420003e0442043b04300434043a043804$$ENDHEX$$.", &
							ls_name + "~r $$HEX37$$1f0440043e04320435044004380442044c04200010043a0442044b0420003d04300420003f044004380437043d0430043a0420002d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$! $$HEX5$$1c043e04360435043c04$$ENDHEX$$:~r~r" + & 
							"$$HEX18$$3f043e044104420430043204380442044c042000120438043404200010043a0442043004$$ENDHEX$$, $$HEX30$$3a0430043a043e04390420003f043e043b04430447043804420441044f0420003f044004380420003f0440043e043204350440043a04350420002000$$ENDHEX$$'Yes'~r" + &
							"$$HEX63$$4104310440043e044104380442044c042000350433043e04200032042000110443043c04300436043d044b0439042000200020002000200020002000200020002000200020002000200020002000200020002000200020002000200020002000200020002000200020002000200020002000200020002000200020002000$$ENDHEX$$'No'~r" + &
							"$$HEX21$$3e044104420430043204380442044c04200032044104510420003a0430043a0420003504410442044c04$$ENDHEX$$, $$HEX28$$3d043e0420003f043e0430043a0430043704300442044c0420003a043e043c043c0435043d04420430044004380439042000200020002000$$ENDHEX$$'Cancel'~r~r" + &
							"$$HEX9$$120430044804200032044b0431043e044004$$ENDHEX$$?", Question!, YesNoCancel!, 3) 
				end if
				if ll_sign_elec_test2 = 3 or ll_sign_elec_test2 = 1 then //$$HEX38$$1f043e0441043c043e044204400438043c04200040043504370443043b044c0442043004420420003f0440043e043204350440043a04380420003204380434043004200010043a0442043004$$ENDHEX$$.
					if ll_sign_elec_test = 0 then
																					//$$HEX52$$1d04300420003f043504400432043e043c0420003e0442044704510442043504200041043f0440043e04410438043c0420003e043f0435044004300442043e044004300420003f0440043e042000340430044204430420003f0440043e043204350440043a043804$$ENDHEX$$, $$HEX35$$410420003e044104420430043b044c043d044b043c04380420003e04420447045104420430043c0438042000340435043b04300435043c042000420430043a04200036043504$$ENDHEX$$.
						ll_sign_elec_test = MessageBox ( "$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$. $$HEX38$$1f0440043e04320435044004380442044c042000120438043404200010043a044204300420004304200032044b043104400430043d043d044b04450420003e0442044704510442043e043204$$ENDHEX$$!", &
									"$$HEX38$$1d04300420003a0430043a0443044e0420003404300442044304200031044304340435043c0420003f0440043e043204350440044f0442044c042000120438043404200010043a0442043004$$ENDHEX$$?~r~r" + &
									"$$HEX40$$1d04300420003404300442044304200041043e043704340430043d0438044f0420003e044204470451044204300420002000200020002000200020002000200020002000200020002000200020002000$$ENDHEX$$'Yes'~r" + &
									"$$HEX44$$1d0430042000420435043a044304490443044e042000340430044204430420002000200020002000200020002000200020002000200020002000200020002000200020002000200020002000200020002000200020002000$$ENDHEX$$'No'~r~r" + &
									"$$HEX42$$1e0442043c0435043d04380442044c0420003f0440043e043204350440043a0443042000200020002000200020002000200020002000200020002000200020002000200020002000200020002000200020002000$$ENDHEX$$'Cancel'~r~r" + &
									"$$HEX9$$120430044804200032044b0431043e044004$$ENDHEX$$?", Question!, YesNoCancel!, 3) 
					end if				
																					//CREATE FUNCTION dbo.fn_Check_type_Act ( @rep_id numeric(10,0), @mode int ) returns varchar(255)
																					//    --$$HEX27$$240443043d043a04460438044f0420003f0440043e043204350440044f04350442042000320438043404200030043a04420430042000$$ENDHEX$$($$HEX24$$2d043b0435043a04420440043e043d043d044b043904200038043b0438042000110443043c04300436043d044b043904$$ENDHEX$$) $$HEX17$$3d043004200043043a043004370430043d043d0443044e0420003404300442044304$$ENDHEX$$.
																					//    --@mode - (0 - $$HEX15$$3d0430042000420435043a044304490443044e0420003404300442044304$$ENDHEX$$; 1 - $$HEX23$$3d04300420003404300442044304200041043e043704340430043d0438044f0420003e0442044704350442043004$$ENDHEX$$)
																					//    --$$HEX34$$12043e043704320440043004490430043504420420004104420440043e043a044304200041042000420435043a04410442043e043c0420003e044804380431043a043804$$ENDHEX$$.
																					//    --$$HEX18$$150441043b04380420004104420440043e043a04300420003f0443044104420430044f04$$ENDHEX$$, $$HEX15$$30043a04420420004d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$, $$HEX14$$38043d043004470435042000310443043c04300436043d044b043904$$ENDHEX$$. 
					if ll_sign_elec_test = 2 then //"$$HEX15$$1d0430042000420435043a044304490443044e0420003404300442044304$$ENDHEX$$" 
						li_Ret = 0
					elseif	ll_sign_elec_test = 1 then //"$$HEX23$$1d04300420003404300442044304200041043e043704340430043d0438044f0420003e0442044704510442043004$$ENDHEX$$"
						li_Ret = 1
					elseif	ll_sign_elec_test = 3 then //"$$HEX17$$1e0442043c0435043d04380442044c0420003f0440043e043204350440043a044304$$ENDHEX$$"
						li_Ret = -1
					end if
					if li_Ret > -1 then
						select dbo.fn_Check_type_Act (:ll_rep_id, :li_Ret) as 'ERR_Text'
						into :ls_Status_Load
						from (select 'X' as 'Z') ErsatzTable
						using sqlca;
						
						ls_Status_Load = nvl(ls_Status_Load, "")
						if ls_Status_Load = "" then
							ls_Status_Load = "$$HEX38$$120438043404200010043a044204300420003c043e0436043d043e042000380437043c0435043d04380442044c0420003d04300420002d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$."
						else
																					//ls_Status_Load = "$$HEX34$$120438043404200010043a044204300420002d043b0435043a04420440043e043d043d044b043c04200031044b0442044c0420003d04350420003c043e04360435044204$$ENDHEX$$.  " + ls_Status_Load 
						end if
																					//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
						dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)
																					//$$HEX12$$18042000340435043b04300435043c042000320438043404$$ENDHEX$$, $$HEX31$$470442043e0420003d0438044704350433043e042000320420004104420440043e043a04350420003d04350420003c0435043d044f043b043e0441044c04$$ENDHEX$$.
																					//dwcontrol.SetItemStatus ( long row, integer column,     dwbuffer dwbuffer, dwitemstatus status )
						dw_list.SetItemStatus( ll_row, 0, Primary!, NotModified! )
					else
																					// $$HEX29$$1f043e043b044c0437043e0432043004420435043b044c0420003e0442043c0435043d0438043b0420003e043f04350440043004460438044e04$$ENDHEX$$.
						EXIT
					end if	
				end if
				if ll_sign_elec_test2 = 1 then 								//$$HEX15$$210442043004320438043c042000320438043404200010043a0442043004$$ENDHEX$$, $$HEX28$$3a0430043a043e04390420003f043e043b04430447043804420441044f0420003f044004380420003f0440043e043204350440043a043504$$ENDHEX$$.
																					//$$HEX21$$2d0442043e0420003f043e043a04300420003d043504200032044b043f043e043b043d044f0435043c04$$ENDHEX$$.
					if ls_Status_Load = "$$HEX38$$120438043404200010043a044204300420003c043e0436043d043e042000380437043c0435043d04380442044c0420003d04300420004d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$." then
						dw_list.SetItem(ll_row, "sign_elec", 1)
						ls_Status_Load = "$$HEX31$$120438043404200010043a04420430042000380437043c0435043d0451043d0420003d04300420004d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$!"
																				//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
						dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)
						lb_update = TRUE
					end if
				elseif ll_sign_elec_test2 = 2 then 						//$$HEX19$$210431044004300441044b043204300435043c042000320438043404200030043a0442043004$$ENDHEX$$.
					dw_list.SetItem(ll_row, "sign_elec", 0)
					ls_Status_Load = "$$HEX28$$120438043404200010043a04420430042000380437043c0435043d0451043d0420003d0430042000310443043c04300436043d044b043904$$ENDHEX$$!"
																				//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
					dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)
					lb_update = TRUE
				else 															//ll_sign_elec_test2 = 3	
																				// $$HEX16$$1d0438044704350433043e0420003d0435042000340430043b04300435043c04$$ENDHEX$$, $$HEX22$$320441045104200043043604350420004104340435043b0430043d043e042000400430043d044c0448043504$$ENDHEX$$.
				end if
			else
																					//$$HEX24$$20043504360438043c0420003e0442043b04300434043a04380420003d043504200032043a043b044e04470451043d04$$ENDHEX$$! $$HEX43$$22043e043b044c043a043e0420003f043e043a043004360435043c04200040043504370443043b044c0442043004420420003f0440043e043204350440043a04380420003204380434043004200010043a0442043004$$ENDHEX$$.
																					// $$HEX35$$1f043e043a04300420004d0442043e044204200044044004300433043c0435043d0442042000370430043a0440043e0435043c04200034043b044f0420003204410435044504$$ENDHEX$$!
				 MessageBox ( "$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$. $$HEX38$$1f0440043e04320435044004380442044c042000120438043404200010043a044204300420004304200032044b043104400430043d043d044b04450420003e0442044704510442043e043204$$ENDHEX$$!", &
								"$$HEX43$$2d0442043e0442042000440443043d043a04460438043e043d0430043b0420003f043e043a04300420003d04300445043e0434043804420441044f042000320420004004300437044004300431043e0442043a043504$$ENDHEX$$.")
				EXIT
				if ll_sign_elec_test = 0 then
																					//$$HEX52$$1d04300420003f043504400432043e043c0420003e0442044704510442043504200041043f0440043e04410438043c0420003e043f0435044004300442043e044004300420003f0440043e042000340430044204430420003f0440043e043204350440043a043804$$ENDHEX$$, $$HEX35$$410420003e044104420430043b044c043d044b043c04380420003e04420447045104420430043c0438042000340435043b04300435043c042000420430043a04200036043504$$ENDHEX$$.
					ll_sign_elec_test = MessageBox ( "$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$. $$HEX38$$1f0440043e04320435044004380442044c042000120438043404200010043a044204300420004304200032044b043104400430043d043d044b04450420003e0442044704510442043e043204$$ENDHEX$$!", &
								"$$HEX38$$1d04300420003a0430043a0443044e0420003404300442044304200031044304340435043c0420003f0440043e043204350440044f0442044c042000120438043404200010043a0442043004$$ENDHEX$$?~r~r" + &
								"$$HEX40$$1d04300420003404300442044304200041043e043704340430043d0438044f0420003e044204470451044204300420002000200020002000200020002000200020002000200020002000200020002000$$ENDHEX$$'Yes'~r" + &
								"$$HEX44$$1d0430042000420435043a044304490443044e042000340430044204430420002000200020002000200020002000200020002000200020002000200020002000200020002000200020002000200020002000200020002000$$ENDHEX$$'No'~r~r" + &
								"$$HEX42$$1e0442043c0435043d04380442044c0420003f0440043e043204350440043a0443042000200020002000200020002000200020002000200020002000200020002000200020002000200020002000200020002000$$ENDHEX$$'Cancel'~r~r" + &
								"$$HEX9$$120430044804200032044b0431043e044004$$ENDHEX$$?", Question!, YesNoCancel!) 
				end if				
																				//CREATE FUNCTION dbo.fn_Check_type_Act ( @rep_id numeric(10,0), @mode int ) returns varchar(255)
																				//    --$$HEX27$$240443043d043a04460438044f0420003f0440043e043204350440044f04350442042000320438043404200030043a04420430042000$$ENDHEX$$($$HEX24$$2d043b0435043a04420440043e043d043d044b043904200038043b0438042000110443043c04300436043d044b043904$$ENDHEX$$) $$HEX17$$3d043004200043043a043004370430043d043d0443044e0420003404300442044304$$ENDHEX$$.
																				//    --@mode - (0 - $$HEX15$$3d0430042000420435043a044304490443044e0420003404300442044304$$ENDHEX$$; 1 - $$HEX23$$3d04300420003404300442044304200041043e043704340430043d0438044f0420003e0442044704350442043004$$ENDHEX$$)
																				//    --$$HEX34$$12043e043704320440043004490430043504420420004104420440043e043a044304200041042000420435043a04410442043e043c0420003e044804380431043a043804$$ENDHEX$$.
																				//    --$$HEX18$$150441043b04380420004104420440043e043a04300420003f0443044104420430044f04$$ENDHEX$$, $$HEX15$$30043a04420420004d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$, $$HEX14$$38043d043004470435042000310443043c04300436043d044b043904$$ENDHEX$$. 
				if ll_sign_elec_test = 2 then 							//"$$HEX15$$1d0430042000420435043a044304490443044e0420003404300442044304$$ENDHEX$$" 
					li_Ret = 0
				elseif	ll_sign_elec_test = 1 then 						//"$$HEX23$$1d04300420003404300442044304200041043e043704340430043d0438044f0420003e0442044704510442043004$$ENDHEX$$"
					li_Ret = 1
				elseif	ll_sign_elec_test = 3 then 						//"$$HEX17$$1e0442043c0435043d04380442044c0420003f0440043e043204350440043a044304$$ENDHEX$$"
					li_Ret = -1
				end if
				if li_Ret > -1 then
					select dbo.fn_Check_type_Act (:ll_rep_id, :li_Ret) as 'ERR_Text'
					into :ls_Status_Load
					from (select 'X' as 'Z') ErsatzTable
					using sqlca;
					
					ls_Status_Load = nvl(ls_Status_Load, "")
					if ls_Status_Load = "" then
						ls_Status_Load = "$$HEX38$$120438043404200010043a044204300420003c043e0436043d043e042000380437043c0435043d04380442044c0420003d04300420002d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$."
					else
																					//ls_Status_Load = "$$HEX34$$120438043404200010043a044204300420002d043b0435043a04420440043e043d043d044b043c04200031044b0442044c0420003d04350420003c043e04360435044204$$ENDHEX$$.  " + ls_Status_Load 
					end if
																					//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
					dw_list.SetItem(ll_row, "oper_info", ls_Status_Load)
																					//$$HEX12$$18042000340435043b04300435043c042000320438043404$$ENDHEX$$, $$HEX31$$470442043e0420003d0438044704350433043e042000320420004104420440043e043a04350420003d04350420003c0435043d044f043b043e0441044c04$$ENDHEX$$.
																					//dwcontrol.SetItemStatus ( long row, integer column,     dwbuffer dwbuffer, dwitemstatus status )
					dw_list.SetItemStatus( ll_row, 0, Primary!, NotModified! )
				else
																					// $$HEX29$$1f043e043b044c0437043e0432043004420435043b044c0420003e0442043c0435043d0438043b0420003e043f04350440043004460438044e04$$ENDHEX$$.
					EXIT
				end if	
			end if		
		CASE "$$HEX17$$180437043c0435043d04380442044c042000320438043404200010043a0442043004$$ENDHEX$$"	
			ls_status_load = ls_login +' '
			
																					//			select dbo.fn_get_flag_ecp_for_report (:ll_rep_id, 0) into :ls_flag_esp from (select 1) T using sqlca;
																					
																					
																					//SYBASE-13497 $$HEX11$$1c043e043b043e0447043d0438043a043e0432042000$$ENDHEX$$12.01.23 - 
			if ll_be_sign_elec = 1 then 										//$$HEX11$$4d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$
				if nvl(dw_list.object.sign_elec[ll_row],0) <> 1 then
																					// $$HEX18$$3f0440043e04320435044004380442044c0420003c043e0436043d043e0420003b043804$$ENDHEX$$
																					// ls_state = dw_list.object.rep_state[ll_row]
					if ls_state = 'N' and  ls_send_state = 'N'  then
																					//$$HEX9$$370430043f0438044104300442044c042000$$ENDHEX$$sign_elec
																					//$$HEX13$$35044904350420003f0440043e04320435044004380442044c04$$ENDHEX$$
						select   dbo.fn_get_flag_ecp_for_report (:ll_rep_id, 0) into : ls_flag_esp  from ais_report ar where ar.rep_id =:ll_rep_id;
						if left(ls_flag_esp,6)<>"ERROR!" then
							if  sqlca.sqlcode < 0 then
								ll_Rows_bad +=1
								ls_status_load += "$$HEX28$$1d04350420004304340430043b043e0441044c042000380437043c0435043d04380442044c042000320438043404200030043a0442043004$$ENDHEX$$"
								goto mmm
							end if
							
							dw_list.object.sign_elec[ll_row] = 1
							dw_list.object.doc_issue_place[ll_row] = ls_flag_esp  //SYBASE-18370 20260903 Gronskiy
							if dw_list.update() <> 1 then					// $$HEX14$$3c0435043d044f043504420420003c04350442043e0434043e043c04$$ENDHEX$$!
								sqlca.of_rollback()
								dw_list.SetItem(ll_row, "rep_state", dw_list.GetItemString(ll_row, "rep_state", Primary!, True))
								dw_list.SetItemStatus( ll_row, 0, Primary!, NotModified! )	
								ll_Rows_bad +=1
								ls_status_load += "$$HEX28$$1d04350420004304340430043b043e0441044c042000380437043c0435043d04380442044c042000320438043404200030043a0442043004$$ENDHEX$$"
							else
								sqlca.of_commit()
								ll_Rows_OK +=1
								ls_status_load += "$$HEX31$$120438043404200030043a04420430042000380437043c0435043d0435043d0420003d04300420002d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$"
							end if
						else
							ll_Rows_bad +=1
							ls_status_load += ls_flag_esp
						end if
					else
						ll_Rows_bad +=1
						ls_status_load += "$$HEX28$$1d04350432043e0437043c043e0436043d043e0420003f043e043c0435043d044f0442044c042000320438043404200030043a0442043004$$ENDHEX$$, $$HEX29$$41044204300442044304410420003e0442043f044004300432043b0435043d04200038043b04380420003d04350420003d043e0432044b043904$$ENDHEX$$"
					end if
				end if
			else 																	//$$HEX8$$310443043c04300436043d044b043904$$ENDHEX$$
				if nvl(dw_list.object.sign_elec[ll_row],0) <> 0 then
																					// $$HEX18$$3f0440043e04320435044004380442044c0420003c043e0436043d043e0420003b043804$$ENDHEX$$
																					//	ls_send_state = dw_list.object.send_state_look[ll_row]
					if ls_state = 'N'  then
																					//$$HEX9$$370430043f0438044104300442044c042000$$ENDHEX$$sign_elec
						dw_list.object.sign_elec[ll_row] = 0
						dw_list.object.doc_issue_place[ll_row] = ls_null //SYBASE-18370 20260903 Gronskiy
												
						if dw_list.update() <> 1 then
							sqlca.of_rollback()
							dw_list.SetItem(ll_row, "rep_state", dw_list.GetItemString(ll_row, "rep_state", Primary!, True))
							dw_list.SetItemStatus( ll_row, 0, Primary!, NotModified! )	
							ll_Rows_bad +=1
							ls_status_load += "$$HEX28$$1d04350420004304340430043b043e0441044c042000380437043c0435043d04380442044c042000320438043404200030043a0442043004$$ENDHEX$$"
						else
							sqlca.of_commit()
							ll_Rows_OK +=1
							ls_status_load += "$$HEX28$$120438043404200030043a04420430042000380437043c0435043d0435043d0420003d0430042000110443043c04300436043d044b043904$$ENDHEX$$"
						end if
					else
						ll_Rows_bad +=1
						ls_status_load += "$$HEX29$$1d04350432043e0437043c043e0436043d043e0420003f043e043c0435043d044f0442044c042000320438043404200030043a04420430042000$$ENDHEX$$,$$HEX15$$41044204300442044304410420003d04350420003d043e0432044b043904$$ENDHEX$$"
					end if
				end if
			end if
			
			//01.09.2025 - $$HEX1$$1404$$ENDHEX$$. $$HEX1$$1204$$ENDHEX$$. $$HEX8$$1a043e043b043e043c04380435044604$$ENDHEX$$. $$HEX10$$1e0431043d043e0432043b044f0435043c042000$$ENDHEX$$ID $$HEX35$$34043e0432043504400435043d043d043e0441044204380420003f043e0441043b043504200041043c0435043d044b0420003204380434043004200030043a04420430042000$$ENDHEX$$(SYBASE-17226)
			usp_dover_update(ll_rep_id) //SYBASE-18370 20260903 Gronskiy ($$HEX2$$41043c04$$ENDHEX$$. $$HEX9$$3f0440043e04460435043404430440044304$$ENDHEX$$)
			
			mmm:
																					//$$HEX9$$370430043f0438044104300442044c042000$$ENDHEX$$log
			if not (ls_status_load)  = '' then
				insert into ais_report_ecp_response_log (
					rep_id
					,register_datetime
					,status
					,errorMessage
					,errorSystem
					,cdpKey
					,errorCode
					,log_Message
					,id_response
					,status_new 
					,rep_state_new
				)
				values
				(
					:ll_rep_id
					,GetDate()
					,1
					,Left(:ls_Status_Load, 512)
					,'AIS ' + Left(:ls_action, 28)
					,suser_name()
					,0
					,substring(:ls_Status_Load, 513, 512)
					,NULL
					,NULL
					,:ls_state_new
				)
				using sqlca;
				if sqlca.sqlcode <> 0 then
					ls_error = sqlca.sqlerrtext
					sqlca.of_rollback()
					MessageBox("$$HEX22$$1e044804380431043a043004200041043e044504400430043d0435043d0438044f0420003b043e0433043004$$ENDHEX$$.", ls_error)
				else
					sqlca.of_commit()
				end if
			end if	
	
 		CASE ELSE
				MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX20$$1d0435043804370432043504410442043d0430044f0420003e043f04350440043004460438044f04$$ENDHEX$$") 
				EXIT
	END CHOOSE
	_end_choose:
	
	//SYBASE-17479
	If lb_custom_start Then 
		inv_log.uf_writelog('rep_id = ' + string(ll_rep_id) + ' ' +  "$$HEX8$$14043504390441044204320438043504$$ENDHEX$$: " + ls_action + ". $$HEX9$$2104420440043e043a043004200016212000$$ENDHEX$$" + string(ll_row) + " (" + string(ll_Current_row) + " $$HEX3$$380437042000$$ENDHEX$$" + string(ll_Selected) + ").")
		inv_log.uf_writelog(ls_Status_Load)
	End If
	ll_row = dw_list.GetSelectedRow(ll_row)
LOOP
																					//SYBASE-5826 2019-11-29  $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.
																					//$$HEX24$$1a043e043304340430042000460438043a043b0420003f043e042000370430043f04380441044f043c04200032042000$$ENDHEX$$DW $$HEX8$$37043004320435044004480451043d04$$ENDHEX$$:
//SYBASE-17479																					//1. $$HEX18$$33043004410438043c0420003f0440043e04330440043504410441042000310430044004$$ENDHEX$$;
If lb_custom_start = false Then 
	luo_progr.of_close()
	if isValid(luo_progr) then destroy luo_progr	
End If

																					// !!!! !!!!
																					// SYBASE-15840 $$HEX61$$1e0442043f044004300432043a04300420003e0434043d043e0433043e0420003f04380441044c043c0430042000410420003d04350441043a043e043b044c043a0438043c04380420003e04420447043504420430043c04380420003f043e0420003f0440043e04340430043204460430043c04200020002000$$ENDHEX$$ABogachenkov 27.12.2024
if ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' or ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$' and upperBound (lstr_1e) > 0 then
																					// $$HEX34$$18043d0444043e0440043c043004460438044f0420003f043e0420003e04420447043504420430043c0420003204200041044204400443043a0442044304400435042000$$ENDHEX$$str_one_email:
																					//	string	email			- email $$HEX10$$3f043e043b04430447043004420435043b044f04$$ENDHEX$$
																					//	string	subject		- $$HEX11$$420435043c04300420003f04380441044c043c043004$$ENDHEX$$
																					//	string	body			- $$HEX12$$420435043a044104420420003f04380441044c043c043004$$ENDHEX$$
																					// string   sending_status - $$HEX22$$41044204300442044304410420003e0442043f044004300432043a04380420003e0442044704350442043004$$ENDHEX$$
																					//	string	files[]		- $$HEX17$$4404300439043b044b042000410420003e04420447043504420430043c0438042000$$ENDHEX$$($$HEX4$$38043c044f042000$$ENDHEX$$+ $$HEX4$$3f04430442044c04$$ENDHEX$$)
																					//	string	file_name[]	- $$HEX12$$38043c0435043d04300420004404300439043b043e043204$$ENDHEX$$
																					//	string	dst_path[]	- $$HEX26$$3f04430442044c04200034043b044f04200041043e044504400430043d0435043d0438044f0420004404300439043b043e043204$$ENDHEX$$
																					//	long		row[]			- $$HEX18$$162120004104420440043e043a04380420003e0442044704350442043004200032042000$$ENDHEX$$dw
	
	for i=1 to upperBound (lstr_1e)
		lsa_sel_email = lsa_null
		lsa_sel_email[1] = lstr_1e[i].email
		lsa_sel_email[2] = ls_renins_email
		lsa_files4email = lstr_1e[i].files
		ls_Status_Load = lstr_1e[i].sending_status
		
		li_Ret = parent.uf_send_email (ls_mail_body, lstr_1e[i].subject, is_frommail, lsa_sel_email, lsa_files4email, ls_errors)
		if li_Ret <> 0 then
			ls_Status_Load += ' '+ ls_errors
			li_Ret = -1
			ll_sending_err += upperBound (lsa_files4email)
		else
			ll_reports_sent += upperBound (lsa_files4email)
																					// $$HEX26$$3a043e043f0438044004430435043c0420003e0442044704350442044b042000320420003a043004420430043b043e0433043804$$ENDHEX$$, $$HEX23$$43043a043004370430043d043d044b04350420003204200041043f044004300432043e0447043d0438043a043504$$ENDHEX$$
			li_Ret = parent.uf_copy_files (lstr_1e[i].files, lstr_1e[i].dst_path, lstr_1e[i].file_name, ll_mailtype, ls_errors)
			if li_Ret < 0 then ls_Status_Load += ' '+ ls_errors
		end if
		
		for j=1 to upperBound (lstr_1e[i].row)
			ll_row = lstr_1e[i].row[j]
			dw_list.object.oper_info[ll_row] = ls_Status_Load	 		//$$HEX11$$2d0442043e0420003f043e043b043504200032042000$$ENDHEX$$DW $$HEX40$$3d04430436043d043e04200042043e043b044c043a043e04200034043b044f04200038043d0444043e0440043c04300446043804380420003f043e043b044c0437043e0432043004420435043b044f04$$ENDHEX$$, $$HEX14$$410432044f04370438042000410420001104140420003d0435044204$$ENDHEX$$!
			ll_rep_id = dw_list.object.rep_id[ll_row]
			ls_state = dw_list.object.rep_state[ll_row]
			
			if li_Ret < 0 then
																					// $$HEX24$$31044b043b04300420003e044804380431043a04300420003f044004380420003e0442043f044004300432043a043504$$ENDHEX$$
				dw_list.SetItemStatus (ll_row, 0, Primary!, NotModified!)	//$$HEX10$$340435043b04300435043c042000320438043404$$ENDHEX$$, $$HEX34$$470442043e0420003d0438044704350433043e042000320420004104420440043e043a04350420003d04350420003c0435043d044f043b043e0441044c04090009000900$$ENDHEX$$
				ll_Rows_bad += 1												//$$HEX27$$2104420440043e043a04300420003e0431044004300431043e04420430043d0430042000410420003e044804380431043a043e043904$$ENDHEX$$
				
			else
																					// $$HEX17$$3e0442044704350442044b0420003e0442043f044004300432043b0435043d044b04$$ENDHEX$$
				dw_list.object.send_state[ll_row] = ls_send_state_new		// 'P' - $$HEX25$$3e0442043f044004300432043b0435043d0420003f044004350434043204300440043804420435043b044c043d044b043904$$ENDHEX$$, 'F' - $$HEX8$$380442043e0433043e0432044b043904$$ENDHEX$$
				dw_list.object.rep_full_name[ll_row] = lstr_1e[i].file_name[j]
				dw_list.object.send_path[ll_row] = lstr_1e[i].dst_path[j]
																					// $$HEX14$$340430044204300420003e0442043f044004300432043a0438042000$$ENDHEX$$ls_date4mail, $$HEX31$$30043b0433043e044004380442043c042000370430043f043e043b043d0435043d0438044f0420003e043f043804410430043d04200032044b0448043504$$ENDHEX$$
				if ls_action = '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$' then
					ls_text = ls_date4mail
				else
					ls_text = trim (nvl (dw_list.object.cdp_filial_id[ll_row], ''))
					if ls_text = '' or left (ls_text +'__', 2) = '_A' then
						ls_text = '_A'+ ls_date4mail
					else
						ls_text = left (ls_text + space(10), 10) + '_A'+ ls_date4mail
					end if
				end if
				dw_list.object.cdp_filial_id[ll_row] = ls_text
				
																					// !!!!!! !!!!  $$HEX33$$3f04380441044c043c043e042000410420003e04420447043504420430043c043804200043043604350420003e0442043f044004300432043b0435043d043e042000$$ENDHEX$$- $$HEX25$$3e0441043d043e0432043d0430044f042000370430043404300447043004200032044b043f043e043b043d0435043d043004$$ENDHEX$$. $$HEX26$$1c043e0436043d043e04200041043e044504400430043d044f0442044c042000380437043c0435043d0435043d0438044f042000$$ENDHEX$$
																					// $$HEX55$$4104400430043704430420003f043e0420003204410435043c0420003e04420447043504420430043c0420003804370420003f04380441044c043c043004200038043b04380420003f043e0420003a043004360434043e043c04430420003e044204340435043b044c043d043e04$$ENDHEX$$. $$HEX41$$1f043e043a04300420003f043e04200030043d0430043b043e043304380438042000410420003e0441043d043e0432043d043e04390420003204350442043a043e043904200031044304340435043c042000$$ENDHEX$$
																					// $$HEX30$$41043e044504400430043d044f0442044c0420003f043e0420003a043004360434043e043c04430420003e044204340435043b044c043d043e042000$$ENDHEX$$- $$HEX72$$3c0435043d044c0448043504200038043d0444043e0440043c04300446043804380420003f043e044204350440044f043504420441044f0420003204200041043b04430447043004350420003e044804380431043a0438042000380420003f0440043e044904350420003e044804380431043a04380420003e043104400430043104300442044b043204300442044c04$$ENDHEX$$
				
				if dw_list.update () <> 1 then
					ls_error = is_dberror
					sqlca.of_rollback() 										//$$HEX21$$1c044b0420003c0435043d044f0435043c0420003e0434043d0443042000370430043f04380441044c04$$ENDHEX$$, $$HEX5$$350441043b0438042000$$ENDHEX$$update $$HEX9$$3d04350420003f0440043e04480435043b04$$ENDHEX$$, $$HEX20$$42043e0420003e0442043a04300442044b043204300442044c0420003d0435044704350433043e04$$ENDHEX$$! $$HEX20$$100420004204300431043b04380446044b0420003204200042044004380433043304350440043504$$ENDHEX$$!!!
																					//$$HEX23$$170430043f043804480435043c042000420435043a044104420420003e044804380431043a043804200032042000$$ENDHEX$$DW,
					ls_Status_Load += "~r~n" + Left (ls_error, 1024)
					dw_list.object.oper_info[ll_row] = ls_Status_Load	
																					//$$HEX39$$3204350440043d0451043c04200041044204300440044b043504200037043d043004470435043d0438044f042000380437043c0435043d0451043d043d044b043c0420003f043e043b044f043c04$$ENDHEX$$
					dw_list.SetItem (ll_row, "send_state", dw_list.GetItemString (ll_row, "send_state", Primary!, True))
					dw_list.SetItem (ll_row, "rep_full_name", dw_list.GetItemString (ll_row, "rep_full_name", Primary!, True))
					dw_list.SetItem (ll_row, "send_path", dw_list.GetItemString (ll_row, "send_path", Primary!, True))
					dw_list.SetItem (ll_row, "cdp_filial_id", dw_list.GetItemString (ll_row, "cdp_filial_id", Primary!, True))
					dw_list.SetItemStatus (ll_row, 0, Primary!, NotModified!)				
				else
					sqlca.of_commit ()
					ll_Rows_OK += 1											//$$HEX25$$2104420440043e043a04300420003e0431044004300431043e04420430043d0430042000430441043f04350448043d043e04$$ENDHEX$$
					
																					// $$HEX22$$3e044204340435043b044c043d043e0420003e0431043d043e04320438043c0420003f043e043b0435042000$$ENDHEX$$cdp_filial_id varchar(32) $$HEX54$$140430044204430420003f044004350434043e0441044204300432043b0435043d0438044f042000380442043e0433043e0432043e0433043e0420003e0442044704350442043004200038043b043804200034043004420443042000380420003204400435043c044f042000$$ENDHEX$$
																					// $$HEX27$$3f044004350434043e0441044204300432043b0435043d0438044f04200041043e0433043b04300441043e04320430043d0438044f04$$ENDHEX$$, $$HEX1$$4204$$ENDHEX$$.$$HEX1$$3a04$$ENDHEX$$. $$HEX30$$340430043d043d043e04350420003f043e043b04350420003d04350420003e0431043d043e0432043b044f043504420441044f042000380437042000$$ENDHEX$$DW
					
					update ais_report set cdp_filial_id = :ls_text where rep_id = :ll_rep_id  ;
					if sqlca.sqlcode <> 0 then
						ls_error = sqlca.sqlerrtext
						sqlca.of_rollback()
																					// $$HEX35$$340430043d043d0430044f04200038043d0444043e0440043c043004460438044f042000320440043e043404350420003d0435043a04400438044204380447043d0430044f04$$ENDHEX$$, $$HEX35$$3f043e044d0442043e043c04430420003f0440043e04410442043e042000370430043f043804480435043c0420003e044804380431043a0443042000320420003b043e043304$$ENDHEX$$
						ls_Status_Load = Left (ls_Status_Load + " $$HEX6$$1e044804380431043a043004$$ENDHEX$$: " + ls_error, 1024)
						dw_list.object.oper_info[ll_row] = ls_Status_Load	
					else
						sqlca.of_commit()
					end if
				end if
																					// end $$HEX17$$3e0442044704350442044b0420003e0442043f044004300432043b0435043d044b04$$ENDHEX$$
			end if
																					// $$HEX12$$3b043e04330420003e043f04350440043004460438043804$$ENDHEX$$
			insert into ais_report_ecp_response_log 
					(rep_id, register_datetime, status, errorMessage, errorSystem, cdpKey, 
					 errorCode, log_Message, id_response, status_new, rep_state_new)
			values
					(:ll_rep_id, GetDate(), 1, Left(:ls_Status_Load, 512), 'AIS ' + :ls_action, suser_name(),
					 0, substring (:ls_Status_Load, 513, 512), NULL, NULL, :ls_state)
			using sqlca;
			if sqlca.sqlcode <> 0 then
				ls_error = sqlca.sqlerrtext
				sqlca.of_rollback()
				MessageBox ("$$HEX9$$1e044804380431043a043004200011041404$$ENDHEX$$", 'insert into ais_report_ecp_response_log: ~n'+ ls_error)
			else
				sqlca.of_commit ()
			end if
		next
	next
	lb_update=false	
end if
dw_list.setredraw( True )				// SYBASE-17782  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.  17.09.2025 $$HEX33$$14043b044f042000430441043a043e04400435043d0438044f0420003e0442043e04310440043004360435043d0438044f042000340430043d043d044b0445042000$$ENDHEX$$

																				//SYBASE-3334 PolusVl 04.05.2016
if ls_action = "$$HEX16$$12044b04320435044004380442044c0420004104420430044204430441042000$$ENDHEX$$~"$$HEX7$$1e043f043b043004470435043d04$$ENDHEX$$~" " and li_attach = 1  Then
	if IsValid(lds_attachment) Then
		if lds_attachment.RowCount() > 0 Then
			ls_mess = "$$HEX37$$18043d0444043e0440043c043004460438044f0420003f043e04200030043a04420430043c04200032042000410442043004420443044104350420001e043f043b043004470435043d04$$ENDHEX$$. $$HEX7$$21043f04380441043e043a042000$$ENDHEX$$- $$HEX14$$320420003f04400438043a04400435043f043b0435043d0438043804$$ENDHEX$$"
			ls_tema = "$$HEX23$$30043a0442044b04200032042000410442043004420443044104350420001e043f043b043004470435043d042000$$ENDHEX$$- " +  string( today(), "dd.mm.yyyy" ) + " " + string(now(), "hh:mm:ss")
			if uf_mail_attachment( ls_mess, ls_tema, lds_attachment, "P", ls_err ) < 0 Then Messagebox("$$HEX28$$1e044804380431043a04300420003f044004380420003e0442043f044004300432043a04350420003a0443044004300442043e0440044304$$ENDHEX$$", ls_err)
		end if
		destroy lds_attachment
	end if
end if
																					// SYBASE-17533 $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 26.08.2025  $$HEX38$$180441043a043b044e04470435043d043804350420003e044204470435044204300420003804370420004204300431043b04380446044b04200032044b043f043b0430044204200024042304$$ENDHEX$$
																					// SYBASE-17531 $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 05.09.2025  $$HEX40$$1f043e04320442043e0440043d043e043504200032043a043b044e04470435043d043804350420003e0442044704350442043004200032042000400435043504410442044004200011041e0421042104$$ENDHEX$$
IF esf_iin( ls_action, { "$$HEX32$$180441043a043b044e044704380442044c0420003804370420004004350435044104420440043004200032044b043f043b0430044204200011041e0421042104$$ENDHEX$$", "$$HEX35$$12043a043b044e044704380442044c0420003e044204470435044204200032042000400435043504410442044004200032044b043f043b0430044204200011041e0421042104$$ENDHEX$$" })  then  
	CLOSE proc_ais_boss;
	sqlca.AutoCommit = lb_AutoCommit 
End if

																					//SYBASE-3334 PolusVl 04.05.2016
IF ls_action = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$~"$$HEX10$$1f0440043e0431043b0435043c043d044b043504$$ENDHEX$$~" "  and li_attach = 1  Then
	if IsValid(lds_attachment) Then
		if lds_attachment.RowCount() > 0 Then
			ls_mess = "$$HEX40$$18043d0444043e0440043c043004460438044f0420003f043e04200030043a04420430043c04200032042000410442043004420443044104350420001f0440043e0431043b0435043c043d044b043504$$ENDHEX$$. $$HEX7$$21043f04380441043e043a042000$$ENDHEX$$- $$HEX14$$320420003f04400438043a04400435043f043b0435043d0438043804$$ENDHEX$$"
			ls_tema = "$$HEX26$$30043a0442044b04200032042000410442043004420443044104350420001f0440043e0431043b0435043c043d044b0439042000$$ENDHEX$$- " +  string( today(), "dd.mm.yyyy" ) + " " + string(now(), "hh:mm:ss")
			if uf_mail_attachment( ls_mess, ls_tema, lds_attachment, "E", ls_err ) < 0 Then Messagebox("$$HEX28$$1e044804380431043a04300420003f044004380420003e0442043f044004300432043a04350420003a0443044004300442043e0440044304$$ENDHEX$$", ls_err)
		end if
		destroy lds_attachment
	end if
end if

if lb_need_request then
	DECLARE usp_handconfirm PROCEDURE FOR dbo.usp_for_hand_confirm_act  
	 @rep_id = :ll_rep_id;
	sqlca.AutoCommit = TRUE
	EXECUTE usp_handconfirm;
	sqlca.AutoCommit = false
//		close usp_handconfirm;
	lb_need_request = false
end if	

if isValid(lnv_golden) then 
	choose case ls_action
		case "$$HEX21$$12044b0432043e04340420003e0442044704350442043e0432042000320420004404300439043b044b04$$ENDHEX$$", "$$HEX15$$1f043504470430044204300442044c0420003e0442044704350442044b04$$ENDHEX$$", "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF", "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel", &
			  '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$', '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$', &
			  '$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$'
			if isValid(lnv_golden.inv_oleobject) then
																					//2. $$HEX19$$370430043a0440043e0435043c0420003f04400438043b043e04360435043d04380435042000$$ENDHEX$$Excel, $$HEX31$$3404300431044b0420003d04350420003704300441043e0440044f043b0420003e043d0420003f0430043c044f0442044c0420003a043e043c043f043004$$ENDHEX$$; 
																					//$$HEX8$$1a043e043c0430043d04340430042000$$ENDHEX$$destroy lnv_golden $$HEX15$$4d0442043e0433043e0420003d0435042000340435043b04300435044204$$ENDHEX$$.
				lnv_golden.inv_oleobject.Quit()
			end if
	end choose
	destroy lnv_golden
end if
																					//$$HEX34$$17043404350441044c042000340435043b0430044e044204200041043e044504400430043d0435043d04380435042000380437043c0435043d0438043904200032042000$$ENDHEX$$DW $$HEX16$$34043b044f04200032044104350445042000370430043f043804410435043904$$ENDHEX$$, 
																					//$$HEX13$$34043b044f042000340435043904410442043204380439042000$$ENDHEX$$"$$HEX21$$12044b0432043e04340420003e0442044704350442043e0432042000320420004404300439043b044b04$$ENDHEX$$", "$$HEX15$$1f043504470430044204300442044c0420003e0442044704350442044b04$$ENDHEX$$", "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF", "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel"
																					//$$HEX15$$4d0442043e04200043043604350420003d04350420003d04300434043e04$$ENDHEX$$. $$HEX6$$1c04350442043e0434042000$$ENDHEX$$update $$HEX30$$430436043504200032044b043f043e043b043d0435043d04200034043b044f0420003a043004360434043e0439042000370430043f04380441043804$$ENDHEX$$.
if lb_update then
	if 1 <> dw_list.event pfc_update(true, false) then
		ls_error = sqlca.sqlerrtext
		sqlca.of_rollback()
		MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX25$$1e044804380431043a043004200041043e044504400430043d0435043d0438044f042000340430043d043d044b0445042000$$ENDHEX$$~r" + ls_error)
		lb_retrieve = FALSE
	else
		sqlca.of_commit()
		lb_retrieve = TRUE
	end if
end if

																					//GarbageCollect()  //SYBASE-13497 $$HEX11$$1c043e043b043e0447043d0438043a043e0432042000$$ENDHEX$$12.01.23 $$HEX13$$410435043b0420003d0430042000450432043e04410442043004$$ENDHEX$$, $$HEX16$$3204200041043c044b0441043b043504200032042000450432043e0441044204$$ENDHEX$$
choose case ls_action
	case "$$HEX21$$12044b0432043e04340420003e0442044704350442043e0432042000320420004404300439043b044b04$$ENDHEX$$", "$$HEX15$$1f043504470430044204300442044c0420003e0442044704350442044b04$$ENDHEX$$", "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF", "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel", "$$HEX37$$1f0440043e04320435044004380442044c04200010043a0442044b0420003d04300420003f044004380437043d0430043a0420002d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$", &
		  "$$HEX17$$180437043c0435043d04380442044c042000320438043404200010043a0442043004$$ENDHEX$$", '$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$', "$$HEX32$$180441043a043b044e044704380442044c0420003804370420004004350435044104420440043004200032044b043f043b0430044204200011041e0421042104$$ENDHEX$$",  "$$HEX35$$12043a043b044e044704380442044c0420003e044204470435044204200032042000400435043504410442044004200032044b043f043b0430044204200011041e0421042104$$ENDHEX$$"
																					// SYBASE-17698  $$HEX28$$14043e0431043004320438043b0420003c043e044204380432043004460438043e043d043d044b043504200030043a0442044b0420002000$$ENDHEX$$ABogachenkov 20.08.2025
																					//$$HEX33$$14043b044f0420004d0442043804450420003e043f0435044004300446043804390420003d04350420003d04300434043e042000340435043b04300442044c042000$$ENDHEX$$pfc_retrieve()
																					//$$HEX47$$1f04430441043a043004390420003f043e043b044c0437043e0432043004420435043b044c0420003f043e0441043c043e04420440043804420420003d0430042000340435043b043e042000400443043a042000410432043e0438044504$$ENDHEX$$.
																					//ll_Rows_OK 	//$$HEX24$$2104420440043e043a0420003e0431044004300431043e04420430043d043e042000430441043f04350448043d043e04$$ENDHEX$$
																					//ll_Rows_bad	//$$HEX26$$2104420440043e043a0420003e0431044004300431043e04420430043d043e042000410420003e044804380431043a043e043904$$ENDHEX$$
		//SYBASE-17479
		If lb_custom_start = false Then 
			MessageBox("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$.", "$$HEX9$$140435043904410442043204380435042000$$ENDHEX$$'" + ls_action + "' $$HEX9$$37043004320435044004480435043d043e04$$ENDHEX$$!~r~n" + &
													"~r~n$$HEX28$$10043a0442043e04320420003e0431044004300431043e04420430043d043e042000430441043f04350448043d043e042000200020002000$$ENDHEX$$= " + string(ll_Rows_OK) + &
													"~r~n$$HEX28$$10043a0442043e04320420003e0431044004300431043e04420430043d043e042000410420003e044804380431043a043e04390420002000$$ENDHEX$$= " + string(ll_Rows_bad))
		Else
																
			inv_log.uf_writelog	(string(datetime(Today()),'dd-mm-yy hh:mm:ss') + ' ' + "$$HEX9$$140435043904410442043204380435042000$$ENDHEX$$'" + ls_action + "' $$HEX9$$37043004320435044004480435043d043e04$$ENDHEX$$!~r~n" + &
													"~r~n$$HEX28$$10043a0442043e04320420003e0431044004300431043e04420430043d043e042000430441043f04350448043d043e042000200020002000$$ENDHEX$$= " + string(ll_Rows_OK) + &
													"~r~n$$HEX28$$10043a0442043e04320420003e0431044004300431043e04420430043d043e042000410420003e044804380431043a043e04390420002000$$ENDHEX$$= " + string(ll_Rows_bad)	)						
		End If
													
	case '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$', '$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$'
																				// SYBASE-15840  ABogachenkov	26.12.2024	$$HEX58$$1e0442043f044004300432043a04300420003e0434043d043e0433043e0420003f04380441044c043c0430042000410420003d04350441043a043e043b044c043a0438043c04380420003e04420447043504420430043c04380420003f043e0420003f0440043e04340430043204460430043c04$$ENDHEX$$
		MessageBox ("$$HEX14$$21043f04380441043e043a0420003e0442044704350442043e043204$$ENDHEX$$.", "$$HEX11$$20043504370443043b044c044204300442044b042000$$ENDHEX$$'" + ls_action + "':~r~n" + &
													"~r~n$$HEX31$$1e0431044004300431043e04420430043d043e0420003e0442044704350442043e0432042000430441043f04350448043d043e0420002000200020002000$$ENDHEX$$=  " + string (ll_Rows_OK) + &
													"~r~n$$HEX31$$1e0431044004300431043e04420430043d043e0420003e0442044704350442043e0432042000410420003e044804380431043a043e043904200020002000$$ENDHEX$$=  " + string (ll_Rows_bad) + &
													"~r~n~r~n$$HEX22$$1e0442043f044004300432043b0435043d043e0420003e0442044704350442043e04320420003d0430042000$$ENDHEX$$email    =  " + string (ll_reports_sent) + &
													"~r~n$$HEX22$$1d04350420003e0442043f044004300432043b0435043d043e0420003e0442044704350442043e0432042000$$ENDHEX$$($$HEX6$$3e044804380431043a043804$$ENDHEX$$) =  " + string (ll_sending_err)	)
	case else
		if lb_retrieve then dw_list.event pfc_retrieve()
end choose

dw_list.ScrollToRow(ll_last_row)

																			//w_frame_ag.SetMicroHelp("$$HEX17$$12044b043f043e043b043d044f044e04200034043504390441044204320438043504$$ENDHEX$$: " + ls_action + ". $$HEX21$$1e043104400430043104300442044b04320430044e0420004104420440043e043a044304200016212000$$ENDHEX$$" + string(ll_row) + " (" + string(ll_row) + " $$HEX3$$380437042000$$ENDHEX$$" + string(ll_Selected) + ")")

return 0

end event

type cbx_dvou from checkbox within u_report_list
boolean visible = false
integer x = 4027
integer y = 640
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
boolean lefttext = true
end type

event clicked; 
 gb_dvou.visible = this.checked
 rb_old.visible = this.checked
 rb_30.visible = this.checked
 rb_72.visible = this.checked
 this.bringtotop = true
end event

type st_copy from statictext within u_report_list
integer x = 4229
integer y = 468
integer width = 466
integer height = 52
boolean bringtotop = true
integer textsize = -8
integer weight = 700
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = "$$HEX15$$1a043e043f043804390420003d04300420003f0435044704300442044c04$$ENDHEX$$"
alignment alignment = right!
boolean focusrectangle = false
end type

type em_copy from editmask within u_report_list
integer x = 4727
integer y = 456
integer width = 210
integer height = 80
integer taborder = 50
boolean bringtotop = true
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
string text = "2"
alignment alignment = center!
borderstyle borderstyle = stylelowered!
string mask = "#"
boolean spin = true
double increment = 1
string minmax = "1~~10"
end type

type cbx_group from checkbox within u_report_list
integer x = 4009
integer y = 564
integer width = 928
integer height = 64
boolean bringtotop = true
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
boolean lefttext = true
end type

type cb_filter from u_cb_applyfilter within u_report_list
integer x = 4567
integer y = 4
integer width = 402
integer height = 116
integer taborder = 10
boolean bringtotop = true
integer weight = 400
fontcharset fontcharset = russiancharset!
string text = "      $$HEX5$$1d043004390442043804$$ENDHEX$$"
boolean default = true
boolean ib_closeparentwindow = false
end type

event clicked;long	ll_row
datawindowchild ldw_period
string	ls_dataobject

string ls_com_type, ls_filter_agent
boolean		lb_debug
boolean		lb_autocommit
datastore 	lds_result
long			ll_rowcount, ll_fullinfo_cnt
decimal		ld_company_id
decimal		ld_rep_id
decimal		ld_entity_id
integer		li_group, li_flag_external, li_include_storno
string			ls_user_rep_number
integer		li_debug
window		lwnd_result
datetime 	ldt_date_1
/////////////////////////////////////////////////////////////
//$$HEX19$$12043804340438043c043e04410442044c0420004d043b0435043c0435043d04420430042000$$ENDHEX$$cbx_debug.checked $$HEX26$$32043a043b044e04470430043504420441044f042000320420003a043e043d0441044204400443043a0442043e04400435042000$$ENDHEX$$u_report_list 
//$$HEX23$$42043e043b044c043a043e04200034043b044f0420004d0442043804450420001b043e04330438043d043e043204$$ENDHEX$$: SerdyAn, KutyrEk
lb_debug = cbx_debug.checked	// $$HEX38$$150441043b04380420003f044204380447043a043004200040043504360438043c04300420003e0442043b04300434043a043804200043044104420430043d043e0432043b0435043d043004$$ENDHEX$$, $$HEX41$$42043e04200032043a043b044e044704300435043c042000430447043004410442043a04380420003a043e0434043004200034043b044f0420004d0442043e0433043e04200040043504360438043c043004$$ENDHEX$$.
if lb_debug then
	MessageBox('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!', "$$HEX21$$12043a043b044e04470451043d04200040043504360438043c0420003e0442043b04300434043a043804$$ENDHEX$$.")
end if
//
/*
lb_debug = cbx_debug.checked	// $$HEX38$$150441043b04380420003f044204380447043a043004200040043504360438043c04300420003e0442043b04300434043a043804200043044104420430043d043e0432043b0435043d043004$$ENDHEX$$, $$HEX41$$42043e04200032043a043b044e044704300435043c042000430447043004410442043a04380420003a043e0434043004200034043b044f0420004d0442043e0433043e04200040043504360438043c043004$$ENDHEX$$.
if lb_debug then

	// $$HEX8$$21043e0437043404300435043c042000$$ENDHEX$$datastore $$HEX22$$4104200040043504370443043b044c0442043004420430043c04380420004004300441044704350442043004$$ENDHEX$$, $$HEX28$$3e043d043e04200020003f043e044104420440043e0435043d043e0420003d04300420003f0440043e044604350434044304400435042000$$ENDHEX$$usp_generate_report_2013,
	// $$HEX47$$320420003a043e0442043e0440043e043904200032044b043f043e043b043d044f043504420441044f0420003f0440043e044604350434044304400430042000330435043d04350440043004460438043804200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$.
	// $$HEX13$$12043e0437043204400430044904300435043c044b0439042000$$ENDHEX$$recordset - $$HEX26$$40043504370443043b044c0442043004420420004004300431043e0442044b0420003f0440043e04460435043404430440044b04$$ENDHEX$$
	//----------------------------------------------------------------------------------------------------------------------------
	lds_result = CREATE datastore
	lds_result.DataObject =  'd_ds_generate_report_result'
	lds_result.SetTransObject(sqlca)
	
	// $$HEX26$$21043e044504400430043d044f0435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit	//$$HEX39$$2d0442043e04200031044b043b043e0420004104340435043b0430043d043e04200032042000410430043c043e043c0420003d043004470430043b0435042000440443043d043a04460438043804$$ENDHEX$$.
	lb_autocommit = sqlca.AutoCommit
	sqlca.AutoCommit = TRUE
	
	//ld_company_id = dw_filter.getitemdecimal( 1, "our_subj_id")
	ld_company_id = -1
	li_group = -1
	ld_rep_id = -1
	ls_user_rep_number = ""
	li_include_storno = 0
	li_flag_external = 0
	li_debug = 44
	//sqlca.usp_get_trancount( ld_trancount)
	
	// $$HEX26$$21043e04310441044204320435043d043d043e042000330435043d04350440043004460438044f04200030043a0442043e043204$$ENDHEX$$-$$HEX8$$3e0442044704350442043e0432042000$$ENDHEX$$($$HEX24$$32044b043f043e043b043d044f043504420441044f042000320420003f0440043e044604350434044304400435042000$$ENDHEX$$usp_generate_report_2013 $$HEX4$$34043b044f042000$$ENDHEX$$lds_result (d_ds_generate_report_result)
	// $$HEX57$$2204400430043d04370430043a04460438044f0420003e0442043a0440044b04320430043504420441044f04200038042000370430043a0440044b04320430043504420441044f042000320420004504400430043d0438043c043e04390420003f0440043e04460435043404430440043504$$ENDHEX$$.
	
	ll_rowcount = lds_result.Retrieve(ld_company_id, li_group, ld_rep_id, ls_user_rep_number, li_include_storno, li_flag_external, li_debug, 0)
	
	//execute dbo.usp_generate_report_2013
	//@our_subj_id, 			numeric(10, 0)				ld_company_id				-- ID $$HEX21$$3a043e043c043f0430043d043804380420003f043e04200043043c043e043b04470430043d0438044e04$$ENDHEX$$
	//@grouping, 				int = 0,                     	li_group						-- $$HEX15$$220438043f0420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$:
	//@rep_id, 					numeric(10, 0) = NULL	ld_rep_id						-- ID  $$HEX20$$410443044904350441044204320443044e044904350433043e0420003e0442044704350442043004$$ENDHEX$$, $$HEX30$$320420003a043e0442043e0440044b043904200031044304340443044204200034043e043104300432043b0435043d044b0420001a04120420002000$$ENDHEX$$($$HEX12$$42043e043b044c043a043e04200034043b044f0420002000$$ENDHEX$$@grouping = 0)
	//@user_rep_number		varchar(32) = NULL		ls_user_rep_number		-- $$HEX12$$1d043e043c043504400420003e0442044704350442043004$$ENDHEX$$, $$HEX23$$37043004340430043d043d044b04390420003f043e043b044c0437043e0432043004420435043b0435043c042000$$ENDHEX$$($$HEX12$$42043e043b044c043a043e04200034043b044f0420002000$$ENDHEX$$@grouping = 3)
	//@include_storno			int = 1						1                 				-- $$HEX43$$3f044004380437043d0430043a042000200032043a043b044e04470435043d0438044f0420003204200030043a0442044b042000410442043e0440043d04380440043e04320430043d043d044b04450420001a041204$$ENDHEX$$
	//@flag_external			int = 0                   		li_flag_external				-- $$HEX37$$3f044004380437043d0430043a042000370430043f043e043b043d0435043d0438044f0420003d043e043c043504400430042000380420003404300442044b04200030043a0442043004$$ENDHEX$$. SYBASE-7122 2020-09-29 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 
	//@debug 					int = NULL                     0								-- $$HEX5$$20043504360438043c04$$ENDHEX$$: $$HEX8$$3e0442043b04300434043a0438042000$$ENDHEX$$@debug = 1; NULL $$HEX4$$38043b0438042000$$ENDHEX$$0 - $$HEX13$$4004300431043e04470438043904200040043504360438043c04$$ENDHEX$$; 55 - $$HEX32$$3004320442043e043c043004420438044704350441043a0430044f042000330435043d04350440043004460438044f0420003e0442044704510442043e043204$$ENDHEX$$.
	//@spid 						int = NULL                     Null							-- $$HEX25$$22043e043b044c043a043e04200034043b044f04200040043504360438043c04300420003e0442043b04300434043a043804$$ENDHEX$$, $$HEX9$$37043d043004470435043d04380435042000$$ENDHEX$$@spid $$HEX37$$3c043e0436043d043e0420003f043504400435043404300442044c042000470435044004350437042000320445043e0434043d043e04390420003f043004400430043c04350442044004$$ENDHEX$$, $$HEX12$$38043d04300447043504200031043504400451043c042000$$ENDHEX$$@@SPID

	//----------------------------------------------------------------------------------------------------------------------------
	// $$HEX23$$1e0442043e04310440043004360435043d0438043504200040043504370443043b044c044204300442043e043204$$ENDHEX$$
	//----------------------------------------------------------------------------------------------------------------------------
	OpenWithParm ( lwnd_result, lds_result, "w_generate_report_result" )
	// Retrieve $$HEX68$$41043f04380441043a04300420001a041204200032044b043f043e043b043d044f043504420441044f04200042043e043b044c043a043e04200034043b044f04200041043b044304470430044f04200041043e043704340430043d0438044f04200045043e0442044f04200031044b0420003e0434043d043e0433043e04200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$
	
	//if ll_rowcount > 0 then 
	//	IF lds_result.Find("NOT IsNull(rep_id) ", 1, ll_rowcount) > 0 THEN	cb_filter.post event clicked()
	//END IF

	sqlca.AutoCommit = lb_autocommit
	if IsValid(lds_result) then destroy lds_result
	return 0
end if	
*/
/////////////////////////////////////////////////////////////

dw_filter.AcceptText()
ls_com_type = dw_filter.GetItemString(1, "com_type")
is_filter_dep =''

//cb_show_agr.visible = false  // SYBASE-17221  $$HEX29$$14043e044004300431043e0442043a043004200038043d044204350440044404350439044104300420003e0442044704350442043e0432042000$$ENDHEX$$($$HEX18$$3c043e044204380432043004460438043e043d043d044b043504200030043a0442044b04$$ENDHEX$$) ABogachenkov 18.07.2025
//p_9.visible = false

//SUPRT-9777 $$HEX60$$230431044004300442044c0420003e044804380431043a044304200032044b0433044004430437043a04380420003e044204470435044204300420003f043e0420003a043e043d04410443043b044c0442043004460438043e043d043d044b043c04200030043a04420430043c0420002000200020002000$$ENDHEX$$ABogachenkov  06.06.2024
// ldt_date_1 $$HEX16$$3d0435042000380441043f043e043b044c04370443043504420441044f042000$$ENDHEX$$- $$HEX7$$4304310438044004300435043c04$$ENDHEX$$
//
//ldt_date_1 = dw_filter.GetItemDateTime(1, "generate_date_from")
//ldt_date_1 = dw_filter.GetItemDateTime(1, "generate_date_to")
//  <<--

///////////////////////////////////////////////////////
////AIS-160
///////////////////////////////////////////////////////
//if ls_com_type = 'A'  then 
//	if nvl(dw_filter.object.agent_type[1],'') <>'' then
//		ls_filter_agent = "if(isNull(agent_type),'',agent_type)='"+nvl(dw_filter.object.agent_type[1],'') +"'"
//	else
//		ls_filter_agent = ''
//	end if	
//else
//	if is_filter_agent <> '' then
//		dw_filter.object.agent_type[1] = ''
//		ls_filter_agent = ''
//	end if
//end if	
//
//if ls_filter_agent <> is_filter_agent then
//	dw_list.setfilter( ls_filter_agent )
//	dw_list.filter( )
//	is_filter_agent  = ls_filter_agent
//end if
/////////////////////////////////////////////////////////////

ib_open_period = FALSE
cb_action.enabled = FALSE
//cb_req.enabled = FALSE
if dw_filter.GetChild("period_id", ldw_period) = 1 then
	ll_row = ldw_period.GetRow()
	if ldw_period.GEtItemDecimal(ll_row, "period_state_id") <>5 then		// $$HEX18$$41044204300442044304410420003e0442043b043804470435043d0420003e0442042000$$ENDHEX$$"$$HEX6$$170430043a0440044b044204$$ENDHEX$$"
		ib_open_period = TRUE
		if (gnv_app.ib_admin_role   or gnv_app.ib_operator_role or gnv_app.ib_b2b_role) then 
			cb_action.enabled = not gnv_app.ib_cb_audit //TRUE SYBASE-19378
			//if gnv_app.ib_admin_role   or gnv_app.ib_operator_role then cb_req.enabled = TRUE
		end if
	end if
end if
ib_open_period = TRUE
cb_action.enabled = not gnv_app.ib_cb_audit //TRUE SYBASE-19378

if (gnv_app.ib_admin_role   or gnv_app.ib_operator_role or gnv_app.ib_b2b_role) then 
	cb_action.enabled = not gnv_app.ib_change_for_cb //TRUE - SYBASE-19378
//	if gnv_app.ib_admin_role   or gnv_app.ib_operator_role or  & 
//		(not (gnv_app.ib_admin_role   or gnv_app.ib_operator_role ) and gnv_app.ib_b2b_role  and gnv_app.ib_region_role  )  then 
//		cb_req.enabled = TRUE
//	END IF
end if

//<!-- SYBASE-9039
long ll_from_broker_ref
string ls_sql
If dw_filter.rowcount() > 0 Then 
	sqlca.autocommit = true
	ll_from_broker_ref = long(dw_filter.object.from_broker_ref[1])
	If ll_from_broker_ref  = 1 Then
		ls_sql = 'create table #tmp_from_broker_ref(c int null)'
		execute immediate :ls_sql;
		If sqlca.sqlcode <> 0 Then
			MessageBox('$$HEX6$$1e044804380431043a043004$$ENDHEX$$', sqlca.sqlerrtext)
		End If 	
	End If	
	sqlca.autocommit = false
End If
//-->

//SYBASE-17479 20250909 Gronskiy
If gnv_app.ib_custom_start Then 
	return super::event clicked()
End If

// SYBASE-14307 $$HEX48$$14043e04310430043204380442044c0420003e043304400430043d043804470435043d043804350420003d043004200032043e0437043c043e0436043d044b04390420003404380430043f04300437043e043d04200034043004420420002000$$ENDHEX$$ABogachenkov 06.06.2024		-->>
// $$HEX7$$320420003f043e043b0435042000$$ENDHEX$$ID $$HEX68$$3e044204470435044204300420003f043504400435043404300435043c0420003e043304400430043d043804470435043d043804350420003d04300420003a043e043b043804470435044104420432043e0420004104420440043e043a042000410420003f043e043b043d043e043904200038043d0444043e0440043c0430044604380435043904$$ENDHEX$$

if dw_filter.dataobject = 'd_report_filter_new' &
   and not (dw_filter.object.rep_id_yes[1] = -99 or dw_filter.object.rep_id_yes[1] > 0) then
	// $$HEX24$$350441043b04380420003d04350420003f043e04380441043a0420003f043e04200041043f04380441043a0443042000$$ENDHEX$$id $$HEX23$$3804370420004404300439043b0430042000380420003d04350420003f043e04380441043a0420003f043e042000$$ENDHEX$$ID $$HEX6$$3e0442044704350442043004$$ENDHEX$$
	
	ll_fullinfo_cnt = nvl (dw_filter.object.fullinfo_cnt[1], 100)
	if ll_fullinfo_cnt < 0 or ll_fullinfo_cnt = 99 then ll_fullinfo_cnt=100
	
	dw_filter.object.rep_id_yes[1] = -1 * ll_fullinfo_cnt
end if
//  <<--
dw_list.setredraw( False )				// SYBASE-17782  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.  17.09.2025 $$HEX33$$14043b044f042000430441043a043e04400435043d0438044f0420003e0442043e04310440043004360435043d0438044f042000340430043d043d044b0445042000$$ENDHEX$$
SUPER::post event clicked()
//return super::event clicked()

// $$HEX32$$470438044104420438043c0420003f044004380437043d0430043a0420003f043e04380441043a04300420003f043e04200041043f04380441043a0443042000$$ENDHEX$$id $$HEX14$$3f043e0441043b04350420003704300433044004430437043a043804$$ENDHEX$$
// SYBASE-13857	$$HEX24$$1f043e04380441043a0420003e0442044704350442043e04320420003f043e04200041043f04380441043a0443042000$$ENDHEX$$id  ABogachenkov  20240301
if dw_filter.object.rep_id_yes[1] < -1 then parent.post event ue_load_id_list_clear99 ()		
dw_list.Post setredraw( True )				// SYBASE-17782  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.  17.09.2025 $$HEX33$$14043b044f042000430441043a043e04400435043d0438044f0420003e0442043e04310440043004360435043d0438044f042000340430043d043d044b0445042000$$ENDHEX$$
end event

event constructor;call super::constructor;idw_parent = dw_filter
end event

type p_1 from picture within u_report_list
integer x = 4594
integer y = 24
integer width = 73
integer height = 64
boolean bringtotop = true
boolean enabled = false
boolean originalsize = true
string picturename = "Find!"
boolean focusrectangle = false
end type

type dw_filter from u_dw within u_report_list
event ue_filter_period ( )
event ue_change_company ( decimal ad_company_id )
event ue_change_entity_id ( )
event ue_close_popup ( )
event ue_change_popup ( popup_info anv_info )
integer x = 14
integer y = 4
integer width = 4567
integer height = 780
integer taborder = 40
string dataobject = "d_report_filter_new"
boolean vscrollbar = false
boolean border = false
boolean livescroll = false
boolean ib_isupdateable = false
end type

event ue_filter_period();//---------------------------------------------------------------------------------
// SYBASE-3906 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$, 10.01.2017
//  $$HEX30$$140430043d043d043e043504200041043e0431044b0442043804350420003d0438043a043e043c04430420003d04350420003d04430436043d043e04$$ENDHEX$$!!!
//---------------------------------------------------------------------------------
datawindowchild ldw_period
string				 ls_com_type
long				 ll_period_id

if this.getrow() <= 0 then return 
SetNull(ll_period_id)
ls_com_type = this.GetItemString(1, "com_type")
	
if this.GetChild("period_id", ldw_period) = 1 then
	ldw_period.SetFilter("period_type = '" + ls_com_type + "' or period_id = -1")
	ldw_period.Filter()
	ldw_period.Sort()
	if ldw_period.rowcount() > 0 then 	ll_period_id =  ldw_period.GetItemDecimal(1, "period_id")
end if

	
// SYBASE-3906 $$HEX14$$170430043a043e043c043c0435043d0442043004400435043d043e04$$ENDHEX$$. $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$, 10.01.2017
//this.ClearValues(	"rep_com_type")
//
//this.SetValue("rep_com_type", 1, '($$HEX3$$320441043504$$ENDHEX$$)~t%')
//if ls_com_type = 'A' then
//	this.SetValue("rep_com_type", 2, '$$HEX38$$32043e0437043d0430043304400430043604340435043d043804350420003e04440438044604380430043b044c043d043e0433043e0420003f043e0441044004350434043d0438043a043004$$ENDHEX$$~t0')
//	this.SetValue("rep_com_type", 3, '$$HEX40$$32043e0437043d0430043304400430043604340435043d043804350420003d0435043e04440438044604380430043b044c043d043e0433043e0420003f043e0441044004350434043d0438043a043004$$ENDHEX$$~t1')
//	this.SetValue("rep_com_type", 4, '$$HEX5$$1e042104100413041e04$$ENDHEX$$+~t2')
//elseif ls_com_type = 'B' then
//	this.SetValue("rep_com_type", 2, '$$HEX38$$32043e0437043d0430043304400430043604340435043d043804350420003e04440438044604380430043b044c043d043e0433043e0420003f043e0441044004350434043d0438043a043004$$ENDHEX$$~t0')
//	this.SetValue("rep_com_type", 3, '$$HEX27$$32043e0437043d0430043304400430043604340435043d043804350420003a043e043d04410443043b044c04420430043d0442043004$$ENDHEX$$~t3')
//	this.SetValue("rep_com_type", 4, '$$HEX40$$32043e0437043d0430043304400430043604340435043d043804350420003d0435043e04440438044604380430043b044c043d043e0433043e0420003f043e0441044004350434043d0438043a043004$$ENDHEX$$~t1')
//	this.SetValue("rep_com_type", 5, '$$HEX4$$440438043a044104$$ENDHEX$$. $$HEX15$$1a04120420003a043e043d04410443043b044c04420430043d0442043004$$ENDHEX$$~t4')    // SYBASE-261 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 22.06.2011
//elseif ls_com_type = 'S' then
//	this.SetValue("rep_com_type", 2, '$$HEX23$$32043e0437043d0430043304400430043604340435043d043804350420003f0440043e0434043004320446043004$$ENDHEX$$~t0')
//	this.SetValue("rep_com_type", 3, '$$HEX20$$3c043e044204380432043004460438044f0420003c0435043d04350434043604350440043e043204$$ENDHEX$$~t1')
//end if
//this.SetItem(1, "rep_com_type", '0')
this.SetItem(1, "period_id", ll_period_id)

end event

event ue_change_company(decimal ad_company_id);datawindowchild  	 ldw_period, ldw_dep, ldw_agent, ldw_broker, ldw_sale
string ls_com_type
	
ls_com_type = this.GetItemString(1, "com_type")
if ls_com_type = 'E' then ls_com_type = 'S'

//	SYBASE-3906 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$, 10.01.2017 $$HEX14$$170430043a043e043c043c0435043d0442043004400435043d043e04$$ENDHEX$$
//if this.GetChild("period_id", ldw_period) = 1 then
//	ldw_period.SetTransObject(sqlca)
//	ldw_period.Retrieve(ad_company_id)
//	
//	ldw_period.SetFilter("period_type = '" + ls_com_type + "' or  period_type = '%'")
//	ldw_period.Filter()
//	ldw_period.Sort()
//	if ldw_period.rowcount() > 0 then 	this.SetItem(1, "period_id",  ldw_period.GetItemDecimal(1, "period_id"))
//
//end if

if this.GetChild("dep_id", ldw_dep) = 1 then
	ldw_dep.SetTransObject(sqlca)
	sqlca.AutoCommit = TRUE
	ldw_dep.Retrieve(ad_company_id)
	sqlca.AutoCommit = FALSE
end if

// SYBASE-107 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 16.05.2011
if this.GetChild("entity_id", ldw_agent) = 1 then
	ldw_agent.SetTransObject(sqlca)
	ldw_agent.Retrieve(ad_company_id,  '%')
	
	//	ldw_agent.SetFilter("com_type = '%' or com_type = '" + ls_com_type + "'")
	ldw_agent.SetFilter(is_entity_filter) // SYBASE-3906.  
	ldw_agent.Filter()
	
	ldw_agent.Sort()
end if


end event

event ue_change_entity_id();	this.SetItem(1, "mid_name", this.Describe("Evaluate('LookupDisplay(entity_id)', 1)"))
end event

event ue_close_popup();is_multi_select = ''
end event

event ue_change_popup(popup_info anv_info);//-----------------------------------------------------------------------------------------------------------------------------------
// SYBASE-3906 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 10.01.2017
// $$HEX44$$21043e0431044b04420438043504200032044b0437044b04320430043504420441044f042000340438043d0430043c0438044704350441043a04380420003f04400438042000370430043a0440044b044204380438042000$$ENDHEX$$popup-$$HEX27$$3e043a043d04300420003c043d043e043604350441044204320435043d043d043e0433043e04200032044b0431043e04400430042000$$ENDHEX$$w_multiselect_popup
//-----------------------------------------------------------------------------------------------------------------------------------
datawindowchild ldwc
string ls_rep_com_type
 
// $$HEX51$$24043e0440043c04380440043e04320430043d04380435042000430441043b043e04320438044f042000440438043b044c04420440043004200034043b044f04200041043f04380441043a04300420003f043e0441044004350434043d0438043a043e043204$$ENDHEX$$
IF UPPER(anv_info.data) = 'REP_TYPE' THEN 
	ls_rep_com_type = anv_info.data_value
	
	IF this.GetChild("entity_id", ldwc) = 1 THEN
		
		IF Pos(ls_rep_com_type, '%' ) > 0 THEN 
			is_entity_filter = ''
		ELSE
			is_entity_filter = "com_type = '%'"
			IF Pos(ls_rep_com_type, 'A' ) > 0 THEN  is_entity_filter = is_entity_filter + " or com_type = 'A'"
			IF Pos(ls_rep_com_type, 'B' ) > 0 THEN  is_entity_filter = is_entity_filter + " or com_type = 'B'"
			IF Pos(ls_rep_com_type, 'S' ) > 0 THEN  is_entity_filter = is_entity_filter + " or com_type = 'S'"
		END IF
		
		ldwc.SetFilter(is_entity_filter)
		ldwc.Filter()
		ldwc.Sort()
	END IF
END IF

RETURN
end event

event constructor;call super::constructor;of_setparmlinkage( true )
inv_parmlinkage.of_setlinkagetype( "filter" )

this.inv_parmlinkage.of_setparm("dep_id", -1,"dw")
this.inv_parmlinkage.of_setparm("intermediary_id",-1,"dw")
this.inv_parmlinkage.of_setparm("dep_all",0,"dw")
this.inv_parmlinkage.of_setparm("com_type","A","dw")   // SYBASE-3906 $$HEX24$$220435043f04350440044c0420003f043004400430043c0435044204400420003d04350420003d044304360435043d04$$ENDHEX$$
this.inv_parmlinkage.of_setparm("our_subj_id", -1,"dw")
this.inv_parmlinkage.of_setparm("period_id", -1, "dw")   // SYBASE-3906 $$HEX24$$220435043f04350440044c0420003f043004400430043c0435044204400420003d04350420003d044304360435043d04$$ENDHEX$$
this.inv_parmlinkage.of_setparm("system","%","dw")		// SYBASE-3906 $$HEX24$$220435043f04350440044c0420003f043004400430043c0435044204400420003d04350420003d044304360435043d04$$ENDHEX$$
this.inv_parmlinkage.of_setparm("date_from", Datetime(Today()),"dw")
this.inv_parmlinkage.of_setparm("date_to", Datetime(Today()),"dw")
this.inv_parmlinkage.of_setparm("exclude_system", 0,"dw")
this.inv_parmlinkage.of_setparm("rep_com_type", "%","dw")
this.inv_parmlinkage.of_setparm("rep_number", "%","dw")
this.inv_parmlinkage.of_setparm("rep_state", "%","dw")
this.inv_parmlinkage.of_setparm("b2b", -1,"dw")
this.inv_parmlinkage.of_setparm("com_pay_type_id", -1,"dw")
this.inv_parmlinkage.of_setparm("reestr_flag", -1,"dw")
this.inv_parmlinkage.of_setparm("dep_ex", 0,"dw")
this.inv_parmlinkage.of_setparm("request_flag", 0,"dw")
this.inv_parmlinkage.of_setparm("act_number", "%","dw")
this.inv_parmlinkage.of_setparm("entity_id", -1,"dw")
//Sybase-712 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 19.01.2012 $$HEX1$$3304$$ENDHEX$$.
this.inv_parmlinkage.of_setparm("recep_name", "%","dw")
//Sybase-3007 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 17.09.2015 $$HEX1$$3304$$ENDHEX$$.
this.inv_parmlinkage.of_setparm("not_send", 0,"dw")
// SYBASE-3175 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 27.11.2015 $$HEX20$$21043f043e0441043e04310420003d0430044704380441043b0435043d0438044f0420001a041204$$ENDHEX$$, CDP$$HEX16$$2e042000420438043f0420003f043e0441044004350434043d0438043a043004$$ENDHEX$$
this.inv_parmlinkage.of_setparm("com_calc_type_id",-1,"dw")
this.inv_parmlinkage.of_setparm("mid_type", '%',"dw")
this.inv_parmlinkage.of_setparm("cdp_flag",-1,"dw")
this.inv_parmlinkage.of_setparm("cdp",'%',"dw")
this.inv_parmlinkage.of_setparm("recep_id",-1,"dw")	// SYBASE-3906 $$HEX24$$220435043f04350440044c0420003f043004400430043c0435044204400420003d04350420003d044304360435043d04$$ENDHEX$$
this.inv_parmlinkage.of_setparm("manager_name",'%',"dw")
// SYBASE-3906 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 10.01.2017 $$HEX13$$1d043e0432044b0435042000430441043b043e04320438044f04$$ENDHEX$$
this.inv_parmlinkage.of_setparm("agent_recep_name", "%","dw")
this.inv_parmlinkage.of_setparm("syst_name", "%","dw")
this.inv_parmlinkage.of_setparm("ag_state", "%","dw")
this.inv_parmlinkage.of_setparm("paymodgrp_id", "%","dw")
this.inv_parmlinkage.of_setparm("flag_not_actual", "%","dw")

// SYBASE-4010 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 27.03.2017  $$HEX27$$1d04300438043c0435043d043e04320430043d043804350420004004350435044104420440043004200034043b044f04200024042304$$ENDHEX$$
this.inv_parmlinkage.of_setparm("reestr_name", "%","dw")

// SYBASE-6055 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2020-03-02 $$HEX8$$10043a0442042000410420002d041f04$$ENDHEX$$. 
this.inv_parmlinkage.of_setparm("sign_elec", -1,"dw")

this.inv_parmlinkage.of_setparm("rep_id_yes", -1,"dw")
//SYBASE-7453 $$HEX3$$100418042104$$ENDHEX$$. $$HEX3$$2d0426041f04$$ENDHEX$$. $$HEX23$$14043e043f043e043b043d0435043d043804350420003f043e04200040043504350441044204400430043c042000$$ENDHEX$$+ $$HEX8$$1f0440043e043204350440043a043804$$ENDHEX$$. 2021-09-27 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX45$$2304310438044004300435043c04200032043d04350448043d044e044e0420003204400435043c0435043d043d0443044e0420004204300431043b0438044604430420003f043e042000440438043b04380430043b0430043c04$$ENDHEX$$.
this.inv_parmlinkage.of_setparm("filial_list", '-1',"dw")

this.inv_parmlinkage.of_setparm("login", "%","dw")
this.inv_parmlinkage.of_setparm("generate_date_from", Datetime(Today()),"dw")
this.inv_parmlinkage.of_setparm("generate_date_to", Datetime(Today()),"dw")

//28.02.2025. SYBASE-16145. $$HEX8$$1a043e043b043e043c04380435044604$$ENDHEX$$, $$HEX15$$34043e0431043004320438043b042000440438043b044c04420440042000$$ENDHEX$$cash_flow_code
this.inv_parmlinkage.of_setparm("cash_flow_code",'-1',"dw")
//16.09.2025  SYBASE-17782. $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$., $$HEX15$$34043e0431043004320438043b042000440438043b044c04420440042000$$ENDHEX$$cash_flow_code
this.inv_parmlinkage.of_setparm("boss_state",99,"dw")
//07.05.2026 - $$HEX1$$1404$$ENDHEX$$. $$HEX1$$1204$$ENDHEX$$. $$HEX8$$1a043e043b043e043c04380435044604$$ENDHEX$$. $$HEX15$$14043e0431043004320438043b042000440438043b044c04420440042000$$ENDHEX$$"$$HEX9$$420438043f04200041044704350442043004$$ENDHEX$$" (SYBASE-18597)
this.inv_parmlinkage.of_setparm("bill_type_filter_id", 1,"dw")
//
this.inv_parmlinkage.of_setparm("not_fill_ag_id", 1,"dw")


this.inv_parmlinkage.of_setlinkage("dep_id","dep_id","return")
this.inv_parmlinkage.of_setlinkage("intermediary_id", "intermediary_id", "return")
this.inv_parmlinkage.of_setlinkage("dep_all","dep_all", "return")
this.inv_parmlinkage.of_setlinkage("com_type", "com_type", "return")
this.inv_parmlinkage.of_setlinkage("our_subj_id", "our_subj_id", "return")
this.inv_parmlinkage.of_setlinkage("period_id","period_id","return")
this.inv_parmlinkage.of_setlinkage("system", "system", "return")
this.inv_parmlinkage.of_setlinkage("date_from", "date_from", "return")
this.inv_parmlinkage.of_setlinkage("date_to", "date_to", "return")
this.inv_parmlinkage.of_setlinkage("exclude_system", "exclude_system", "return")
this.inv_parmlinkage.of_setlinkage("rep_com_type", "rep_com_type", "return")
this.inv_parmlinkage.of_setlinkage("rep_number", "rep_number", "return")
this.inv_parmlinkage.of_setlinkage("rep_state", "rep_state", "return")
this.inv_parmlinkage.of_setlinkage("b2b", "b2b", "return")
this.inv_parmlinkage.of_setlinkage("com_pay_type_id", "com_pay_type_id", "return")
this.inv_parmlinkage.of_setlinkage("reestr_flag", "reestr_flag", "return")
this.inv_parmlinkage.of_setlinkage("dep_ex", "dep_ex", "return")
this.inv_parmlinkage.of_setlinkage("request_flag", "request_flag", "return")
this.inv_parmlinkage.of_setlinkage("act_number", "act_number", "return")

//Sybase-712 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 19.01.2012 $$HEX1$$3304$$ENDHEX$$.
this.inv_parmlinkage.of_setlinkage("recep_name", "recep_name", "return")
this.inv_parmlinkage.of_setlinkage("entity_id", "entity_id", "return")
//Sybase-3007 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 17.09.2015 $$HEX1$$3304$$ENDHEX$$.
this.inv_parmlinkage.of_setlinkage("not_send", "not_send", "return")

// SYBASE-3175 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 27.11.2015 $$HEX20$$21043f043e0441043e04310420003d0430044704380441043b0435043d0438044f0420001a041204$$ENDHEX$$, CDP,  $$HEX14$$420438043f0420003f043e0441044004350434043d0438043a043004$$ENDHEX$$
this.inv_parmlinkage.of_setlinkage("com_calc_type_id", "com_calc_type_id", "return")
this.inv_parmlinkage.of_setlinkage("mid_type", "mid_type", "return")
this.inv_parmlinkage.of_setlinkage("cdp_flag", "cdp_flag", "return")
this.inv_parmlinkage.of_setlinkage("cdp", "cdp", "return")
this.inv_parmlinkage.of_setlinkage("recep_id", "recep_id", "return")
this.inv_parmlinkage.of_setlinkage("manager_name", "manager_name", "return")

// SYBASE-3906 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 10.01.2017 $$HEX13$$1d043e0432044b0435042000430441043b043e04320438044f04$$ENDHEX$$
this.inv_parmlinkage.of_setlinkage("agent_recep_name", "agent_recep_name", "return")
this.inv_parmlinkage.of_setlinkage("syst_name", "syst_name", "return")
this.inv_parmlinkage.of_setlinkage("ag_state", "ag_state", "return")
this.inv_parmlinkage.of_setlinkage("paymodgrp_id", "paymodgrp_id", "return")
this.inv_parmlinkage.of_setlinkage("flag_not_actual", "flag_not_actual", "return")

// SYBASE-4010 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 27.03.2017  $$HEX27$$1d04300438043c0435043d043e04320430043d043804350420004004350435044104420440043004200034043b044f04200024042304$$ENDHEX$$
this.inv_parmlinkage.of_setlinkage("reestr_name", "reestr_name", "return")

// SYBASE-6055 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2020-03-02 $$HEX8$$10043a0442042000410420002d041f04$$ENDHEX$$. 
this.inv_parmlinkage.of_setlinkage("sign_elec", "sign_elec","return")

this.inv_parmlinkage.of_setlinkage("rep_id_yes", "rep_id_yes","return")
//SYBASE-7453 $$HEX3$$100418042104$$ENDHEX$$. $$HEX3$$2d0426041f04$$ENDHEX$$. $$HEX23$$14043e043f043e043b043d0435043d043804350420003f043e04200040043504350441044204400430043c042000$$ENDHEX$$+ $$HEX8$$1f0440043e043204350440043a043804$$ENDHEX$$. 2021-09-27 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX45$$2304310438044004300435043c04200032043d04350448043d044e044e0420003204400435043c0435043d043d0443044e0420004204300431043b0438044604430420003f043e042000440438043b04380430043b0430043c04$$ENDHEX$$.
this.inv_parmlinkage.of_setlinkage("filial_list", "filial_list","return")

this.inv_parmlinkage.of_setlinkage("login", "login", "return")
this.inv_parmlinkage.of_setlinkage("generate_date_from", "generate_date_from", "return")
this.inv_parmlinkage.of_setlinkage("generate_date_to", "generate_date_to", "return")

//28.02.2025. SYBASE-16145. $$HEX8$$1a043e043b043e043c04380435044604$$ENDHEX$$, $$HEX15$$34043e0431043004320438043b042000440438043b044c04420440042000$$ENDHEX$$cash_flow_code
this.inv_parmlinkage.of_setlinkage("cash_flow_code","cash_flow_code","return")
//16.09.2025  SYBASE-17782. $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$., $$HEX15$$34043e0431043004320438043b042000440438043b044c04420440042000$$ENDHEX$$boss_state
this.inv_parmlinkage.of_setlinkage("boss_state",'boss_state',"return")
//07.05.2026 - $$HEX1$$1404$$ENDHEX$$. $$HEX1$$1204$$ENDHEX$$. $$HEX8$$1a043e043b043e043c04380435044604$$ENDHEX$$. $$HEX15$$14043e0431043004320438043b042000440438043b044c04420440042000$$ENDHEX$$"$$HEX9$$420438043f04200041044704350442043004$$ENDHEX$$" (SYBASE-18597)
this.inv_parmlinkage.of_setlinkage("bill_type_filter_id",'bill_type_filter_id',"return")
//
this.inv_parmlinkage.of_setlinkage("not_fill_ag_id",'not_fill_ag_id',"return")


//SYBASE-13904
int 	ll_res
ll_res = 1		//$$HEX20$$1f043e04200043043c043e043b04470430043d0438044e042000410442043004320438043c042000$$ENDHEX$$1 - $$HEX9$$40043004370440043504480435043d043e04$$ENDHEX$$.
//ll_ret = sqlca.usp_check_user_special_right("Error_cdp")	//$$HEX47$$150441043b0438042000430420003f043e043b044c0437043e0432043004420435043b044f04200043044104420430043d043e0432043b0435043d042000370430043f0440043504420420003d0430042000400435044104430440044104$$ENDHEX$$, $$HEX21$$3f0440043e0446043504340443044004300420003204350440043d045104420420003d043e043b044c04$$ENDHEX$$.
ll_res = sqlca.usp_check_user_special_right("cdp")	//$$HEX47$$150441043b0438042000430420003f043e043b044c0437043e0432043004420435043b044f04200043044104420430043d043e0432043b0435043d042000370430043f0440043504420420003d0430042000400435044104430440044104$$ENDHEX$$, $$HEX21$$3f0440043e0446043504340443044004300420003204350440043d045104420420003d043e043b044c04$$ENDHEX$$.

if ll_res = 0 then
	this.Object.t_19.Visible = false
	this.Object.cdp_flag.Visible = false
	this.Object.cdp.Visible = false
end if

end event

event itemchanged;call super::itemchanged;long ll_dep_id
string ls_find
string ls_filter_agent, ls_filter
long ll_find,i,ll_count
decimal{0} ldec_id
datawindowchild ldwc
if row < 1 then return


choose case lower(dwo.name)
	case "com_type" 

		// SYBASE-107 $$HEX11$$13043e043b043e043204300447043504320430042000$$ENDHEX$$12.05.2011
		if this.GetChild("entity_id", ldwc) = 1 then
			ls_filter = "com_type = '%' or com_type = '" + data + "'"
			ldwc.SetFilter(ls_filter)
			ldwc.Filter()
			ldwc.Sort()
		end if

//		this.post event ue_filter_period()		
		

/////////////////////////////////////////////////////
//AIS-160
/////////////////////////////////////////////////////
case 'agent_type'
	choose case nvl(data,'')
		case ''
			ls_filter_agent =''
		case else
			ls_filter_agent = "if(isNull(agent_type),'',agent_type)='"+ data +"'"
	end choose		
	if ls_filter_agent <> is_filter_agent then
		dw_list.setfilter( ls_filter_agent )
		dw_list.filter( )
		is_filter_agent  = ls_filter_agent
	end if
/////////////////////////////////////////////////////
case "our_subj_id" 
	if long(nvl(data,'0')) <>-2  and nvl(this.object.our_subj_id[row],0)=-2 then
	
		this.getchild( 'our_subj_id', ldwc)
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
			this.SetItem(row, "filial_list", is_id_filial)
			end if	
		end if	
	else 
		is_id_filial =data
		this.SetItem(row, "filial_list", is_id_filial)
	end if
	if IsNumber(data) then 	
		SetNull(ll_dep_id)
		this.SetItem(row, "dep_id", ll_dep_id)
		this.SetItem(row, "period_id", ll_dep_id)
		this.SetItem(row, "entity_id", ll_dep_id)
		this.post event ue_change_company(Dec(data))
	end if

case 'entity_id'
	this.post dynamic event ue_change_entity_id()

end choose

return 0
end event

event ue_display;long ll_res
string ls_user
boolean lb_error

if ( isvalid( inv_parmlinkage )) then 
	this.inv_parmlinkage.inv_masterlinkage = dw_list.inv_parmlinkage
	this.inv_parmlinkage.of_setretrieveparmfrommaster( );
	this.inv_parmlinkage.of_setsetparmfrommaster( );
end if 
ll_res =  this.event pfc_retrieve( );

 if ll_res > 0 then
	
	this.SetItem(1, "date_from", Datetime(RelativeDate(Today(),  1 - Day(Today()))))
	this.SetItem(1, "date_to", Datetime(Today()))
	this.SetItem(1, "our_subj_id", gd_our_subj_id)
	this.SetItem(1, "filial_list", string(gd_our_subj_id))
	
	//SUPRT-9777 $$HEX60$$230431044004300442044c0420003e044804380431043a044304200032044b0433044004430437043a04380420003e044204470435044204300420003f043e0420003a043e043d04410443043b044c0442043004460438043e043d043d044b043c04200030043a04420430043c0420002000200020002000$$ENDHEX$$ABogachenkov  06.06.2024
	// $$HEX22$$4304310438044004300435043c04200038043d0438044604380430043b04380437043004460438044e042000$$ENDHEX$$generate_date_, $$HEX1$$4204$$ENDHEX$$.$$HEX1$$3a04$$ENDHEX$$. $$HEX19$$3e043d04300420003504410442044c04200032042000440443043d043a044604380438042000$$ENDHEX$$usp_report_list_multi_m:
	//
	//IF @generate_date_from IS NULL or @generate_date_from = '19000101' set  @generate_date_from = '2010-01-01'
	//IF @generate_date_to IS NULL or @generate_date_to = '19000101' set  @generate_date_to = '2099-01-01' 
	//
	//this.SetItem(1, "generate_date_from", Datetime('1900-01-01'))
	//this.SetItem(1, "generate_date_to", Datetime('1900-01-01'))
	//  <<--
	
	IF not (gnv_app.ib_admin_role   or gnv_app.ib_operator_role) and gnv_app.ib_b2b_role then
		this.SetItem(1, "b2b", 1)
		this.SetItem(1, "system", "AVT")
		this.SetItem(1, "com_type", "A")
		
		//	SYBASE-3906 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$, 10.01.2017
		this.SetItem(1, "syst_name", "AVT")
		this.SetItem(1, "rep_com_type", "A0")										 
		this.SetItem(1, "rep_com_type_list", "$$HEX6$$1004330435043d0442044b04$$ENDHEX$$. $$HEX14$$1e04440438044604380430043b044c043d043e04350420001a041204$$ENDHEX$$")     
		this.object.b_rep_com_type.Enabled = 'No'			
		this.object.b_system.Enabled = 'No'			
		//-------------------------------------------------
		this.Modify("com_type.protect=1 system.protect=1 exclude_system.protect=1 syst_name.protect=1 rep_com_type.protect=1 b2b.protect=1 our_subj_id.protect=1")
	end if
	
	this.post event ue_change_company(gd_our_subj_id)
	is_id_filial = string(gd_our_subj_id)
	
	decimal ld_c
	ld_c = message.doubleparm
//	messagebox('',string(ld_c))
	if ld_c > 0 then
		SELECT suser_name() INTO :ls_User FROM (select 'One' as 'X') T;
		
		delete from dbo.ais_report_id_list where request_operator = :ls_User ;
		if sqlca.sqlcode <> 0 then
			lb_error = TRUE
			MessageBox ('$$HEX27$$1e044804380431043a04300420003e0447043804410442043a043804200041043f04380441043a043004200030043a0442043e043204$$ENDHEX$$', sqlca.sqlerrtext)
		else
			INSERT INTO dbo.ais_report_id_list
			select ar.rep_id,suser_name() from ais_prior_report ap
			join  ais_report ar on ap.prior_rep_id = ar.prior_rep_id
			where ap.bill_id = :ld_c; 
			if sqlca.sqlcode <> 0 then
				MessageBox ('$$HEX6$$1e044804380431043a043004$$ENDHEX$$', sqlca.sqlerrtext)
				lb_error = TRUE
			end if 
//			MessageBox ('$$HEX6$$1e044804380431043a043004$$ENDHEX$$', string(sqlca.sqlnrows))
		end if		
		if not lb_error then
			dw_filter.object.rep_id_yes[1] = -99	// $$HEX39$$43044104420430043d04300432043b0438043204300435043c0420003f044004380437043d0430043a0420003f043e04380441043a04300420003f043e04200041043f04380441043a0443042000$$ENDHEX$$id 
			cb_filter.post event clicked ()
		end if
	end if	

end if


return ll_res
end event

event clicked;call super::clicked;long			ll_mid_id, ll_row_child
any 			la_mid_id, li_et
string			ls_com_type, ls_button_name, ls_enabled
datawindowchild 	ldwc

if row <= 0 then return 0

ls_button_name = lower(dwo.name)
if left(ls_button_name,2)<>'b_' then return 0

ls_enabled = dwo.Enabled 
IF UPPER(ls_enabled) = 'NO' or UPPER(ls_enabled)  = '0'  THEN RETURN 0

ls_com_type =  this.GetItemString(row, "com_type")

choose case ls_button_name

case 	'b_delete'
		
		SetNull(ll_mid_id)
		this.SetItem(row, "entity_id", -1)
		this.SetItem(row, "mid_name", this.Describe("Evaluate('LookupDisplay(entity_id)', 1)"))
		
case  'b_select'  
	
	if (gnv_app.ib_admin_role   or gnv_app.ib_operator_role) then
	
		inv_parmlinkage.of_setselectwindow( "w_select_entity", "w" )
		inv_parmlinkage.of_setparmvalue("return_external_id",-1)
		if ls_com_type = 'A' then
			inv_parmlinkage.of_setparmvalue("return_entity_type_id", 1)
		elseif ls_com_type = 'B' then
			inv_parmlinkage.of_setparmvalue("return_entity_type_id", 2)
		else
			inv_parmlinkage.of_setparmvalue("return_entity_type_id", 3)
		end if
		inv_parmlinkage.of_setparmvalue("company_id", this.GEtItemDecimal(1, "our_subj_id"))
		inv_parmlinkage.of_setparmvalue("return_type","middleman")
		inv_parmlinkage.of_openselectwindow()
		
		IF inv_parmlinkage.of_getparmvalue("return_entity_id",la_mid_id) = 1 THEN
			ll_mid_id = long(la_mid_id)
			if nvl(ll_mid_id, -1) = -1 then return
			this.SetItem(row, "entity_id", ll_mid_id)
			//19.11.2014, $$HEX9$$12043e0440043e043d0438043d0420001004$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$., $$HEX21$$34043e044004300431043e0442043a043004200032042000400430043c043a0430044504200022041f04$$ENDHEX$$. $$HEX23$$12043e04370432044004300442042000420438043f04300420003f043e0441044004350434043d0438043a043004$$ENDHEX$$.
			inv_parmlinkage.of_getparmvalue("return_entity_type_id", li_et)
			if li_et = 1 then
				this.SetItem(row, "com_type",'A')
			elseif	 li_et = 2 then
				this.SetItem(row, "com_type",'B')				
			elseif	 li_et = 3 then
				this.SetItem(row, "com_type",'S')				
			else
				this.SetItem(row, "com_type",'%')
			end if 
			
		END IF
		IF inv_parmlinkage.of_getparmvalue("return_entity_name",la_mid_id) = 1 THEN
			this.SetItem(row, "mid_name", string(la_mid_id))
		END IF
	end if
	
case 'b_sel_company'
	
	//$$HEX28$$1c043d043e043604350441044204320435043d043d044b043904200032044b0431043e04400420003a043e043c043f0430043d0438043904$$ENDHEX$$
	//$$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 04.02.2009 $$HEX1$$3304$$ENDHEX$$.
	OpenWithParm(w_sel_division, is_id_filial) //$$HEX32$$1e0442043a0440044b043204300435043c042000410420003f043004400430043c0435044204400430043c0438042000440438043b04380430043b043e043204$$ENDHEX$$
	if IsValid(Message) then
		if trim(nvl(Message.stringparm,'')) <> '' then
			is_id_filial = trim(nvl(Message.stringparm,''))
	
			this.getchild( 'our_subj_id', ldwc) 
			ll_row_child =  ldwc.Find('subj_id = -2', 1, ldwc.rowcount())  
			if is_id_filial<>'' and pos(is_id_filial,',')> 0 then
				IF ll_row_child <= 0 THEN
					//this.object.company_id.DDDW.AllowEdit='Yes'
					ll_row_child = ldwc.insertrow( 0)
					ldwc.setitem( ll_row_child, 'corp_full_name', '<$$HEX18$$3d04350441043a043e043b044c043a043e042000440438043b04380430043b043e043204$$ENDHEX$$>') 
					ldwc.setitem( ll_row_child, 'city_name', '<$$HEX18$$3d04350441043a043e043b044c043a043e042000440438043b04380430043b043e043204$$ENDHEX$$>')     // SYBASE-3175 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 27.11.2015
					ldwc.setitem( ll_row_child, 'subj_id', -2) 
				END IF
				this.object.our_subj_id[row] = -2
			else
				if this.object.our_subj_id[row] <> dec(is_id_filial) and dec(is_id_filial) > 0 then this.post event ue_change_company(dec(is_id_filial))
				this.object.our_subj_id[row] = dec(is_id_filial)
				IF ll_row_child > 0 THEN ldwc.DeleteRow(ll_row_child)
			end if	
			//$$HEX24$$120441044204300432043b044f0435043c04200037043d043004470435043d043804350420003f043e043b044f042000$$ENDHEX$$filial_list $$HEX3$$380437042000$$ENDHEX$$is_id_filial
			this.setitem( row, "filial_list", is_id_filial)
		end if
	end if	
	
CASE "b_recep_name" 
	IF is_multi_select <> ls_button_name THEN
		is_multi_select = ls_button_name
		uf_multiselect(this, row, this.object.recep_name, dwo, "", "RECEP", 150, 1)
	ELSE 
		is_multi_select = ""
	END IF
	
CASE "b_rep_state" 
	IF is_multi_select <> ls_button_name THEN
		is_multi_select = ls_button_name
		uf_multiselect(this, row, this.object.rep_state_list, dwo, "rep_state", "REPORT_STATE", 0, 1)
	ELSE 
		is_multi_select = ""
	END IF
	
CASE "b_system" 
	IF is_multi_select <> ls_button_name THEN
		is_multi_select = ls_button_name
		uf_multiselect(this, row, this.object.syst_name,  dwo, "", "SYSTEM", 0, 1)
	ELSE 
		is_multi_select = ""
	END IF
	
CASE "b_ag_recep" 
	IF is_multi_select <> ls_button_name THEN
		is_multi_select = ls_button_name
		uf_multiselect(this, row, this.object.agent_recep_name,  dwo, "", "RECEP", 150, 1)
	ELSE 
		is_multi_select = ""
	END IF
	
CASE "b_ag_state" 
	IF is_multi_select <> ls_button_name THEN
		is_multi_select = ls_button_name
		uf_multiselect(this, row, this.object.ag_state_list, dwo, "ag_state", "AG_STATE", 0, 1)
	ELSE 
		is_multi_select = ""
	END IF
	
	
CASE "b_rep_com_type" 
	IF is_multi_select <> ls_button_name THEN
		is_multi_select = ls_button_name
		uf_multiselect(this, row, this.object.rep_com_type_list,  dwo, "rep_com_type", "REP_TYPE", 0, 1)
	ELSE 
		is_multi_select = ""
	END IF

		
CASE "b_request_state" 
	IF is_multi_select <> ls_button_name THEN
		is_multi_select = ls_button_name
		uf_multiselect(this, row, this.object.paymodgrp_list,  dwo, "paymodgrp_id", "REQ_TYPE", 0, 1)
	ELSE 
		is_multi_select = ""
	END IF


	
CASE ELSE
	is_multi_select = ''
	
end choose




 
end event

type cbx_new_report from checkbox within u_report_list
boolean visible = false
integer x = 3973
integer y = 384
integer width = 594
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
boolean lefttext = true
end type

type cbx_test from checkbox within u_report_list
boolean visible = false
integer x = 3973
integer y = 320
integer width = 654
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
boolean lefttext = true
end type

type st_test from statictext within u_report_list
integer x = 4315
integer y = 288
integer width = 626
integer height = 156
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
boolean focusrectangle = false
end type

type rb_old from radiobutton within u_report_list
boolean visible = false
integer x = 3973
integer y = 196
integer width = 581
integer height = 64
boolean bringtotop = true
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = "$$HEX17$$1f044004350434044b0434044304490438043904200044043e0440043c0430044204$$ENDHEX$$"
boolean checked = true
end type

type ddlb_action from dropdownlistbox within u_report_list
integer x = 1970
integer y = 1852
integer width = 1024
integer height = 896
integer taborder = 140
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 16777215
boolean sorted = false
boolean vscrollbar = true
integer limit = 16
string item[] = {"$$HEX18$$1f043e04340442043204350440043404380442044c0420003e0442044704350442044b04$$ENDHEX$$","$$HEX13$$21043d044f0442044c0420004104420430044204430441042000$$ENDHEX$$~"$$HEX11$$1f043e04340442043204350440043604340435043d04$$ENDHEX$$~" ","$$HEX21$$20043004410444043e0440043c04380440043e043204300442044c0420003e0442044704350442044b04$$ENDHEX$$","$$HEX21$$12044b0432043e04340420003e0442044704350442043e0432042000320420004404300439043b044b04$$ENDHEX$$","$$HEX15$$1f043504470430044204300442044c0420003e0442044704350442044b04$$ENDHEX$$","$$HEX16$$12044b04320435044004380442044c0420004104420430044204430441042000$$ENDHEX$$~"$$HEX7$$1e043f043b043004470435043d04$$ENDHEX$$~" ","$$HEX23$$1f0440043e04320435044004380442044c0420004d043a0441043f043e04400442042000320420001e0421042104$$ENDHEX$$","$$HEX25$$12043e0437043d0430043304400430043604340435043d043804350420003c0435043d04350434043604350440043e043204$$ENDHEX$$","$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$PDF","$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel","$$HEX29$$21043c0435043d043004200034043e0432043504400435043d043d043e0441044204380420003f043e0434043f043804410430043d0442043004$$ENDHEX$$","$$HEX12$$1f0435044004350432043504410442043804200032042000$$ENDHEX$$~"$$HEX10$$1f0440043e0431043b0435043c043d044b043504$$ENDHEX$$~" ","$$HEX11$$1204350440043d04430442044c042000380437042000$$ENDHEX$$~"$$HEX10$$1f0440043e0431043b0435043c043d044b044504$$ENDHEX$$~" ","$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$~"$$HEX10$$1f0440043e0431043b0435043c043d044b043504$$ENDHEX$$~" ","$$HEX17$$180437043c0435043d04380442044c042000320438043404200010043a0442043004$$ENDHEX$$","$$HEX16$$20043004410448043804440440043e0432043a0430042000140412041e042304$$ENDHEX$$","$$HEX37$$1f0440043e04320435044004380442044c04200010043a0442044b0420003d04300420003f044004380437043d0430043a0420002d043b0435043a04420440043e043d043d044b043904$$ENDHEX$$","$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX14$$3f044004350434043204300440043804420435043b044c043d043e04$$ENDHEX$$","$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Email $$HEX8$$380442043e0433043e0432043e043504$$ENDHEX$$","$$HEX27$$1e0442043f04400430043204380442044c0420003c043e044204380432043004460438043e043d043d044b043904200030043a044204$$ENDHEX$$","$$HEX32$$180441043a043b044e044704380442044c0420003804370420004004350435044104420440043004200032044b043f043b0430044204200011041e0421042104$$ENDHEX$$","$$HEX35$$12043a043b044e044704380442044c0420003e044204470435044204200032042000400435043504410442044004200032044b043f043b0430044204200011041e0421042104$$ENDHEX$$","$$HEX16$$10043a0442044b0420004004300437043d043e0433043b043004410438044f04$$ENDHEX$$","$$HEX27$$10043d043d0443043b04380440043e043204300442044c0420003e04420447043504420420003204200014043804300434043e043a04$$ENDHEX$$","$$HEX14$$1f043e0434043e0431044004300442044c0420003f043b0430043d04$$ENDHEX$$","$$HEX22$$1f04350440043504320435044104420438042000100420042000320420004104420430044204430441042000$$ENDHEX$$~"$$HEX8$$1f043e0434043f043804410430043d04$$ENDHEX$$~""}
borderstyle borderstyle = stylelowered!
end type

event selectionchanged;// ************************************************
// Created: 	03.06.2021	by: Gronskiy 
//     What: 	SYBASE-8168 $$HEX25$$20043504340430043a044204380440043e04320430043d0438043504200030043a04420430042000140412041e0423042000$$ENDHEX$$($$HEX17$$3d04430436043d043e04200032044b0432043e043404380442044c04200032042000$$ENDHEX$$Excel $$HEX4$$38043b0438042000$$ENDHEX$$PDF)
// ************************************************
boolean lb_logical
long ll_row

lb_logical = (this.text = '$$HEX21$$12044b0432043e04340420003e0442044704350442043e0432042000320420004404300439043b044b04$$ENDHEX$$' or this.text = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel" ) 

cbx_xls.setposition(ToTop!)
cbx_pdf.setposition(ToTop!)

cbx_xls.visible = lb_logical
cbx_pdf.visible =lb_logical

cbx_pdf.checked = not (this.text = "$$HEX10$$1e0442043f04400430043204380442044c042000$$ENDHEX$$Excel")

if cbx_debug.visible = false then
	ll_row = dw_list.GetSelectedRow(0)
	if ll_row <= 0 then ll_row = dw_list.GetRow()
	if ll_row > 0 then
		if not isnull(dw_list.object.prior_rep_id[ll_row]) then	
//			cb_action.enabled = false  --mol070526
		else
			cb_action.enabled = not gnv_app.ib_cb_audit //TRUE SYBASE-19378
		end if
	else
		cb_action.enabled = false
	end if
end if

if this.text = '$$HEX16$$10043a0442044b0420004004300437043d043e0433043b043004410438044f04$$ENDHEX$$'  then
	cb_action.enabled = TRUE
end if
if this.text = '$$HEX23$$1f0440043e04320435044004380442044c0420004d043a0441043f043e04400442042000320420001e0421042104$$ENDHEX$$'  then
	cb_action.enabled = TRUE
end if


end event

event constructor;if  f_getpublicparams( 'ais_boss_payments_obr', 'bit' ) = '1' then return   // SYBASE-17607 $$HEX42$$14043e043104300432043b0435043d043804350420003d043e0432044b0445042000420438043f043e04320420004004350435044104420440043e04320420003d043004200032044b043f043b04300442044304$$ENDHEX$$

this.deleteitem( This.finditem( '$$HEX32$$180441043a043b044e044704380442044c0420003804370420004004350435044104420440043004200032044b043f043b0430044204200011041e0421042104$$ENDHEX$$', 0))
this.deleteitem( This.finditem('$$HEX35$$12043a043b044e044704380442044c0420003e044204470435044204200032042000400435043504410442044004200032044b043f043b0430044204200011041e0421042104$$ENDHEX$$', 0))
end event

type cbx_exp_oss from checkbox within u_report_list
integer x = 3986
integer y = 628
integer width = 951
integer height = 64
boolean bringtotop = true
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = "$$HEX24$$1a043e043d04420440043e043b044c0420004d043a0441043f043e044004420430042000320420001e04210421042000$$ENDHEX$$($$HEX8$$32044b0433044004430437043a043004$$ENDHEX$$)"
boolean checked = true
boolean lefttext = true
end type

type cbx_debug from checkbox within u_report_list
integer x = 3973
integer y = 116
integer width = 517
integer height = 64
boolean bringtotop = true
integer textsize = -8
integer weight = 700
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 255
long backcolor = 67108864
string text = "$$HEX14$$20043504360438043c0420003e0442043b04300434043a0438042000$$ENDHEX$$"
boolean lefttext = true
end type

