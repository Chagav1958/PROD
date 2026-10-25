HA$PBExportHeader$w_sprw_all.srw
$PBExportComments$$$HEX25$$13043b04300432043d043e04350420003e043a043d043e04200041043f044004300432043e0447043d0438043a043e043204$$ENDHEX$$
forward
global type w_sprw_all from w_sheet
end type
type st_hor from pfc_u_st_splitbar within w_sprw_all
end type
type st_title from statictext within w_sprw_all
end type
type plb_ref from pfc_u_plb within w_sprw_all
end type
type dw_list from u_dw within w_sprw_all
end type
type st_2 from pfc_u_st_splitbar within w_sprw_all
end type
type dw_card from u_dw within w_sprw_all
end type
end forward

global type w_sprw_all from w_sheet
integer x = 214
integer y = 221
integer width = 4233
integer height = 2864
string title = "$$HEX11$$21043f044004300432043e0447043d0438043a043804$$ENDHEX$$"
string menuname = "m_sprw"
boolean ib_disableclosequery = true
event ue_find ( )
event ue_copy ( )
event ue_excel ( )
event ue_insert ( )
event ue_from_file ( )
st_hor st_hor
st_title st_title
plb_ref plb_ref
dw_list dw_list
st_2 st_2
dw_card dw_card
end type
global w_sprw_all w_sprw_all

type prototypes
function long GetFIOPadegFSAS(string pFIO, long llPadeg, ref string pResult, ref long llLen) library "padeg.dll" alias for "GetFIOPadegFSAS;Ansi"
function long GetAppointmentPadeg(string pAppointment, long nPadeg, ref string pResult, ref long llLen) library "padeg.dll" alias for "GetAppointmentPadeg;Ansi"
function long GetSex(string pMiddleName) library "padeg.dll" alias for "GetSex;Ansi";
function long GetFIOPadegFS(string pFIO,boolean bSex, long llPadeg, ref string pResult, ref long llLen) library "padeg.dll" alias for "GetFIOPadegFS;Ansi"
end prototypes

type variables
boolean ib_init_mode, ib_update_mode, ib_need_save, ib_new, ib_need_scroll
//$$HEX22$$1f043504400435043c0435043d043d0430044f04200034043b044f042000440438043b044c04420440043004$$ENDHEX$$
string is_filter
long il_new_row
//$$HEX66$$1f043504400435043c0435043d043d0430044f04200034043b044f04200037043004340430043d0438044f0420003f043e0440044f0434043a043004200041043e0440044204380440043e0432043a04380420003f044004380420003e0442043a0440044b04420438043804200041043f044004300432043e0447043d0438043a043004$$ENDHEX$$
string is_sort
//$$HEX46$$1f043504400435043c0435043d043d044b043504200034043b044f04200032044b0432043e0434043004200038043d0444044b0420003e04310420003e044804380431043a043004450420003d04300420004f0437044b043a043504$$ENDHEX$$, $$HEX26$$3f043e043d044f0442043d043e043c0420003e044004340438043d04300440043d043e043c04430420004e043704350440044304$$ENDHEX$$
long	il_sqldbcode_my
string	is_sqlerrtext_my
string	is_sqlsyntax_my
//idwb_buffer
long	il_row_my
string	is_errormsg_my
//SYBASE-9039
menu    im_menu, im_item
n_cst_menu inv_menu
string			is_multi_select			// SYBASE-3906. $$HEX10$$18043c044f0420003a043d043e043f043a043804$$ENDHEX$$, $$HEX20$$34043b044f0420003a043e0442043e0440043e04390420003e0442043a0440044b0442043e042000$$ENDHEX$$popup-$$HEX29$$3e043a043d043e0420003c043d043e043604350441044204320435043d043d043e0433043e04200032044b0431043e0440043004200020002000$$ENDHEX$$



end variables

forward prototypes
public function integer uf_set_edit_mode (boolean ad_edit_mode)
public function integer uf_check_save ()
public function string uf_get_ais_dep (long al_ais_dep, string as_dep)
public function string uf_get_company_list (string as_our_subj_list, datawindowchild adwc_list)
public function integer uf_compare_with_ref (string as_column_name, u_dw au_dw, long al_row)
end prototypes

event ue_find();dw_list.event ue_find( )
end event

event ue_copy();dw_list.event ue_copy( )
end event

event ue_excel();//Overraid


string ls_path, ls_file
boolean lb_exist
int li_rc,li_ret
long ll_index
string ls_name
ls_file = 'report'
ll_index = plb_ref.selectedindex( )
if ll_index <= 0 then return
ls_name = plb_ref.text( ll_index)
ls_file = ls_name
 if dw_list.rowcount( )=0 then return

ls_path = 'c:\'
if right(ls_path,1)<>'\' then ls_path+='\'

if pos(ls_file,':') > 0 then
	ls_file = replace(ls_file,pos(ls_file,':'),1,'_')
end if	
ls_path+=ls_file	
	
li_rc = GetFileSaveName ( "$$HEX22$$12044b0431043e04400420004404300439043b043004200034043b044f042000370430043f04380441043804$$ENDHEX$$", &
   ls_path, ls_file, "", "$$HEX6$$2404300439043b044b042000$$ENDHEX$$Excel 97-2003 (*.xls),*.xls,$$HEX6$$2404300439043b044b042000$$ENDHEX$$Excel 2007-2010 (*.xlsx),*.xlsx" , ls_path,  32770)

IF li_rc = 1 Then
	lb_exist = FileExists(ls_path)

IF lb_exist THEN 
	li_ret = MessageBox("$$HEX12$$170430043f04380441044c0420004404300439043b043004$$ENDHEX$$", &
        "$$HEX19$$2404300439043b04200043043604350420004104430449043504410442043204430435044204$$ENDHEX$$: " + ls_path+"~n$$HEX12$$1f04350440043504370430043f0438044104300442044c04$$ENDHEX$$?", &
            Question!, YesNo!)
	if li_ret =1 then FileDelete(ls_path) else return 		
	end if				
//$$HEX8$$12044b043104400430043b0438042000$$ENDHEX$$- $$HEX28$$37043d04300447043804420420003f04400438044104420443043f04300435043c0420003a04200041043e043704340430043d0438044e04$$ENDHEX$$
 //  sle_1.Text = ls_path
n_dwr_service_parm lnvo_parm
n_dwr_service_excel lnvo_excel

lnvo_excel = create n_dwr_service_excel 

lnvo_parm = create n_dwr_service_parm
lnvo_parm.ib_show_progress = true
if right(lower(ls_file),3)='xls' then
	lnvo_parm.is_version = '97'
else
lnvo_parm.is_version = 'OOXML'
end if
lnvo_parm.ib_group_header  = true

//Create Workbook
if lnvo_excel.of_create_wb(ls_file, lnvo_parm) = 1 then
	
	//Converting Datawindow to Sheet "Example 1"
	lnvo_parm.is_sheet_name = '$$HEX6$$140430043d043d044b043504$$ENDHEX$$'
	lnvo_excel.of_save_dw2sheet(dw_list, lnvo_parm)
	
	
	
	//Close Workbook
	lnvo_excel.of_close_wb()
end if



End If
end event

event ue_insert(); dw_list.event ue_insert( )
end event

event ue_from_file();/////////////////////////////////////////////////////////////////////////////////////////////////////
//	ue_from_file
/////////////////////////////////////////////////////////////////////////////////////////////////////
// Modified: 18.01.2022	by: Gronskiy
//     What: 	SYBASE-9039 $$HEX58$$21043e043704340430043d0438043504200041043f044004300432043e0447043d0438043a043004200034043b044f0420003f043e0441044004350434043d0438043a043e04320420004104200040043e043b044c044e042000110440043e043a04350440042000320420001004180421042000$$ENDHEX$$
/////////////////////////////////////////////////////////////////////////////////////////////////////
//$$HEX12$$1704300433044004430437043a0430042000380437042000$$ENDHEX$$Excel
//cashbook_id	$$HEX35$$1e04440438044604380430043b044c043d044b04390420003f043e0441044004350434043d0438043a0409001a043e043d04410443043b044c04420430043d04420420000900$$ENDHEX$$|				|						|	$$HEX45$$1f04430442044c0409000900090009000900090009000900090009000900090009000900090009000900090009000900090009000900090009000900090009000900090009000900090009003f043004400442043d0435044004$$ENDHEX$$
//3722425		$$HEX17$$14043004090009000900090009000900090009000900140430040900090009000900$$ENDHEX$$broker_bill	consultant_bill	\\mos.renins.com\Public\Workgroups\Common\Operations_info\$$HEX15$$110440043e043a04350440044b0420002e041b0420003804200018041f04$$ENDHEX$$\$$HEX5$$210430043d043a044204$$ENDHEX$$-$$HEX9$$1f0435044204350440043104430440043304$$ENDHEX$$\$$HEX11$$240428041a0409001e041e041e04200022041a042000$$ENDHEX$$"$$HEX2$$18042104$$ENDHEX$$"
/////////////////////////////////////////////////////////////////////////////////////////////////////
// SYBASE-9823	Gurin 15-11-2022	$$HEX15$$14043204300420003d043e0432044b04450420003f043e043b044f042000$$ENDHEX$$broker_bill $$HEX2$$38042000$$ENDHEX$$consultant_bill $$HEX21$$3f044004380437042000300433044004430437043a04350420003804370420004404300439043b043004$$ENDHEX$$
// SYBASE-9955 Gurin 30-03-2023	$$HEX18$$21043f043e0441043e0431042000400430044104470435044204300420001a0412042000$$ENDHEX$$(com_deducted)
//	$$HEX8$$170430044f0432043a04300420001621$$ENDHEX$$10883920 12.04.2023 $$HEX30$$380441043f0440043004320438043b0420003b043e0433042000380420003d043504200034043e043104300432043b044f043b04380441044c042000$$ENDHEX$$broker_bill, consultant_bill //Update
//  SYBASE-14766 20250207 Gronskiy
// 	SYBASE-18371  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.  26.12.2025		$$HEX34$$12043e0441044104420430043d043e04320438043b042000410442043004400443044e0420003b043e04330438043a04430420003e043104300431043e0442043a043804$$ENDHEX$$, $$HEX1$$4204$$ENDHEX$$.$$HEX1$$3a04$$ENDHEX$$. CurrentRegion - $$HEX40$$3e0431044004350437043004350442042000340430043d043d044b043504200034043e0420003f043504400432043e04390420003f044304410442043e04390420004f044704350439043a0438042000$$ENDHEX$$
/////////////////////////////////////////////////////////////////////////////////////////////////////
integer li_res, li_rc
string ls_docpath,  ls_docname
n_print_agent_agreement 			lnv_print_agent_agreement
datastore 	lds
OLEObject 	lnv_excel,	lnv_book
LONG			ll_cell_col,			&
				ll_cell_row,			&
				ll_broker_bill,		&
				ll_consultant_bill,	&
				ll_row,					&
				ll_rowcount,	&
				ll_group_num  //SYBASE-14766
STRING		ls_location_path,		&
				ls_entity_name,		&
				ls_title,				&
				ls_broker_bill,		&
				ls_consultant_bill,	&
				ls_suser_name,			&
				ls_is_oficial,			&
				ls_is_consult,			&
				ls_com_deducted,		&
				ls_exname,				&
				ls_exmessage,  &
				ls_is_netting, &
				ls_generation_point  //SYBASE-14766
INTEGER		li_com_deducted,		&
				li_is_oficial,			&
				li_is_consult,			&
				li_exists,  &
				li_is_netting
DECIMAL		ld_subj_id,				&
				ld_location_id,		&
				ld_entity_id,			&
				ld_company_id


	SetPointer(HourGlass!)
	
	Try
	
	lnv_print_agent_agreement.is_logfilename = getcurrentdirectory() +'\loadbroker.log'
	
	ls_title = this.title
	
	li_res = GetFileOpenName ( "$$HEX11$$12044b0431043e04400420004404300439043b043004$$ENDHEX$$",   ls_docpath,  ls_docname, "xlsx","$$HEX6$$2404300439043b044b042000$$ENDHEX$$Excel (*.xls;*.xlsx),*.xls;*.xlsx" , "C:\TEMP")
	If li_res < 1 Then Return 
	//
	lds = create datastore
	
	lds.DataObject = 'd_ais_cat_pdf_location_import'			//Gurin
	lds.settransobject(sqlca)

	ClipBoard('')
	lnv_excel = CREATE OLEObject
	li_res = lnv_excel.ConnectToNewObject ( "Excel.Application" )
	lnv_excel.visible = false
	lnv_excel.Application.DisplayAlerts = false
	lnv_excel.workbooks.open(ls_docpath)
	lnv_excel.workbooks[1].worksheets[1].range("A2:K1000").copy()		
																							// 	SYBASE-18371  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.  26.12.2025		$$HEX34$$12043e0441044104420430043d043e04320438043b042000410442043004400443044e0420003b043e04330438043a04430420003e043104300431043e0442043a043804$$ENDHEX$$, $$HEX1$$4204$$ENDHEX$$.$$HEX1$$3a04$$ENDHEX$$. CurrentRegion - $$HEX40$$3e0431044004350437043004350442042000340430043d043d044b043504200034043e0420003f043504400432043e04390420003f044304410442043e04390420004f044704350439043a0438042000$$ENDHEX$$
																							//			//	lnv_book.worksheets[1].range("A2:K1000").copy() - $$HEX7$$3b04380448043d04350435042000$$ENDHEX$$
																							//			lnv_excel.ActiveWorkbook.ActiveSheet.cells(1,1).Select()
																							//			lnv_excel.ActiveCell.CurrentRegion.Select()
																							//			lnv_excel.Selection.Copy()
																							//			li_rc = lds.ImportClipBoard(2)
	li_rc = lds.ImportClipBoard()
	lnv_excel.ActiveWorkbook.Close(false)
	lnv_excel.Quit()
	lnv_excel.DisconnectObject()
	destroy lnv_excel
	//
	ll_rowcount = lds.rowcount()
	
	SetPointer(HourGlass!)

	FOR ll_row = 1 TO ll_rowcount
		ld_location_id 	 = 0
		ld_entity_id 		 = 0
		li_exists 			 = 0
		li_is_oficial 		 = 0
		li_is_consult 		 = 0
		li_com_deducted 	 = 0
		ll_consultant_bill = 0
		li_is_netting = 0
		
		ld_subj_id 			 = Dec(lds.object.subj_id[ll_row])
		ls_is_oficial		 = Trim(Upper(lds.GetItemString(ll_row, 'is_oficial')))
		
		ls_is_consult 		 = Trim(Upper(lds.GetItemString(ll_row, 'is_consult')))
		ls_broker_bill		 = Trim(Upper(lds.GetItemString(ll_row, 'broker_bill')))
		ls_consultant_bill = Trim(Upper(lds.GetItemString(ll_row, 'consultant_bill')))
		ls_location_path	 = Trim(Upper(lds.GetItemString(ll_row, 'location_path')))
		ls_entity_name 	 = Trim(Upper(lds.GetItemString(ll_row, 'entity_name')))
		ls_com_deducted	 = Trim(Upper(lds.GetItemString(ll_row, 'com_deducted'))) 
		ls_is_netting		 = Trim(Upper(lds.GetItemString(ll_row, 'is_netting')))
		
		//<!--  SYBASE-14766
		ls_generation_point = Trim(Upper(lds.GetItemString(ll_row, 'generation_point')))	
		If ls_generation_point = '$$HEX3$$1d0415042204$$ENDHEX$$' Then
			ls_generation_point = '$$HEX3$$1d0435044204$$ENDHEX$$'  //$$HEX14$$4104340435043b04300442044c0420003a0430043a04200032042000$$ENDHEX$$ddlb
		ElseIf ls_generation_point = '' Then 
			SetNull(ls_generation_point)	
		End If	
		 
		ll_group_num = long(lds.GetItemString(ll_row, 'group_num'))  //$$HEX37$$1f043e0440044f0434043a043e0432044b04390420003d043e043c043504400420003304400443043f043f044b04200038043704200038043d0442043504400444043504390441043004$$ENDHEX$$
		select group_code into :ll_group_num  from dbo.v_dddw_group_num where group_order = :ll_group_num; // group_code $$HEX11$$3a043e04340420003304400443043f043f044b042000$$ENDHEX$$- $$HEX28$$3f043004400430043c0435044204400420003f0440043e04460435043404430440044b042000330435043d04350440043004460438043804$$ENDHEX$$
		//-->
		
		//SYBASE-9955 Gurin 31-03-2023 $$HEX18$$21043f043e0441043e0431042000400430044104470435044204300420001a0412042000$$ENDHEX$$(com_deducted)
		IF nvl(ls_com_deducted, '') > '' THEN
			CHOOSE CASE ls_com_deducted
				CASE '$$HEX12$$210420002304140415042004160410041d04180415041c04$$ENDHEX$$'
					li_com_deducted = 1
				CASE '$$HEX13$$11041504170420002304140415042004160410041d0418042f04$$ENDHEX$$'
					li_com_deducted = 0
				CASE ELSE
					SetNull(li_com_deducted)
			END CHOOSE
		END IF
		
		IF ls_broker_bill = '$$HEX2$$14041004$$ENDHEX$$' THEN
			ll_broker_bill = 1 
		ELSE
			ll_broker_bill = 0 
		END IF
		
		IF ls_consultant_bill = '$$HEX2$$14041004$$ENDHEX$$' THEN
			ll_consultant_bill = 1 
		ELSE
			ll_consultant_bill = 0 
		END IF
		
		IF ls_is_oficial = '$$HEX2$$14041004$$ENDHEX$$' THEN
			li_is_oficial = 1 
		ELSE
			li_is_oficial = 0 
		END IF
		
		 IF ls_is_netting = '$$HEX2$$14041004$$ENDHEX$$' THEN
			li_is_netting = 1 
		ELSE
			li_is_netting = 0 
		END IF
		
		IF ls_is_consult = '$$HEX2$$14041004$$ENDHEX$$' THEN
			li_is_consult = 1 
		ELSE
			li_is_consult = 0 
		END IF
			
		SELECT 1 into :li_exists from ais_entity where subj_id =  :ld_subj_id;
	
		If li_exists = 0 Then
			lnv_print_agent_agreement.uf_writelog('$$HEX10$$1d04350420003d0430043904340435043d042000$$ENDHEX$$subj_id = ' + string(ld_subj_id))
			CONTINUE
		End If	
		
		select max(location_id ), max(e.entity_id), max(ed.company_id) into :ld_location_id, :ld_entity_id, :ld_company_id  
				from dbo.ais_cat_pdf_location cpl
				join dbo.ais_entity e on cpl.entity_id = e.entity_id  
				join dbo.ais_entity_data ed on ed.subj_id = e.subj_id and ed.date_to is null
				where e.subj_id =  :ld_subj_id; 
	
		IF ld_location_id > 0 THEN
			lnv_print_agent_agreement.uf_writelog(	'$$HEX9$$1e0431043d043e0432043b0435043d042000$$ENDHEX$$subj_id = ' 	+ string(ld_subj_id)  			+ &
																'; is_oficial = ' 		+ String(li_is_oficial)  		+ &
																'; is_consult = ' 		+ String(li_is_consult)  		+ &
																'; broker_bill = ' 		+ String(ll_broker_bill) 		+ &
																'; consultant_bill = ' 	+ String(ll_consultant_bill) 	+ & 
																'; com_deducted = ' 		+ String(li_com_deducted) 	+ & 
																'; is_netting = ' 		+ String(li_is_netting) 	+ & 
																'; generation_point = ' 		+ String(ls_generation_point) 	+ & 
																'; group_num = ' 		+ String(ll_group_num) 	+ & 
																+ '; '+ ls_entity_name) 	
			
			UPDATE ais_cat_pdf_location 
			SET 		is_oficial 		 	= :li_is_oficial,
						is_consult 		 	= :li_is_consult, 
						location_path 	 	= :ls_location_path,
						broker_bill		 	= :ll_broker_bill,
						consultant_bill 	= :ll_consultant_bill,
						com_deducted		= :li_com_deducted,
						is_netting = : li_is_netting,
						generation_point= :ls_generation_point,
							group_num = :ll_group_num,
						register_datetime = getdate(), 
						register_operator = suser_name(), 
						entity_type_id 	= 2 
			WHERE location_id = :ld_location_id;
		ELSE
			SELECT 	max(e.entity_id), max(ed.company_id) 
				INTO 		:ld_entity_id, :ld_company_id  
			FROM		ais_entity e   
			JOIN		ais_entity_data ed on ed.subj_id = e.subj_id and ed.date_to is null
			WHERE		e.subj_id =  :ld_subj_id; 
				
			lnv_print_agent_agreement.uf_writelog(	'$$HEX9$$17043004330440044304360435043d042000$$ENDHEX$$subj_id = ' 	+ string(ld_subj_id)  			+ &
																'; is_oficial  = ' 		+ String(li_is_oficial)  		+ &
																'; is_consult  = ' 		+ String(li_is_consult)  		+ &
																'; broker_bill = ' 		+ String(ll_broker_bill) 		+ &
																'; consultant_bill = ' 	+ String(ll_consultant_bill) 	+ &
																'; com_deducted = ' 		+ String(li_com_deducted) 	+ & 
																'; generation_point = ' 		+ String(ls_generation_point) 	+ & 
																'; group_num = ' 		+ String(ll_group_num) 	+ & 												
																+ '; '+ ls_entity_name) 	
	
			INSERT INTO ais_cat_pdf_location (	location_path, 
															broker_bill,
															consultant_bill,
															our_subj_id, 
															ais_dep_id, 
															flag_not_used,
															use_face, 
															entity_id, 
															file_type, 
															manager_id, 
															recep_name, 
															is_oficial, 
															is_consult,
															com_deducted,
															is_netting,
															generation_point,
																group_num,
															entity_type_id ) 
												VALUES (	:ls_location_path, 
															:ll_broker_bill,
															:ll_consultant_bill,
															:ld_company_id, 
															NULL, 
															'N', 
															1, 
															:ld_entity_id, 
															'EXCEL', 
															NULL, 
															NULL, 
															:li_is_oficial, 
															:li_is_consult, 
															:li_com_deducted,
															:li_is_netting,
															:ls_generation_point,
																:ll_group_num,
															2 );
			END IF
		
		If sqlca.sqlcode <> 0 Then
			 lnv_print_agent_agreement.uf_writelog('sqlcode =' + string(sqlca.sqlcode) + ' sqlerrtext: ' + sqlca.sqlerrtext)	
			 rollback;
		Else
			 commit;	
		End If	
		
		this.title = string(ll_row) + '/' + string(ll_rowcount) + ' ' + ls_entity_name
	NEXT	
	
	this.title = ls_title
	
	SetPointer(Arrow!)
	MessageBox('$$HEX10$$18043d0444043e0440043c043004460438044f04$$ENDHEX$$', '$$HEX15$$18043c043f043e0440044204200037043004320435044004480435043d04$$ENDHEX$$. $$HEX9$$1b043e04330420004404300439043b042000$$ENDHEX$$' + lnv_print_agent_agreement.is_logfilename)
	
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
	
	
	DESTROY lds

RETURN


end event

public function integer uf_set_edit_mode (boolean ad_edit_mode);string ls_item

if dw_list.dataobject = 'd_ref_sellers_report' then return 0		// SYBASE-14805

ib_update_mode = ad_edit_mode
dw_card.enabled = ad_edit_mode

ls_item = plb_ref.selecteditem( )
IF ad_edit_mode = FALSE then
	st_hor.text = ls_item + ". $$HEX8$$1a043004400442043e0447043a043004$$ENDHEX$$"
	st_hor.BackColor = st_title.BackColor
	st_hor.of_SetBarColor(st_title.BackColor)
else
	st_hor.text = ls_item + ". $$HEX8$$1a043004400442043e0447043a043004$$ENDHEX$$. $$HEX14$$20043504340430043a044204380440043e04320430043d0438043504$$ENDHEX$$..."
	st_hor.BackColor = 12639424
	st_hor.of_SetBarColor(12639424)
end if	

return 0
end function

public function integer uf_check_save ();dwItemStatus l_status
long ll_row, li_ret

dw_list.accepttext( )
dw_card.accepttext( )
dw_card.setcolumn(1)
dw_card.setcolumn(2)

if ib_new or ib_need_save then
	li_ret = MessageBox('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$','$$HEX30$$1204200041043f044004300432043e0447043d0438043a04200032043d043504410435043d044b042000380437043c0435043d0435043d0438044f04$$ENDHEX$$!~n$$HEX19$$21043e044504400430043d04380442044c042000380437043c0435043d0435043d0438044f04$$ENDHEX$$?',Question!,YesNo!)
	if li_ret = 1 then
		li_ret = dw_list.event ue_update( )
		if li_ret <>0 then return 1 // $$HEX11$$3504410442044c0420003e044804380431043a043804$$ENDHEX$$
	else
		ll_row = dw_list.getrow()
		//l_status = dw_list.GetItemStatus(   ll_row, 1, Primary!)
		//if 	l_status = New! or l_status =NewModified! then
	
		if ib_new then
			ib_new = false
			ib_need_save = false	
			if il_new_row > 0 then
				dw_list.deleterow(il_new_row)
				il_new_row = 0
				dw_list.resetupdate( )
			end if
		else
			ib_need_save = false	
			dw_list.reselectrow(ll_row )
		end if
		
		ib_new = false
		ib_need_save = false
		
	end if
end if

return 0
end function

public function string uf_get_ais_dep (long al_ais_dep, string as_dep);datastore lds
long ll_parent_dep,ll_row, ll_len
string ls_dep, ls

env.uf_setds_only(ref lds, 'd_get_ais_dep') 
ll_row = lds.retrieve(al_ais_dep)
if ll_row > 0 then
	ls_dep = nvl(lds.object.dep_name[1],'')
	ls = space(500)
	ll_len = Len(ls)
	GetOfficePadeg(ls_dep, 2, ref ls, ref ll_len)
	ls_dep = ls
	as_dep = (as_dep) + ' '+ls_dep
	ll_parent_dep = nvl(lds.object.parent_ais_dep_id[1],0 )
	if ll_parent_dep > 0 then
		as_dep = uf_get_ais_dep(ll_parent_dep,as_dep)
	end if	
end if
if isValid(lds) then destroy lds
return as_dep
end function

public function string uf_get_company_list (string as_our_subj_list, datawindowchild adwc_list);//----------------------------------------------------------------------------------------------------------------------------------------------------
// SYBASE-3330 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$, 18.04.2016 	 "$$HEX73$$21043f044004300432043e0447043d0438043a042000370430043a0440044b0442044b04450420003f043504400438043e0434043e043204200034043b044f04200031043b043e043a04380440043e0432043a043804200032044b043f043b043004420420001a04120420003f043e042000380441043a043e0432043e04390420003404300432043d043e04410442043804$$ENDHEX$$"
//  $$HEX40$$24043e0440043c0438044004430435044204200041043f04380441043e043a042000440438043b04380430043b043e0432042000470435044004350437042000370430043f044f04420443044e042000$$ENDHEX$$($$HEX28$$3c043d043e043604350441044204320435043d043d044b043904200032044b0431043e0440042000440438043b04380430043b043e043204$$ENDHEX$$)
//----------------------------------------------------------------------------------------------------------------------------------------------------
string ls_list , ls_subj_id[], ls_city_name
integer li_count, li_n, li_row
n_cst_string lnv_string

ls_list = ''
IF as_our_subj_list  = '-1' THEN RETURN ''  // $$HEX12$$3204410435042000440438043b04380430043b044b042000$$ENDHEX$$- $$HEX13$$3f0443044104420430044f0420004104420440043e043a043004$$ENDHEX$$

li_count = lnv_string.of_PArseToArray(as_our_subj_list, ',', ls_subj_id)
if li_count = 1 THEN RETURN ''				  // $$HEX20$$3504340438043d0441044204320435043d043d044b0439042000440438043b04380430043b042000$$ENDHEX$$- $$HEX13$$3f0443044104420430044f0420004104420440043e043a043004$$ENDHEX$$

FOR li_n = 1 TO li_count
	li_row = adwc_list.Find("subj_id = " + ls_subj_id[li_n] , 1, adwc_list.rowcount())
	IF li_row > 0 THEN ls_list = ls_list + adwc_list.GEtItemString(li_row, "city_name") + ', '
NEXT
IF LEN(ls_list) > 0 THEN ls_list = MID(ls_list, 1, LEN(ls_list) - 2)


return ls_list
end function

public function integer uf_compare_with_ref (string as_column_name, u_dw au_dw, long al_row);// ************************************************
//Created: 	02.08.2021	by: Gronskiy
//     What: 	SYBASE-8382 $$HEX41$$180437043c0435043d0435043d04380435042000440443043d043a04460438043e043d0430043b04300420003f043e04340431043e044004300420003f043e0434043f043804410430043d0442043e043204$$ENDHEX$$
//				uf_compare_with_ref $$HEX56$$41044004300432043d043804320430043504420420003f043004400430043c04350442043504400420003204200041043f044004300432043e0447043d0438043a0435042000380420003a043004400442043e0447043a04350420003f043e0441044004350434043d0438043a043004$$ENDHEX$$
// ************************************************
dec ld_entity_id
dec ld_district_id //$$HEX13$$1f043e043404400430043704340435043b0435043d0438043504$$ENDHEX$$
string ls_position //$$HEX9$$14043e043b0436043d043e04410442044c04$$ENDHEX$$
boolean lb_compare
int li_ret = 0

ld_entity_id = au_dw.GetItemDecimal(al_row, 'entity_id')

choose case as_column_name
	case 'district_id'
		ld_district_id = au_dw.GetItemDecimal(al_row, as_column_name)
		If IsNull(ld_district_id) or ld_district_id = 0 or ld_district_id = -1 Then 
			li_ret = 1
		Else
			select top 1 1 into :li_ret
				from ais_entity_data where entity_id = :ld_entity_id and ais_dep_id = :ld_district_id and date_to is null;
		End If	
	case 'position'	
		 ls_position =  au_dw.GetItemString(al_row, as_column_name)		
		 select top 1 1 into :li_ret 
		 	from ais_cat_position where position_sname = :ls_position;
	
end choose

Return li_ret
end function

on w_sprw_all.create
int iCurrent
call super::create
if this.MenuName = "m_sprw" then this.MenuID = create m_sprw
this.st_hor=create st_hor
this.st_title=create st_title
this.plb_ref=create plb_ref
this.dw_list=create dw_list
this.st_2=create st_2
this.dw_card=create dw_card
iCurrent=UpperBound(this.Control)
this.Control[iCurrent+1]=this.st_hor
this.Control[iCurrent+2]=this.st_title
this.Control[iCurrent+3]=this.plb_ref
this.Control[iCurrent+4]=this.dw_list
this.Control[iCurrent+5]=this.st_2
this.Control[iCurrent+6]=this.dw_card
end on

on w_sprw_all.destroy
call super::destroy
if IsValid(MenuID) then destroy(MenuID)
destroy(this.st_hor)
destroy(this.st_title)
destroy(this.plb_ref)
destroy(this.dw_list)
destroy(this.st_2)
destroy(this.dw_card)
end on

event open;call super::open;
this.of_setresize(true)

this.inv_resize.of_register(plb_ref, "ScaletoBottom")
this.inv_resize.of_register(dw_list, "ScaletoRight&Bottom")
this.inv_resize.of_register(dw_card, 0, 100, 100, 0)
this.inv_resize.of_register(st_title, "ScaletoRight")

inv_resize.of_Register(st_2, 0, 0, 0, 100)
inv_resize.of_Register(st_hor, 0, 100, 100, 0)

if isValid(w_frame_ag) then w_frame_ag.toolbarvisible=false

ib_init_mode = TRUE
ib_update_mode = FALSE

plb_ref.selectitem( 2)
plb_ref.event selectionchanged(2)
m_sprw.post function uf_check_role()
end event

event close;call super::close;if isValid(w_frame_ag) then w_frame_ag.toolbarvisible=true
end event

event activate;call super::activate;if isValid(w_frame_ag) then w_frame_ag.toolbarvisible=false

end event

event closequery;call super::closequery;ib_update_mode = false
end event

event pfc_postopen;call super::pfc_postopen;// ************************************************
// Modified: 18.01.2022	by: Gronskiy
//     What: 	SYBASE-9039 $$HEX58$$21043e043704340430043d0438043504200041043f044004300432043e0447043d0438043a043004200034043b044f0420003f043e0441044004350434043d0438043a043e04320420004104200040043e043b044c044e042000110440043e043a04350440042000320420001004180421042000$$ENDHEX$$
// ************************************************
string ls_pbobject
string ls_item
int li_enabled
int li_plb_idx

im_menu = this.MenuID
inv_menu.of_GetMenuReference (im_menu, "m_from_file", im_item)

ls_item = '$$HEX71$$21043f04380441043e043a042000310440043e043a04350440043e043204200034043b044f0420003004320442043e043c043004420438044704350441043a043e0439042000330435043d04350440043004460438043804200030043a0442043e04320420003804200032044b0433044004430437043a04380420003f043e0420003f0430043f043a0430043c04$$ENDHEX$$'
ls_pbobject = 'w_sprw_all.plb_ref.' + ls_item
li_plb_idx = plb_ref.finditem(ls_item, 0)
select dbo.uf_check_enabled(:ls_pbobject) into :li_enabled from sysusers;
If li_enabled = 0 Then
	plb_ref.deleteitem(li_plb_idx)
End If
im_item.visible = (li_enabled = 1)

//	SYBASE-13903 Gurin
LONG						ll_ret

SetPointer(HourGlass!)

ll_ret = sqlca.usp_check_user_special_right("cdp")

if sqlca.sqlcode < 0 then
	MessageBox("$$HEX10$$18043d0444043e0440043c043004460438044f04$$ENDHEX$$", "$$HEX28$$1e044804380431043a043004200032044b043f043e043b043d0435043d0438044f0420003f0440043e04460435043404430440044b042000$$ENDHEX$$usp_check_user_special_right; " + sqlca.sqlerrtext)
	ll_ret = 0
end if

IF ll_ret <> 1 THEN
	ls_item = '$$HEX21$$21043f044004300432043e0447043d0438043a042000430441043b04430433042000140412041e042304$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)
	
	ls_item = '$$HEX33$$1d0430044104420440043e0439043a0430042000430441043b04430433042000140412041e04230420003f043e0420003f0440043e04340443043a04420430043c04$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)
	
	ls_item = '$$HEX24$$1f043004400430043c043504420440044b0420003d0430044104420440043e0439043a0438042000140412041e042304$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)
	//SYBASE-17830 $$HEX11$$1f043e04340433043e0442043e0432043a0430042000$$ENDHEX$$Sybase (LIS,MIS,GIS,TIM,AIS) $$HEX17$$3a0420003f0440043e043204350440043a0435042000260411042000200424042000$$ENDHEX$$2025. 2025-09-15 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.
	ls_item = '$$HEX13$$1a0430043d0430043b044b0420003f0440043e04340430043604$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX17$$1a0430043d0430043b044b0420003f0440043e0434043004360420001e0421042104$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX13$$2804300431043b043e043d044b04200030043a0442043e043204$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX34$$1104380431043b0438043e04420435043a04300420004804300431043b043e043d043e043204200034043e0433043e0432043e0440043e04320420003804200014042104$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX14$$220438043f044b0420004104350433043c0435043d0442043e043204$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX28$$1d0430044104420440043e0439043a04380420003f043004400430043c043504420440043e04320420003e0442044704350442043e043204$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX35$$1d0430044104420440043e0439043a043804200034043e043f043e043b043d043804420435043b044c043d044b04450420003f043004400430043c043504420440043e043204$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX52$$10043404400435044104300420003f043e043404400430043704340435043b0435043d0438043904200034043b044f04200041043e044504400430043d0435043d0438044f04200030043a0442043e04320420003204200044043e0440043c043004420435042000$$ENDHEX$$PDF $$HEX4$$38043b0438042000$$ENDHEX$$Excel'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX71$$21043f04380441043e043a042000310440043e043a04350440043e043204200034043b044f0420003004320442043e043c043004420438044704350441043a043e0439042000330435043d04350440043004460438043804200030043a0442043e04320420003804200032044b0433044004430437043a04380420003f043e0420003f0430043f043a0430043c04$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX45$$21043f04380441043e043a0420003f0440043e0434043004320446043e043204200034043b044f0420003004320442043e043c043004420438044704350441043a043e0439042000330435043d04350440043004460438043804$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX27$$100434044004350441043004200040043004410441044b043b043a04380420004004350435044104420440043e043204200024042304$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX18$$260435043f043e0447043a04380420003f0440043e0434043004360420001e0421042104$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX29$$21043f044004300432043e0447043d0438043a04200042043504410442043e0432044b04450420003f043004400442043d04350440043e043204$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX30$$1c0430043f043f0438043d0433042000410442044004300445043e0432044b04450420003f0440043e04340443043a0442043e043204200026041104$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX7$$21041a041e04200418041d041304$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX9$$1f0440043e04460435043404430440044b04$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX18$$1f043004400430043c043504420440044b0420003f0440043e0446043504340443044004$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX6$$220438043f04200010041804$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX8$$1f0440043e043204350440043a043804$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX10$$20043504370443043b044c044204300442044b04$$ENDHEX$$0'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX17$$1e0442043204350442044104420435043d043d044b04350420003b04380446043004$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX3$$230420041c04$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX15$$230420041c04200018043d0441044204400443043c0435043d0442044b04$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX15$$230420041c04200018043d0441044204400443043c0435043d0442044b04$$ENDHEX$$-$$HEX10$$20043504370443043b044c044204300442044b04$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX30$$1d0430044104420440043e0439043a0430042000410440043e043a043e04320420003f043504400435044704380441043b0435043d0438044f042000$$ENDHEX$$710-$$HEX1$$1f04$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX25$$14043804300434043e043a0420004f04490438043a04380420003a043e043d04420440043004330435043d0442043e043204$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)

	ls_item = '$$HEX16$$14043804300434043e043a0420003d0430044104420440043e0439043a043804$$ENDHEX$$'
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)
	//SYBASE-17830
	
	ls_item = '$$HEX18$$23044704300441044204380435042000320420003f0440043e0435043a04420435042000$$ENDHEX$$Commission'		// SYBASE-12817  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.  06.11.2025 $$HEX1$$3304$$ENDHEX$$.
	li_plb_idx = plb_ref.finditem(ls_item, 0)
	plb_ref.DeleteItem(li_plb_idx)
	
END IF
//	SYBASE-13903 Gurin

end event

type st_hor from pfc_u_st_splitbar within w_sprw_all
integer x = 1445
integer y = 1204
integer width = 2711
integer height = 80
boolean bringtotop = true
integer weight = 700
fontcharset fontcharset = russiancharset!
long backcolor = 67108864
boolean border = true
borderstyle borderstyle = stylelowered!
end type

event constructor;call super::constructor;this.of_Register(dw_list, ABOVE)
this.of_Register(dw_card, BELOW)
//this.of_SetBarColor(RGB(192, 192, 192))
end event

type st_title from statictext within w_sprw_all
integer x = 1445
integer y = 4
integer width = 2711
integer height = 88
integer textsize = -8
integer weight = 700
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 33554432
long backcolor = 67108864
string text = "                 "
boolean border = true
borderstyle borderstyle = stylelowered!
boolean focusrectangle = false
end type

type plb_ref from pfc_u_plb within w_sprw_all
event ue_find ( )
event ue_copy ( )
integer x = 37
integer width = 1353
integer height = 2660
integer taborder = 10
integer weight = 700
fontcharset fontcharset = russiancharset!
boolean sorted = false
string item[] = {"$$HEX5$$1e041104290418041504$$ENDHEX$$","$$HEX9$$1404380432043804370438043e043d044b04$$ENDHEX$$","$$HEX6$$13043e0440043e0434043004$$ENDHEX$$","$$HEX13$$1a0430043d0430043b044b0420003f0440043e04340430043604$$ENDHEX$$","$$HEX17$$1a0430043d0430043b044b0420003f0440043e0434043004360420001e0421042104$$ENDHEX$$","$$HEX16$$1204380434044b042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$","$$HEX21$$1d04300438043c0435043d043e04320430043d043804350420003a043e043c043f0430043d0438043904$$ENDHEX$$","","$$HEX30$$14041e0413041e0412041e0420042b0420001804200010041a0422042b042000210420001f041e0421042004150414041d0418041a0410041c041804$$ENDHEX$$","$$HEX29$$220438043f044b04200034043e0433043e0432043e0440043e0432042000410420003f043e0441044004350434043d0438043a0430043c043804$$ENDHEX$$","$$HEX21$$1f043e0434043f04380441043804200034043b044f04200034043e0433043e0432043e0440043e043204$$ENDHEX$$","$$HEX16$$1f043e0434043f043804410430043d0442044b04200030043a0442043e043204$$ENDHEX$$","$$HEX17$$1f043e0434043f04380441043804200034043b044f04200030043a0442043e043204$$ENDHEX$$","$$HEX13$$2804300431043b043e043d044b04200030043a0442043e043204$$ENDHEX$$","$$HEX34$$1104380431043b0438043e04420435043a04300420004804300431043b043e043d043e043204200034043e0433043e0432043e0440043e04320420003804200014042104$$ENDHEX$$","$$HEX21$$21043f044004300432043e0447043d0438043a042000430441043b04430433042000140412041e042304$$ENDHEX$$","$$HEX33$$1d0430044104420440043e0439043a0430042000430441043b04430433042000140412041e04230420003f043e0420003f0440043e04340443043a04420430043c04$$ENDHEX$$","$$HEX24$$1f043004400430043c043504420440044b0420003d0430044104420440043e0439043a0438042000140412041e042304$$ENDHEX$$","","$$HEX9$$220410042004180424042b0420001a041204$$ENDHEX$$","$$HEX18$$210442044004300445043e0432044b04350420003f0440043e04340443043a0442044b04$$ENDHEX$$","$$HEX11$$2004300437043c04350440043d043e04410442043804$$ENDHEX$$","$$HEX16$$220438043f044b0420003f0440043e043b043e043d0433043004460438043804$$ENDHEX$$","$$HEX13$$220438043f044b0420004404400430043d044804380437044b04$$ENDHEX$$","$$HEX21$$21043f043e0441043e0431044b0420003e043f043b04300442044b0420003f04400435043c0438043804$$ENDHEX$$","$$HEX14$$220438043f044b0420004104350433043c0435043d0442043e043204$$ENDHEX$$"," ","$$HEX6$$1f0420041e04270418041504$$ENDHEX$$","$$HEX13$$1a043b043004410441043804440438043a04300442043e044004$$ENDHEX$$","$$HEX28$$1d0430044104420440043e0439043a04380420003f043004400430043c043504420440043e04320420003e0442044704350442043e043204$$ENDHEX$$","$$HEX35$$1d0430044104420440043e0439043a043804200034043e043f043e043b043d043804420435043b044c043d044b04450420003f043004400430043c043504420440043e043204$$ENDHEX$$","$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$","$$HEX13$$220438043f044b0420004804300431043b043e043d043e043204$$ENDHEX$$","$$HEX20$$2804300431043b043e043d04200034043b044f042000400435043a0432043504410442043e043204$$ENDHEX$$","$$HEX52$$10043404400435044104300420003f043e043404400430043704340435043b0435043d0438043904200034043b044f04200041043e044504400430043d0435043d0438044f04200030043a0442043e04320420003204200044043e0440043c043004420435042000$$ENDHEX$$PDF $$HEX4$$38043b0438042000$$ENDHEX$$Excel","$$HEX71$$21043f04380441043e043a042000310440043e043a04350440043e043204200034043b044f0420003004320442043e043c043004420438044704350441043a043e0439042000330435043d04350440043004460438043804200030043a0442043e04320420003804200032044b0433044004430437043a04380420003f043e0420003f0430043f043a0430043c04$$ENDHEX$$","$$HEX51$$21043f04380441043e043a0420003f0440043e0434043004320446043e043204200034043b044f0420003004320442043e043c043004420438044704350441043a043e0439042000330435043d04350440043004460438043804200030043a0442043e043204$$ENDHEX$$","$$HEX13$$2804300431043b043e043d044b0420003f043804410435043c04$$ENDHEX$$","$$HEX40$$11043b043e043a04380440043e0432043a043004200032044b043f043b043004420420001a04120420003f043e042000380441043a043e0432043e04390420003404300432043d043e04410442043804$$ENDHEX$$","$$HEX9$$18043c043f043e0440044204350440044b04$$ENDHEX$$","$$HEX9$$18043c043f043e0440044204350440044b04$$ENDHEX$$-$$HEX5$$3c04300440043a043804$$ENDHEX$$","$$HEX52$$21043f044004300432043e0447043d0438043a0420003c04300440043e043a04200034043b044f0420003d0430044104420440043e0439043a043804200038043c043f043e04400442043504400441043a043804450420003f0440043e043304400430043c043c04$$ENDHEX$$","$$HEX10$$21044204300432043a04300420001d0414042104$$ENDHEX$$","$$HEX8$$220438043f044b0420001a041a042204$$ENDHEX$$","$$HEX27$$100434044004350441043004200040043004410441044b043b043a04380420004004350435044104420440043e043204200024042304$$ENDHEX$$","$$HEX53$$100434044004350441043004200040043004410441044b043b043a043804200041043e043e043104490435043d043804390420003e04310420003e044804380431043a0430044504200038043d04420435043304400430044604380438042000410420001e0421042104$$ENDHEX$$","$$HEX18$$1a043e0434044b0420004104430431044a0435043a0442043e0432042000200424042000$$ENDHEX$$($$HEX5$$1a041b04100414042004$$ENDHEX$$)","$$HEX18$$260435043f043e0447043a04380420003f0440043e0434043004360420001e0421042104$$ENDHEX$$","$$HEX29$$21043f044004300432043e0447043d0438043a04200042043504410442043e0432044b04450420003f043004400442043d04350440043e043204$$ENDHEX$$","$$HEX33$$21043f044004300432043e0447043d0438043a042000410442044004300445043e0432044b04450420003f0440043e04340443043a0442043e043204200026041104$$ENDHEX$$","$$HEX30$$1c0430043f043f0438043d0433042000410442044004300445043e0432044b04450420003f0440043e04340443043a0442043e043204200026041104$$ENDHEX$$","$$HEX34$$1f043e0441044004350434043d0438043a0438042000410420004d043b0435043a04420440043e043d043d044b043c0438042000430441043b044304330430043c043804$$ENDHEX$$","$$HEX22$$1f043e0441044004350434043d0438043a04380420003104350437042000420430044004380444043e043204$$ENDHEX$$","$$HEX25$$21043504400442043804440438043a0430044204200023041a042d041f0420003a0435043c04200032044b04340430043d04$$ENDHEX$$","$$HEX11$$220438043f044b04200041043204350440043a043804$$ENDHEX$$","$$HEX18$$23044704300441044204380435042000320420003f0440043e0435043a04420435042000$$ENDHEX$$Commission","$$HEX7$$21043f04380441043a0438042000$$ENDHEX$$Email $$HEX12$$34043b044f0420003e0442043f044004300432043a043804$$ENDHEX$$","","$$HEX7$$21041a041e04200418041d041304$$ENDHEX$$","$$HEX9$$1f0440043e04460435043404430440044b04$$ENDHEX$$","$$HEX18$$1f043004400430043c043504420440044b0420003f0440043e0446043504340443044004$$ENDHEX$$","$$HEX6$$220438043f04200010041804$$ENDHEX$$","$$HEX8$$1f0440043e043204350440043a043804$$ENDHEX$$","$$HEX10$$20043504370443043b044c044204300442044b04$$ENDHEX$$0","$$HEX18$$1e04420432043504420441044204320435043d043d044b04350420003b04380446043004$$ENDHEX$$","","$$HEX3$$230420041c04$$ENDHEX$$","$$HEX15$$230420041c04200018043d0441044204400443043c0435043d0442044b04$$ENDHEX$$","$$HEX15$$230420041c04200018043d0441044204400443043c0435043d0442044b04$$ENDHEX$$-$$HEX10$$20043504370443043b044c044204300442044b04$$ENDHEX$$","","$$HEX19$$210440043e043a04380420003f043504400435044704380441043b0435043d0438044f042000$$ENDHEX$$710$$HEX1$$3f04$$ENDHEX$$","$$HEX25$$210440043e043a04380420003f043504400435044704380441043b0435043d0438044f0420003f04400435043c0438043804$$ENDHEX$$","$$HEX30$$1d0430044104420440043e0439043a0430042000410440043e043a043e04320420003f043504400435044704380441043b0435043d0438044f042000$$ENDHEX$$710-$$HEX1$$1f04$$ENDHEX$$","$$HEX25$$14043804300434043e043a0420004f04490438043a04380420003a043e043d04420440043004330435043d0442043e043204$$ENDHEX$$","$$HEX16$$14043804300434043e043a0420003d0430044104420440043e0439043a043804$$ENDHEX$$"}
integer itempictureindex[] = {2,1,1,1,1,1,1,0,2,1,1,1,1,1,1,1,1,1,0,2,1,1,1,1,1,1,0,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,2,1,1,1,1,1,1,0,2,1,1,0,2,1,1,1,1}
string picturename[] = {"Where!","CreateLibrary5!"}
end type

event ue_find();dw_list.event ue_find( )
end event

event ue_copy();dw_list.event ue_copy( )
end event

event selectionchanged;call super::selectionchanged;// ************************************************
// Modified: 	26.01.2021	by: Gronskiy
//     What: 	SYBASE-7621 $$HEX3$$100418042104$$ENDHEX$$. $$HEX9$$18043c043f043e0440044204350440044b04$$ENDHEX$$. $$HEX53$$14043e043104300432043b0435043d043804350420003c043e04340435043b0435043904200034043b044f0420004404350434043504400430043b044c043d043e04390420003f0440043e043304400430043c043c044b0420001c043504400441043504340435044104$$ENDHEX$$
// ************************************************
// Modified: 19.02.2021	by: Gronskiy
//     What: 	SYBASE-7729 $$HEX3$$100418042104$$ENDHEX$$. $$HEX59$$21043e043704340430043d04380435042000380420003d0430044104420440043e0439043a043004200041043f044004300432043e0447043d0438043a0430042000410440043e043a043e04320420003f043504400435044704380441043b0435043d0438044f0420003f04400435043c0438043904$$ENDHEX$$
// ************************************************
// Modified: 18.01.2022	by: Gronskiy
//     What: 	SYBASE-9039 $$HEX58$$21043e043704340430043d0438043504200041043f044004300432043e0447043d0438043a043004200034043b044f0420003f043e0441044004350434043d0438043a043e04320420004104200040043e043b044c044e042000110440043e043a04350440042000320420001004180421042000$$ENDHEX$$
// ************************************************
//	SYBASE-12950	Gurin	05-08-2024	$$HEX20$$14043e043104300432043b0435043d043804350420003f044004380437043d0430043a0430042000$$ENDHEX$$"$$HEX10$$420438043f04200041043204350440043a043804$$ENDHEX$$"
//	d_ref_entity_report_reconciliation_list
// ************************************************
//  SYBASE-14785  $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 25.09.2024 
//	$$HEX21$$21043e043704340430043d0438043504200041043f044004300432043e0447043d0438043a0430042000$$ENDHEX$$"$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$"
//	d_entity_miscellany_cr_list
//	d_entity_miscellany_cr_card
// ************************************************
//	SYBASE-14805	ABogachenkov	16.10.2024	$$HEX51$$21043f04380441043e043a0420003f0440043e0434043004320446043e043204200034043b044f0420003004320442043e043c043004420438044704350441043a043e0439042000330435043d04350440043004460438043804200030043a0442043e043204$$ENDHEX$$
//	d_ref_sellers_report
//
// SYBASE-15837  ABogachenkov	23.12.2024	$$HEX47$$2804300431043b043e043d044b0420003f043804410435043c04200034043b044f0420003e0442043f044004300432043a04380420003e0442044704350442043e04320420003f043e0420003f0440043e04340430043204460430043c04$$ENDHEX$$
// d_ref_email_tmpl_list
// ************************************************
//	SYBASE-14991  $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 14.10.2024
//	$$HEX21$$21043e043704340430043d0438043504200041043f044004300432043e0447043d0438043a0430042000$$ENDHEX$$"$$HEX25$$14043804300434043e043a0420004f04490438043a04380420003a043e043d04420440043004330435043d0442043e043204$$ENDHEX$$"
//	d_ais_diadoc_agent_list
//	d_ais_diadoc_agent_card
//
//	$$HEX21$$21043e043704340430043d0438043504200041043f044004300432043e0447043d0438043a0430042000$$ENDHEX$$"$$HEX16$$14043804300434043e043a0420003d0430044104420440043e0439043a043804$$ENDHEX$$"
//	d_ais_diadoc_setup_list		
//	d_ais_diadoc_setup_card
// ************************************************
// SYBASE-18076 $$HEX58$$23043204350434043e043c043b0435043d0438043504200038043704200010041804210420003e04310420003e043a043e043d04470430043d0438043804200034043e0432043504400435043d043d043e04410442043504390420003804200034043e0433043e0432043e0440043e0432042000$$ENDHEX$$29.12.2025 ABogachenkov
// $$HEX21$$21043e043704340430043d0438043504200041043f044004300432043e0447043d0438043a0430042000$$ENDHEX$$"$$HEX7$$21043f04380441043a0438042000$$ENDHEX$$Email $$HEX12$$34043b044f0420003e0442043f044004300432043a043804$$ENDHEX$$"
///////////////////////////////////////////////////////
string ls_item
boolean lb_init
boolean lb_copy, lb_find
long ll_index

If IsValid(im_item) Then im_item.enabled = false //SYBASE-9039

lb_copy = false
lb_find = false
 uf_check_save()
is_sort = "id A"
ls_item = this.selecteditem( )
SetMicrohelp(ls_item)
st_title.text = ls_item
st_hor.text = ls_item + ". $$HEX8$$1a043004400442043e0447043a043004$$ENDHEX$$"
lb_init = TRUE
dw_card.dataobject = 'd_ref_base_card'
if is_filter <> '' then 
	is_filter=''
	dw_list.setfilter( '')
	dw_list.filter( )
	dw_card.setfilter( '')
	dw_card.filter( )
end if	
choose case ls_item
	//     $$HEX5$$1e041104290418041504$$ENDHEX$$
	case "$$HEX9$$1404380432043804370438043e043d044b04$$ENDHEX$$"
		dw_list.dataobject = 'd_division_ref'		
		dw_card.dataobject = 'd_division_ref_free'		
		lb_init = FALSE
		lb_copy = false
		lb_find = false
	case "$$HEX6$$13043e0440043e0434043004$$ENDHEX$$"
		dw_list.dataobject = 'd_city_ref'		
		dw_card.dataobject = 'd_city_ref_free'		
		lb_init = FALSE
		lb_copy = false
		lb_find = false
	case "$$HEX13$$1a0430043d0430043b044b0420003f0440043e04340430043604$$ENDHEX$$"
		dw_list.dataobject = 'd_reception_area_list_ref'		
		dw_card.dataobject = 'd_reception_area_list_ref_free'		
		lb_init = FALSE
		lb_copy = false
		lb_find = false
//SYBASE-5333 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 12.02.2019	
case "$$HEX17$$1a0430043d0430043b044b0420003f0440043e0434043004360420001e0421042104$$ENDHEX$$"
		dw_list.dataobject = 'd_reception_area_OSS_list_ref'		
		dw_card.dataobject = 'd_reception_area_OSS_list_ref_free'		
		lb_init = True
		is_sort = "#1 A"
		lb_copy = false
		lb_find = false
	case "$$HEX16$$1204380434044b042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$"
		dw_list.dataobject = 'd_ais_cat_insure_kind'		
		dw_card.dataobject = 'd_ais_cat_insure_kind_free'		
		lb_init = FALSE
		lb_copy = false
		lb_find = false
		//SYBASE-4765 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 03.04.2018 $$HEX1$$3304$$ENDHEX$$. 
	case "$$HEX21$$1d04300438043c0435043d043e04320430043d043804350420003a043e043c043f0430043d0438043904$$ENDHEX$$"
		dw_list.dataobject = 'd_ref_our_company_name'		
		dw_card.dataobject = 'd_ref_our_company_name_free'		
		lb_init = FALSE
		lb_copy = false
		lb_find = false
//	case "$$HEX14$$1f043e043404400430043704340435043b0435043d0438044f042000$$ENDHEX$$($$HEX4$$11041e0421042104$$ENDHEX$$)"
//		dw_list.dataobject = ''		
//		dw_card.dataobject = ''		
//		lb_init = FALSE
//		lb_copy = false
//		lb_find = false
//	case "$$HEX10$$14043e043b0436043d043e044104420438042000$$ENDHEX$$($$HEX4$$11041e0421042104$$ENDHEX$$)"
//		dw_list.dataobject = ''		
//		dw_card.dataobject = ''		
//		lb_init = FALSE
//		lb_copy = false
//		lb_find = false
		
	//    $$HEX24$$14041e0413041e0412041e0420042b042000210420001f041e0421042004150414041d0418041a0410041c0418040900$$ENDHEX$$
	case "$$HEX29$$220438043f044b04200034043e0433043e0432043e0440043e0432042000410420003f043e0441044004350434043d0438043a0430043c043804$$ENDHEX$$"
		dw_list.dataobject = 'd_ais_cat_basis_type'		
		dw_card.dataobject = 'd_ais_cat_basis_type_card'		
		lb_init = FALSE
		lb_copy = false
		lb_find = false
//	case "$$HEX18$$21043f043e0441043e0431044b04200032044b043f043b04300442044b0420001a041204$$ENDHEX$$"
//		dw_list.dataobject = ''		
//		dw_card.dataobject = ''		
//		lb_init = FALSE
//		lb_copy = false
//		lb_find = false
	case "$$HEX21$$1f043e0434043f04380441043804200034043b044f04200034043e0433043e0432043e0440043e043204$$ENDHEX$$"
		dw_list.dataobject = 'd_report_signature_list_for_sprw'		
		dw_card.dataobject = 'd_report_signature_card_for_sprw'		
		lb_init = FALSE
		lb_copy = true
		lb_find = true
	case "$$HEX17$$1f043e0434043f04380441043804200034043b044f04200030043a0442043e043204$$ENDHEX$$"
		dw_list.dataobject = 'd_agent_report_sign'		
		dw_card.dataobject = 'd_agent_report_sign_card'		
		lb_init = FALSE
		lb_copy = false
		lb_find = false
	case "$$HEX16$$1f043e0434043f043804410430043d0442044b04200030043a0442043e043204$$ENDHEX$$"
		dw_list.dataobject = 'd_ag_report_sign_list'		
		dw_card.dataobject = 'd_ag_report_sign_free'		
		lb_init = FALSE
		lb_copy = false
		lb_find = false	
	
	//    $$HEX9$$220410042004180424042b0420001a041204$$ENDHEX$$
	case "$$HEX18$$210442044004300445043e0432044b04350420003f0440043e04340443043a0442044b04$$ENDHEX$$"
		dw_list.dataobject = 'd_ais_cat_product'		
		dw_card.dataobject = 'd_ais_cat_product_card'		
		lb_init = FALSE
		lb_copy = false
		lb_find = false
//	case "$$HEX14$$1e0441043e0431044b0435042000430441043b043e04320438044f04$$ENDHEX$$"
//		dw_list.dataobject = ''		
//		dw_card.dataobject = ''		
//		lb_init = FALSE
	case "$$HEX11$$2004300437043c04350440043d043e04410442043804$$ENDHEX$$"
		dw_list.dataobject = 'd_ais_cat_tafiff_dimension'		
		dw_card.dataobject = 'd_ais_cat_tafiff_dimension_card'		
		lb_init = FALSE
		lb_copy = false
		lb_find = false
	case "$$HEX16$$220438043f044b0420003f0440043e043b043e043d0433043004460438043804$$ENDHEX$$"
		dw_list.dataobject = 'd_ais_cat_prolongation_type'		
		dw_card.dataobject = 'd_ais_cat_prolongation_type_card'		
		lb_init = FALSE
		lb_copy = false
		lb_find = false
	case "$$HEX13$$220438043f044b0420004404400430043d044804380437044b04$$ENDHEX$$"
		dw_list.dataobject = 'd_ais_cat_fransh_type'		
		dw_card.dataobject = 'd_ais_cat_fransh_type_card'		
		lb_init = FALSE
		lb_copy = false
		lb_find = false
	
  case "$$HEX14$$220438043f044b0420004104350433043c0435043d0442043e043204$$ENDHEX$$"   // SYBASE-3054 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 01.09.2015
		dw_list.dataobject = 'd_ais_cat_segment_type'	
		dw_card.dataobject = 'd_ais_cat_segment_type_card'		
		lb_init = FALSE
		lb_copy = false
		lb_find = false
	
	case "$$HEX18$$2804300431043b043e043d044b04200034043e0433043e0432043e0440043e0432042000$$ENDHEX$$($$HEX2$$10041404$$ENDHEX$$)"
		dw_list.dataobject = 'd_ais_cat_agreement_template'		
		dw_card.dataobject = 'd_ais_cat_agreement_template_card'		
		lb_init = FALSE
		lb_copy = false
		lb_find = false
	case "$$HEX21$$21043f043e0441043e0431044b0420003e043f043b04300442044b0420003f04400435043c0438043804$$ENDHEX$$"
		dw_list.dataobject = 'd_ais_cat_premium_pay_type'		
		dw_card.dataobject = 'd_ais_cat_premium_pay_type_card'		
		lb_init = FALSE
		lb_copy = false
		lb_find = false
	case "$$HEX13$$1a043b043004410441043804440438043a04300442043e044004$$ENDHEX$$"
		dw_list.dataobject = 'd_ref_classified'
		dw_card.dataobject = 'd_ref_classified_free'
		lb_copy = false
		lb_find = false
	case "$$HEX28$$1d0430044104420440043e0439043a04380420003f043004400430043c043504420440043e04320420003e0442044704350442043e043204$$ENDHEX$$"
			dw_list.dataobject = 'd_ref_report_param'		
			dw_card.dataobject = 'd_ref_report_param_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false
		case "$$HEX13$$220438043f044b0420004804300431043b043e043d043e043204$$ENDHEX$$"
			dw_list.dataobject = 'd_project_sprw'		
			dw_card.dataobject = 'd_project_sprw_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false	
		case "$$HEX34$$1104380431043b0438043e04420435043a04300420004804300431043b043e043d043e043204200034043e0433043e0432043e0440043e04320420003804200014042104$$ENDHEX$$"
			dw_list.dataobject = 'd_ref_agreement_template_list'		
			dw_card.dataobject = 'd_ref_agreement_template_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false	
		case '$$HEX13$$2804300431043b043e043d044b04200030043a0442043e043204$$ENDHEX$$'
			dw_list.dataobject = 'd_ref_act_template_list'		
			dw_card.dataobject = 'd_ref_act_template_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false
		
		case "$$HEX20$$2804300431043b043e043d04200034043b044f042000400435043a0432043504410442043e043204$$ENDHEX$$"
			dw_list.dataobject = 'd_ref_l_subj_bld_list'		
			dw_card.dataobject = 'd_ref_l_subj_bld_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false		
		
		case "$$HEX9$$1f0440043e04460435043404430440044b04$$ENDHEX$$"
			dw_list.dataobject = 'd_ref_score_procedure'		
			dw_card.dataobject = 'd_ref_score_procedure_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false		
		case "$$HEX18$$1f043004400430043c043504420440044b0420003f0440043e0446043504340443044004$$ENDHEX$$"
			dw_list.dataobject = 'd_ref_score_criteria'		
			dw_card.dataobject = 'd_ref_score_criteria_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false	
		case "$$HEX6$$220438043f04200010041804$$ENDHEX$$"
			dw_list.dataobject = 'd_ref_score_ai_type'		
			dw_card.dataobject = 'd_ref_score_ai_type_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false
		case "$$HEX8$$1f0440043e043204350440043a043804$$ENDHEX$$"
			dw_list.dataobject = 'd_ref_score_check_type'		
			dw_card.dataobject = 'd_ref_score_check_type_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false
		case "$$HEX10$$20043504370443043b044c044204300442044b04$$ENDHEX$$"
			dw_list.dataobject = 'd_ref_score_result'		
			dw_card.dataobject = 'd_ref_score_result_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false
		case "$$HEX18$$1e04420432043504420441044204320435043d043d044b04350420003b04380446043004$$ENDHEX$$"
			dw_list.dataobject = 'd_ref_score_face'		
			dw_card.dataobject = 'd_ref_score_face_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false	
		case "$$HEX35$$1d0430044104420440043e0439043a043804200034043e043f043e043b043d043804420435043b044c043d044b04450420003f043004400430043c043504420440043e043204$$ENDHEX$$"
			dw_list.dataobject = 'd_ref_param_colcat'		
			dw_card.dataobject = 'd_ref_param_colcat_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false		
			
		// SYBASE-3008 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 27.07.2015
		case "$$HEX52$$10043404400435044104300420003f043e043404400430043704340435043b0435043d0438043904200034043b044f04200041043e044504400430043d0435043d0438044f04200030043a0442043e04320420003204200044043e0440043c043004420435042000$$ENDHEX$$PDF $$HEX4$$38043b0438042000$$ENDHEX$$Excel"	
			dw_list.dataobject = 'd_ref_pdf_location'		
			dw_card.dataobject = 'd_ref_pdf_location_card'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false	
			
		//SYBASE-9039
		case "$$HEX71$$21043f04380441043e043a042000310440043e043a04350440043e043204200034043b044f0420003004320442043e043c043004420438044704350441043a043e0439042000330435043d04350440043004460438043804200030043a0442043e04320420003804200032044b0433044004430437043a04380420003f043e0420003f0430043f043a0430043c04$$ENDHEX$$"
			dw_list.dataobject = 'd_ref_pdf_location_9039'		
			dw_card.dataobject = 'd_ref_pdf_location_card_9039'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false
			im_item.enabled = true
		
		// SYBASE-3330 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 18.04.2016
		case "$$HEX40$$11043b043e043a04380440043e0432043a043004200032044b043f043b043004420420001a04120420003f043e042000380441043a043e0432043e04390420003404300432043d043e04410442043804$$ENDHEX$$"	
			dw_list.dataobject = 'd_ref_ais_cat_closed_period'		
			dw_card.dataobject = 'd_ref_ais_cat_closed_period_card'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false		
		//SYBASE-3919 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 08.02.2017 
		case "$$HEX21$$21043f044004300432043e0447043d0438043a042000430441043b04430433042000140412041e042304$$ENDHEX$$"	
				dw_list.dataobject = 'd_ref_act_services'		
				dw_card.dataobject = 'd_ref_act_services_free'		
				lb_init = FALSE
				lb_copy = false
				lb_find = false	
		//SYBASE-3919 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 08.02.2017 
		case "$$HEX33$$1d0430044104420440043e0439043a0430042000430441043b04430433042000140412041e04230420003f043e0420003f0440043e04340443043a04420430043c04$$ENDHEX$$"	
				dw_list.dataobject = 'd_ref_act_setup_dvou'		
				dw_card.dataobject = 'd_ref_act_setup_dvou_free'		
				lb_init = FALSE
				lb_copy = false
				lb_find = false	
		//SYBASE-3919 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 09.02.2017 
		case "$$HEX24$$1f043004400430043c043504420440044b0420003d0430044104420440043e0439043a0438042000140412041e042304$$ENDHEX$$"	
				dw_list.dataobject = 'd_ref_act_param_dvou'		
				dw_card.dataobject = 'd_ref_act_param_dvou_free'		
				lb_init = FALSE
				lb_copy = false
				lb_find = false		
		//SYBASE-4397 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 27.09.2017
		case "$$HEX15$$230420041c04200018043d0441044204400443043c0435043d0442044b04$$ENDHEX$$"
			//if (sqlca.usp_check_role(sqlca.logid, 'r_golden_uvr') > 0) or gnv_app.ib_admin_role then
			if (sqlca.usp_check_role(sqlca.logid, 'r_golden_uvr') > 0) then
				//gs_logid
				dw_list.dataobject = 'd_ref_score_tools'		
				dw_card.dataobject = 'd_ref_score_tools_free'		
			else
				dw_list.dataobject = ''		
				dw_card.dataobject = ''		
			end if
			lb_init = FALSE
			lb_copy = false
			lb_find = false
		case "$$HEX15$$230420041c04200018043d0441044204400443043c0435043d0442044b04$$ENDHEX$$-$$HEX10$$20043504370443043b044c044204300442044b04$$ENDHEX$$"
			//if (sqlca.usp_check_role(sqlca.logid, 'r_golden_uvr') > 0) or gnv_app.ib_admin_role then
			if (sqlca.usp_check_role(sqlca.logid, 'r_golden_uvr') > 0) then
				dw_list.dataobject = 'd_ref_score_tools_result'		
				dw_card.dataobject = 'd_ref_score_tools_result_free'		
			else
				dw_list.dataobject = ''		
				dw_card.dataobject = ''		
			end if
			lb_init = FALSE
			lb_copy = false
			lb_find = false
		//SYBASE-4397 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 27.09.2017 - $$HEX13$$3a043e043d04350446042000320441044204300432043a043804$$ENDHEX$$
		//SYBASE-4681 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 04.04.2018. $$HEX15$$1f043e0435043a044204200018043c043f043e0440044204350440044b04$$ENDHEX$$
		//$$HEX22$$21043f044004300432043e0447043d0438043a04200038043c043f043e0440044204350440043e0432042000$$ENDHEX$$($$HEX7$$400430043704340435043b042000$$ENDHEX$$"$$HEX6$$1f0440043e04470438043504$$ENDHEX$$")
		case "$$HEX9$$18043c043f043e0440044204350440044b04$$ENDHEX$$"
			dw_list.dataobject = 'd_ref_importers_programm'		
			dw_card.dataobject = 'd_ref_importers_programm_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false
		//$$HEX28$$21043f044004300432043e0447043d0438043a0420003c04300440043e043a04200038043c043f043e0440044204350440043e0432042000$$ENDHEX$$($$HEX7$$400430043704340435043b042000$$ENDHEX$$"$$HEX6$$1f0440043e04470438043504$$ENDHEX$$")
		case "$$HEX9$$18043c043f043e0440044204350440044b04$$ENDHEX$$-$$HEX5$$3c04300440043a043804$$ENDHEX$$"
			dw_list.dataobject = 'd_ref_importers_car_brand'		
			dw_card.dataobject = 'd_ref_importers_car_brand_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false
		case "$$HEX52$$21043f044004300432043e0447043d0438043a0420003c04300440043e043a04200034043b044f0420003d0430044104420440043e0439043a043804200038043c043f043e04400442043504400441043a043804450420003f0440043e043304400430043c043c04$$ENDHEX$$"	//SYBASE-7621
			dw_list.dataobject = 'd_ref_importers_car_brand_model'		
			dw_card.dataobject = 'd_ref_importers_car_brand_model_card'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false
		case "$$HEX10$$21044204300432043a04300420001d0414042104$$ENDHEX$$"
			dw_list.dataobject = 'd_ref_nds_rate_list'		
			dw_card.dataobject = 'd_ref_nds_rate_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false
		//SYBASE-5706 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 15.10.2019			
		case "$$HEX8$$220438043f044b0420001a041a042204$$ENDHEX$$"
			dw_list.dataobject = 'd_ref_kkt_list'		
			dw_card.dataobject = 'd_ref_kkt_card'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false
		//$$HEX36$$1a043e043d04350446042000320441044204320430043a043804200021043f044004300432043e0447043d0438043a04200038043c043f043e0440044204350440043e0432042000$$ENDHEX$$($$HEX7$$400430043704340435043b042000$$ENDHEX$$"$$HEX6$$1f0440043e04470438043504$$ENDHEX$$")
		//SYBASE-6903 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 12.08.2020			
		case "$$HEX27$$100434044004350441043004200040043004410441044b043b043a04380420004004350435044104420440043e043204200024042304$$ENDHEX$$"
			dw_list.dataobject = 'd_ref_reestr_sent_address_list'		
			dw_card.dataobject = 'd_ref_reestr_sent_address_card'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false
		//$$HEX53$$1a043e043d04350446042000320441044204320430043a043804200021043f044004300432043e0447043d0438043a042000100434044004350441043004200040043004410441044b043b043a04380420004004350435044104420440043e0432042000240423042000$$ENDHEX$$($$HEX7$$400430043704340435043b042000$$ENDHEX$$"$$HEX6$$1f0440043e04470438043504$$ENDHEX$$")
		
		//SYBASE-11113 $$HEX13$$11043e04330430043a043e04320441043a043804390420001804$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 18.01.2023
		case "$$HEX53$$100434044004350441043004200040043004410441044b043b043a043804200041043e043e043104490435043d043804390420003e04310420003e044804380431043a0430044504200038043d04420435043304400430044604380438042000410420001e0421042104$$ENDHEX$$"
			dw_list.dataobject = 'd_err_oss_sent_address_list'	
			dw_card.dataobject = 'd_err_oss_sent_address_card'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false
		//$$HEX79$$1a043e043d04350446042000320441044204320430043a043804200021043f044004300432043e0447043d0438043a042000100434044004350441043004200040043004410441044b043b043a043804200041043e043e043104490435043d043804390420003e04310420003e044804380431043a0430044504200038043d04420435043304400430044604380438042000410420001e04210421042000$$ENDHEX$$($$HEX7$$400430043704340435043b042000$$ENDHEX$$"$$HEX6$$1f0440043e04470438043504$$ENDHEX$$")

		//SYBASE-7698 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 16.02.2021			
		case "$$HEX18$$1a043e0434044b0420004104430431044a0435043a0442043e0432042000200424042000$$ENDHEX$$($$HEX5$$1a041b04100414042004$$ENDHEX$$)"
			dw_list.dataobject = 'd_ref_code_region_kladr'		
			dw_card.dataobject = 'd_ref_code_region_kladr_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false
		//$$HEX43$$1a043e043d04350446042000320441044204300432043a043804200021043f044004300432043e0447043d0438043a0420001a043e0434044b0420004104430431044a0435043a0442043e0432042000200424042000$$ENDHEX$$($$HEX5$$1a041b04100414042004$$ENDHEX$$) ($$HEX7$$400430043704340435043b042000$$ENDHEX$$"$$HEX6$$1f0440043e04470438043504$$ENDHEX$$")
		//SYBASE-7367 $$HEX25$$100418042104200012044b043f043004340430044e04490438043904200041043f04380441043e043a04200026041f042000$$ENDHEX$$2021-04-08 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.
		case "$$HEX18$$260435043f043e0447043a04380420003f0440043e0434043004360420001e0421042104$$ENDHEX$$" 
			dw_list.dataobject = 'd_ref_chains_sales_oss'		
			dw_card.dataobject = 'd_ref_chains_sales_oss_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false
		//$$HEX44$$1a043e043d04350446042000320441044204300432043a043804200021043f044004300432043e0447043d0438043a042000260435043f043e0447043a04380420003f0440043e0434043004360420001e04210421042000$$ENDHEX$$($$HEX7$$400430043704340435043b042000$$ENDHEX$$"$$HEX6$$1f0440043e04470438043504$$ENDHEX$$")
		//<!-- SYBASE-7729
		case "$$HEX25$$210440043e043a04380420003f043504400435044704380441043b0435043d0438044f0420003f04400435043c0438043804$$ENDHEX$$" 
			dw_list.dataobject = 'd_ref_term_premium_transfer_list'		
			dw_card.dataobject = 'd_ref_term_premium_transfer_card'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false
		//-->
		//
		case "$$HEX29$$21043f044004300432043e0447043d0438043a04200042043504410442043e0432044b04450420003f043004400442043d04350440043e043204$$ENDHEX$$"
			dw_list.dataobject = 'd_ref_ais_entity_test_partners_list'		
			dw_card.dataobject = 'd_ref_ais_entity_test_partners_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false			
		case "$$HEX30$$1c0430043f043f0438043d0433042000410442044004300445043e0432044b04450420003f0440043e04340443043a0442043e043204200026041104$$ENDHEX$$"
			dw_list.dataobject = 'd_ref_ais_cat_product_cb_list'		
			dw_card.dataobject = 'd_ref_ais_cat_product_cb_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false			
		case "$$HEX33$$21043f044004300432043e0447043d0438043a042000410442044004300445043e0432044b04450420003f0440043e04340443043a0442043e043204200026041104$$ENDHEX$$"
			dw_list.dataobject = 'd_ref_ais_cat_product_cb_ref_list'		
			dw_card.dataobject = 'd_ref_ais_cat_product_cb_ref_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false	
		case "$$HEX34$$1f043e0441044004350434043d0438043a0438042000410420004d043b0435043a04420440043e043d043d044b043c0438042000430441043b044304330430043c043804$$ENDHEX$$"
			dw_list.dataobject = 'd_ref_ais_entity_e_service_list'		
			dw_card.dataobject = 'd_ref_ais_entity_e_service_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false	
		case "$$HEX22$$1f043e0441044004350434043d0438043a04380420003104350437042000420430044004380444043e043204$$ENDHEX$$"
			dw_list.dataobject = 'd_ref_ais_entity_e_service_nt_list'		
			dw_card.dataobject = 'd_ref_ais_entity_e_service_nt_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false	
		case "$$HEX11$$220438043f044b04200041043204350440043a043804$$ENDHEX$$"		//$$HEX7$$400430043704340435043b042000$$ENDHEX$$"$$HEX6$$1f0440043e04470438043504$$ENDHEX$$" //SYBASE-12950 Gurin
			dw_list.dataobject = 'd_ref_entity_report_reconciliation_list'		
			dw_card.dataobject = 'd_ref_entity_report_reconciliation_edit'		
			lb_init = FALSE
			lb_copy = FALSE
			lb_find = FALSE
		case "$$HEX18$$23044704300441044204380435042000320420003f0440043e0435043a04420435042000$$ENDHEX$$Commission"		//$$HEX7$$400430043704340435043b042000$$ENDHEX$$"$$HEX6$$1f0440043e04470438043504$$ENDHEX$$" //SYBASE-12950 Gurin
			dw_list.dataobject = 'd_Reception_Area_Commission_ref_list'		
			dw_card.dataobject = 'd_Reception_Area_Commission_ref_edit'		
			lb_init = FALSE
			lb_copy = FALSE
			lb_find = FALSE

		case "$$HEX25$$21043504400442043804440438043a0430044204200023041a042d041f0420003a0435043c04200032044b04340430043d04$$ENDHEX$$"
			// $$HEX12$$11043e04330430043a043e04320441043a04380439042000$$ENDHEX$$06.03.2023 SYBASE-11292
			// $$HEX21$$1d04100420001e0421041d041e041204150420002204100411041b04180426042b042000200020002000$$ENDHEX$$dbo.doc_issue_place    $$HEX8$$2104140415041b04100422042c042000$$ENDHEX$$DW $$HEX31$$41043f04380441043a0430042000380420003f0440043e0441043c043e04420440043004200041043f044004300432043e0447043d0438043a0430042000$$ENDHEX$$
			dw_list.dataobject = 'd_doc_issue_place_list'
			dw_card.dataobject = 'd_doc_issue_place_free'
			lb_init = FALSE
			lb_copy = false
			lb_find = false	
			// $$HEX14$$1a043e043d04350446042000320441044204300432043a0438042000$$ENDHEX$$SYBASE-11292
			
		//SYBASE-7754 $$HEX61$$1d0430044104420440043e04350447043d0430044f0420004204300431043b043804460430042000380420003b043e04330438043a04300420003e043f0440043504340435043b0435043d0438044f042000410440043e043a043e04320420003f043504400435044704380441043b0435043d0438044f042000$$ENDHEX$$2021-04-26 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.
		case "$$HEX30$$1d0430044104420440043e0439043a0430042000410440043e043a043e04320420003f043504400435044704380441043b0435043d0438044f042000$$ENDHEX$$710-$$HEX1$$1f04$$ENDHEX$$" 
			dw_list.dataobject = 'd_ref_ais_basis_td_param'		
			dw_card.dataobject = 'd_ref_ais_basis_td_param_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false
		//$$HEX14$$1a043e043d04350446042000320441044204300432043a0438042000$$ENDHEX$$SYBASE-7754

	//SYBASE-14785  $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 25.09.2024
	case "$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$"	
			dw_list.dataobject = 'd_entity_miscellany_cr_list'		
			dw_card.dataobject = 'd_entity_miscellany_cr_card'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false		
	//$$HEX14$$1a043e043d04350446042000320441044204300432043a0438042000$$ENDHEX$$SYBASE-14785

	//SYBASE-14991  $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 14.10.2024
	case "$$HEX25$$14043804300434043e043a0420004f04490438043a04380420003a043e043d04420440043004330435043d0442043e043204$$ENDHEX$$"	
			dw_list.dataobject = 'd_ais_diadoc_agent_list'		
			dw_card.dataobject = 'd_ais_diadoc_agent_card'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false		
	case "$$HEX16$$14043804300434043e043a0420003d0430044104420440043e0439043a043804$$ENDHEX$$"	
			dw_list.dataobject = 'd_ais_diadoc_setup_list'		
			dw_card.dataobject = 'd_ais_diadoc_setup_card'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false		
	//$$HEX14$$1a043e043d04350446042000320441044204300432043a0438042000$$ENDHEX$$SYBASE-14991

	//SYBASE-14805	ABogachenkov  16.10.2024
	case "$$HEX51$$21043f04380441043e043a0420003f0440043e0434043004320446043e043204200034043b044f0420003004320442043e043c043004420438044704350441043a043e0439042000330435043d04350440043004460438043804200030043a0442043e043204$$ENDHEX$$"	
			dw_list.dataobject = 'd_ref_sellers_report'		
			dw_card.dataobject = 'd_ref_sellers_report_card'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false
			dw_card.enabled = true
			//dw_card.vscrollbar=true	//  $$HEX15$$420430043a0420003d04350420004004300431043e044204300435044204$$ENDHEX$$
			//dw_card.livescroll=true
			
	// SYBASE-15837  ABogachenkov	23.12.2024	$$HEX47$$2804300431043b043e043d044b0420003f043804410435043c04200034043b044f0420003e0442043f044004300432043a04380420003e0442044704350442043e04320420003f043e0420003f0440043e04340430043204460430043c04$$ENDHEX$$
	case "$$HEX13$$2804300431043b043e043d044b0420003f043804410435043c04$$ENDHEX$$"	
			dw_list.dataobject = 'd_ref_email_tmpl_list'		
			dw_card.dataobject = 'd_ref_email_tmpl_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false
			
	// SYBASE-18076 $$HEX58$$23043204350434043e043c043b0435043d0438043504200038043704200010041804210420003e04310420003e043a043e043d04470430043d0438043804200034043e0432043504400435043d043d043e04410442043504390420003804200034043e0433043e0432043e0440043e0432042000$$ENDHEX$$29.12.2025 ABogachenkov
	case "$$HEX7$$21043f04380441043a0438042000$$ENDHEX$$Email $$HEX12$$34043b044f0420003e0442043f044004300432043a043804$$ENDHEX$$"	
			dw_list.dataobject = 'd_ref_email_recipients_list'		
			dw_card.dataobject = 'd_ref_email_recipients_free'		
			lb_init = FALSE
			lb_copy = false
			lb_find = false
			
	case else 
		dw_list.dataobject = ''		
		dw_card.dataobject = ''	
		lb_copy = false
		lb_find = false
		lb_init = false
		ll_index =  this.totalitems( )
		if  index < ll_index then
			ll_index = index+1
			this.selectitem(0)
			this.selectitem(ll_index )
			return this.event selectionchanged( ll_index)
		end if	
end choose

uf_set_edit_mode(FALSE)	

dw_card.SetTransObject(sqlca)
dw_list.ShareData(dw_card)

ib_init_mode = lb_init
m_sprw.m_oper.m_find.enabled = lb_find

m_sprw.m_oper.m_copy.enabled = lb_copy

dw_list.event ue_init( )
dw_card.SetDetailHeight(1, dw_card.rowcount(), dw_card.Height - 16)





end event

type dw_list from u_dw within w_sprw_all
event type integer ue_init ( )
event ue_insert ( )
event type integer ue_update ( )
event ue_find ( )
event ue_copy ( )
event type integer ue_cancel_edit ( )
event ue_update_cat_product ( long al_row )
event type integer ue_update_area_commission ( long al_row )
integer x = 1445
integer y = 100
integer width = 2711
integer height = 1096
integer taborder = 20
boolean hscrollbar = true
end type

event type integer ue_init();IF ib_init_mode AND  this.dataobject <> 'd_reception_area_OSS_list_ref' THEN dw_list.Modify("#2.Width='"+string(dw_list.width - 50 - long(dw_list.Describe("#1.Width")))+"'")

this.settransobject( sqlca)

datawindowchild ldw_child, ldw_child_card
IF this.dataobject = 'd_ref_pdf_location' THEN
	IF this.GetChild("ais_dep_id", ldw_child) = 1 THEN
		ldw_child.SetTransObject(sqlca)
		
		sqlca.AutoCommit  = TRUE
		ldw_child.Retrieve(-1)
		sqlca.AutoCommit  = FALSE
		
		IF dw_card.GetChild("ais_dep_id", ldw_child_card) = 1 THEN
			ldw_child_card.SetTransObject(sqlca)
			ldw_child.rowscopy(1, ldw_child.rowcount(), Primary!, ldw_child_card, 1, Primary!)
			ldw_child_card.ResetUpdate()
		END IF
	END IF
END IF

this.retrieve()
IF ib_init_mode THEN
	int li_RC
	li_RC = this.setsort(is_sort)
	//this.setsort( "id A")
	this.sort()
END IF



return 0
end event

event ue_insert();long ll_row, ll_repid
//
if this.dataobject = 'd_ref_sellers_report' then
	//	SYBASE-14805 ABogachenkov 16.10.2024 $$HEX52$$21043f04380441043e043a0420003f0440043e0434043004320446043e043204200034043b044f0420003004320442043e043c043004420438044704350441043a043e0439042000330435043d04350440043004460438043804200030043a0442043e0432040900$$ENDHEX$$
	openWithParm (w_ref_sellers_report_card,'0') 
	
	if isValid (Message) then 
		ll_repid = long (Message.stringparm)
		if ll_repid > 0 then
			// $$HEX22$$34043e043104300432043b0435043d04300420003d043e04320430044f042000370430043f04380441044c04$$ENDHEX$$
			this.setRedraw (false)
			this.event pfc_retrieve ()
			ll_row = this.find ('id = '+ string (ll_repid), 1, this.RowCount ())
			if ll_row > 0 then
				this.ScrollToRow (ll_row)
				this.SetRow (ll_row)
			end if
			this.setRedraw (true)
		end if
	end if
	dw_list.SetFocus ()
	return
end if

if this.dataobject = 'd_ref_email_tmpl_list' then
	// SYBASE-15837  ABogachenkov	23.12.2024	$$HEX47$$2804300431043b043e043d044b0420003f043804410435043c04200034043b044f0420003e0442043f044004300432043a04380420003e0442044704350442043e04320420003f043e0420003f0440043e04340430043204460430043c04$$ENDHEX$$
	// $$HEX1$$3404$$ENDHEX$$.$$HEX1$$3104$$ENDHEX$$. $$HEX28$$42043e043b044c043a043e0420003e0434043d0430042000370430043f04380441044c0420003d04300420004804300431043b043e043d04$$ENDHEX$$, $$HEX21$$34043e043104300432043b044f0435043c04200035043504200032044004430447043d0443044e042000$$ENDHEX$$Insert
	return
end if

// 	SYBASE-14991  $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 20.10.2024
IF this.DataObject  = 'd_ais_diadoc_setup_list' and this.rowcount() > 0 THEN &
	RETURN // $$HEX30$$42043e043b044c043a043e0420001e0414041d0410042000370430043f04380441044c04200034043e043b0436043d043004200031044b0442044c04$$ENDHEX$$

dw_list.accepttext( )
dw_card.accepttext( )
dw_card.setcolumn( 1)
dw_card.setcolumn( 2)
if uf_check_save() <>0 then return // $$HEX11$$3504410442044c0420003e044804380431043a043804$$ENDHEX$$, $$HEX44$$3d04300434043e0420004004300437043e0431044004300442044c0441044f04200041042000420435043a044304490435043904200030043a044204380432043d043e0439042000370430043f04380441044c044e042000$$ENDHEX$$SYBASE-14991  $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 20.10.2024
ib_need_scroll = true
ll_row = dw_list.InsertRow(0)
il_new_row = ll_row
dw_card.setdetailheight( 1, ll_row, dw_card.height -5 )
dw_list.ScrollToRow(ll_row)
dw_card.ScrollToRow(ll_row)		// 	SYBASE-14991  $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 20.10.2024
ib_need_scroll = false
ib_new = true
dw_list.event ue_edit()
end event

event type integer ue_update();string	ls_error, ls_e_mail
long 		ll_row, ll_row_card, ll_mailtype, i, ll_expired=0
string 	ls_com_type
string 	ls_object, ls_value, ls_array[]
long		ll_count, ll_product_id
decimal {0} ld_subj_id, ld_entity_id, ld_id, ld_recept_id
decimal {0} ld_location_id
int 		li_cnt = 0
string	ls_Match = "^[A-Za-z0-9\.!#\$%&'\*\+\-/=\^\_`{|}~]*[^\.]@[^\-][A-Za-z0-9\-\.]*[^\-]\.[A-Za-z][A-Za-z]+$"
DateTime dt_from, dt_to, dt_end
Any 		a_w
String 	ls_Find
String 	ls_Sql
n_cst_string  lnv_string
n_ds_func	ds, ds_data
 	

if this.dataobject = 'd_ref_sellers_report' then
	//	SYBASE-14805 ABogachenkov 16.10.2024 $$HEX52$$21043f04380441043e043a0420003f0440043e0434043004320446043e043204200034043b044f0420003004320442043e043c043004420438044704350441043a043e0439042000330435043d04350440043004460438043804200030043a0442043e0432040900$$ENDHEX$$
	// openWithParm (w_ref_sellers_report_card,'1') 
	return 0	// $$HEX21$$3f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$
end if

if dw_card.AcceptText() <> 1 then return 1	// $$HEX18$$41043e043e0431044904380442044c0420003e04310420003e044804380431043a043504$$ENDHEX$$
if dw_list.AcceptText() <> 1 then return 1	// $$HEX18$$41043e043e0431044904380442044c0420003e04310420003e044804380431043a043504$$ENDHEX$$

ll_row = this.getrow ()

																																									// SYBASE-11113 $$HEX11$$2004300437044004300431043e0442043a0430042000$$ENDHEX$$- AIS $$HEX33$$1a043e043d04420440043e043b044c0420003e044804380431043e043a0420003204200038043d044204350433044004300446043804380420001e04210421042000$$ENDHEX$$($$HEX43$$41043f044004300432043e0447043d0438043a0420003f043e043b04430447043004420435043b0435043904200041043e043e043104490435043d043804390420003e04310420003e044804380431043a0430044504$$ENDHEX$$)  $$HEX12$$11043e04330430043a043e04320441043a04380439042000$$ENDHEX$$18.01.2023
																																									/*
																																									IF this.dataobject = 'd_err_oss_sent_address_list' THEN
																																										if dw_card.accepttext( ) <> 1 then return
																																										ll_row_card = dw_card.rowcount( )
																																										ls_e_mail = dw_card.object.e_mail[ll_row_card]
																																									
																																										SELECT COUNT(*)
																																											INTO :li_cnt
																																										  FROM dbo.ref_reestr_sent_address
																																										 WHERE reestr_type_id > 99 AND
																																													  UPPER(LTRIM(RTRIM(e_mail))) = UPPER(LTRIM(RTRIM(:ls_e_mail)))
																																										USING SQLCA;
																																									
																																										If li_cnt > 0 Then 
																																											MessageBox('$$HEX10$$18043d0444043e0440043c043004460438044f04$$ENDHEX$$', '$$HEX23$$170430043f04380441044c04200041042000420430043a0438043c042000300434044004350441043e043c042000$$ENDHEX$$E-mail $$HEX14$$43043604350420004104430449043504410442043204430435044204$$ENDHEX$$')
																																											Return
																																										end if
																																										
																																										dw_card.object.operator[ll_row] = sqlca.logid  // !!! $$HEX12$$17041404150421042c0420001e042804180411041a041004$$ENDHEX$$
																																										dw_card.object.register_datetime[ll_row] = DateTime(Today(), Now())
																																										if dw_card.accepttext( ) <> 1 then return
																																										MessageBox('$$HEX10$$18043d0444043e0440043c043004460438044f04$$ENDHEX$$', '!!!QQQ')
																																									END IF
																																									*/
																																									
IF this.dataobject='d_ais_cat_product' Then 
	// SYBASE-19298  $$HEX32$$21043a0440044b043204300442044c0420003d04350430043a044204430430043b044c043d044b04350420003f0440043e04340443043a0442044b0420002000$$ENDHEX$$ABogachenkov 11.08.2026
	if this.getitemstatus (ll_row, 'product_date_from', Primary!) <> NotModified! &
	  or this.getitemstatus (ll_row, 'product_date_end', Primary!) <> NotModified! then
	   dt_from = this.object.product_date_from[ll_row]
		dt_end = this.object.product_date_end[ll_row]
		
		select case when current_date() between isNull(:dt_from, '1900-01-01') and isNull(:dt_end, '2099-01-01') then 0 else 1 end 
		  into :ll_expired
		  from (select 'One' as 'X') T ;
		
		this.object.expired[ll_row] = ll_expired
	end if					
	
	if this.getitemstatus( ll_row, 'product_date_end', Primary! ) <> NotModified! then this.Post event ue_update_cat_product( ll_row)	// SYBASE-19248   $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.   05.06.2026   $$HEX37$$1f043e04340441043204350447043804320430043d043804350420003d04350430043a044204430430043b044c043d044b04450420003f0440043e04340443043a0442043e0432042000$$ENDHEX$$($$HEX3$$41043f044004$$ENDHEX$$-$$HEX20$$3a042000210442044004300445043e0432044b04350420003f0440043e04340443043a0442044b04$$ENDHEX$$)
End if
																																									
										
IF esf_iin( Lower(String(this.dataobject)), {'d_reception_area_commission_ref_list', 'd_reception_area_commission_ref_edit' }) THEN  	// $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.   05.06.2026  $$HEX30$$1f043504400435043d043504410420003e0431044004300431043e0442043a0443042000320420003e044204340435043b044c043d044b0439042000$$ENDHEX$$event
	if this.event ue_update_area_commission( ll_row ) = 1 then return 1
End if

// SYBASE-3008  $$HEX11$$13043e043b043e043204300447043504320430042000$$ENDHEX$$27.07.2015
IF this.dataobject = 'd_ref_pdf_location' or this.dataobject = 'd_ref_pdf_location_9039' THEN
//	decimal {0} ld_subj_id, ld_entity_id
	SetPointer(HourGlass!)
	FOR ll_row = 1 TO this.rowcount()
		IF this.GetItemStatus(ll_row, 0, Primary!) <> NotModified! THEN
			ld_entity_id = dec(this.object.entity_id[ll_row])
			select count(*), min(location_id) into :li_cnt, :ld_location_id from dbo.ais_cat_pdf_location where entity_id = isnull(:ld_entity_id,-1) and file_type = 'EXCEL';
			If li_cnt > 0  and this.GetItemStatus(ll_row, 0, Primary!) <> DataModified! Then 
				MessageBox('$$HEX10$$18043d0444043e0440043c043004460438044f04$$ENDHEX$$', '$$HEX21$$170430043f04380441044c04200043043604350420004104430449043504410442043204430435044204$$ENDHEX$$')
				Return 0 // $$HEX21$$3f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$
			End If
   			//
//			this.object.register_operator[ll_row] = sqlca.logid
//			this.object.register_datetime[ll_row] = DateTime(Today(), Now())
 		END IF
	if nvl(this.object.entity_id[ll_row],-1 ) < 0 and this.object.use_face[ll_row]  <> 0  then 
		this.object.use_face[ll_row]  =0
	Else
		If this.dataobject = 'd_ref_pdf_location_9039' Then
			ld_entity_id = dec(this.object.entity_id[ll_row])
			select subj_id into :ld_subj_id from dbo.ais_entity where  entity_id = :ld_entity_id;
			this.object.subj_id[ll_row] = ld_subj_id
		End If
	End If
	NEXT
	//If li_cnt > 0 Then Return
END IF

// SYBASE-3330 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$, 18.04.2016 	 "$$HEX73$$21043f044004300432043e0447043d0438043a042000370430043a0440044b0442044b04450420003f043504400438043e0434043e043204200034043b044f04200031043b043e043a04380440043e0432043a043804200032044b043f043b043004420420001a04120420003f043e042000380441043a043e0432043e04390420003404300432043d043e04410442043804$$ENDHEX$$"
IF this.dataobject = 'd_ref_ais_cat_closed_period' THEN
	ll_row = this.getrow()
	ls_error = ''
	IF ll_row > 0 THEN
		ls_com_type = '|'
		IF NVL( this.object.agent_type[ll_row], 0) = 1 THEN ls_com_type = ls_com_type + 'A|'
		IF NVL( this.object.broker_type[ll_row], 0) = 1 THEN ls_com_type = ls_com_type + 'B|'
		IF NVL( this.object.consultant_type[ll_row], 0) = 1 THEN ls_com_type = ls_com_type + 'C|'
		IF NVL( this.object.sale_type[ll_row], 0) = 1 THEN ls_com_type = ls_com_type + 'S|'
		IF NVL( this.object.osago_type[ll_row], 0) = 1 THEN ls_com_type = ls_com_type + 'P|'
		IF ls_com_type = '|A|B|C|S|P|' THEN ls_com_type = '%'
		this.object.com_type[ll_row] = ls_com_type
		
		IF this.object.state[ll_row] = 'A' THEN
			IF IsNull( this.object.date_from[ll_row]) THEN
				ls_error =  "$$HEX37$$1d0435043e04310445043e04340438043c043e0420003204320435044104420438042000340430044204430420003d043004470430043b04300420003f043504400438043e0434043004$$ENDHEX$$" 
			ELSEIF IsNull( this.object.date_to[ll_row]) THEN
				ls_error =  "$$HEX40$$1d0435043e04310445043e04340438043c043e0420003204320435044104420438042000340430044204430420003e043a043e043d04470430043d0438044f0420003f043504400438043e0434043004$$ENDHEX$$" 
			ELSEIF  this.object.date_to[ll_row] <  this.object.date_from[ll_row] THEN
				ls_error  = "$$HEX61$$140430044204430420003e043a043e043d04470430043d0438044f0420003f043504400438043e0434043004200034043e043b0436043d043004200031044b0442044c04200031043e043b044c044804350420003404300442044b0420003d043004470430043b04300420003f043504400438043e0434043004$$ENDHEX$$" 
			END IF
			
			IF LEN(ls_error) > 0 THEN 
				MEssagebox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", ls_error, Exclamation!)
				this.ReselectRow(ll_row)
				ib_new = false
				ib_need_save = false
				RETURN 0 // $$HEX21$$3f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$
			END IF
		END IF	
				
	END IF
END IF

//SYBASE-7754 $$HEX11$$2004300437044004300431043e0442043a0430042000$$ENDHEX$$-$$HEX61$$1d0430044104420440043e04350447043d0430044f0420004204300431043b043804460430042000380420003b043e04330438043a04300420003e043f0440043504340435043b0435043d0438044f042000410440043e043a043e04320420003f043504400435044704380441043b0435043d0438044f042000$$ENDHEX$$04.05.2021 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 
//SYBASE-7810 - $$HEX50$$3e0441044204300432043b044f0435043c0420003a043e043d04420440043e043b044c04200045043e0442044f04200031044b0420003a043e043d04420440043e043b044c0420003d04300420003e0434043d04430420003f044204380447043a044304$$ENDHEX$$.
IF this.dataobject = 'd_ref_ais_basis_td_param' THEN
	//case 'd_ref_ais_basis_td_param_free'
		ll_row = this.getrow()
		//$$HEX23$$14043e043f043e043b043d043804420435043b044c043d0430044f0420003f0440043e043204350440043a043004$$ENDHEX$$: $$HEX56$$3f044204380447043a043004200034043e043b0436043d043004200031044b0442044c0420003e0431044f0437043004420435043b044c043d043e04200045043e0442044f04200031044b0420003d04300420003e0434043d043e043c04200034043e0433043e0432043e0440043504$$ENDHEX$$.
		//ll_count = nvl(this.GetItemNumber(ll_row, 'ag_49'), 0)  + nvl(this.GetItemNumber(ll_row, 'ag_51'), 0) + nvl(this.GetItemNumber(ll_row, 'ag_53'), 0) + nvl(this.GetItemNumber(ll_row, 'ag_110'), 0)
		ll_count = this.object.ag_49[ll_row]  + this.object.ag_51[ll_row] + this.object.ag_53[ll_row] + this.object.ag_110[ll_row] + this.object.ds_137[ll_row] + this.object.ds_139[ll_row] + this.object.ds_140[ll_row]
		if ll_count < 1 then 
			//MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!","$$HEX62$$14043e043b04360435043d04200031044b0442044c0420003e0431044f0437043004420435043b044c043d043e04200032044b043104400430043d0420003e04340438043d0420003804200042043e043b044c043a043e0420003e04340438043d042000420438043f04200034043e0433043e0432043e0440043004$$ENDHEX$$.", StopSign!)
			MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!","$$HEX63$$14043e043b04360435043d04200031044b0442044c0420003e0431044f0437043004420435043b044c043d043e04200032044b043104400430043d04200045043e0442044f04200031044b0420003e04340438043d042000420438043f04200034043e0433043e0432043e0440043004200038043b043804200014042104$$ENDHEX$$.", StopSign!)
			return 0 // $$HEX21$$3f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$
		end if
END IF

//SYBASE-14991  $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 14.10.2024 $$HEX40$$3a043e043d04420440043e043b044c042000400435043a04320438043704380442043e043204200041043f044004300432043e0447043d0438043a043e043204200014043804300434043e043a042000$$ENDHEX$$
string ls_title
dwItemStatus lo_status
//
//	$$HEX7$$14043804300434043e043a042000$$ENDHEX$$- $$HEX9$$3d0430044104420440043e0439043a043004$$ENDHEX$$
//
IF this.DataObject  = 'd_ais_diadoc_setup_list' THEN
	if this.rowcount() = 0 then 
		ib_need_save = false;	return 0; // $$HEX13$$3d04350442042000380437043c0435043d0435043d0438043904$$ENDHEX$$
	end if

	ll_row = this.getrow()
	lo_status = this.GetItemStatus(ll_row,0,Primary!)
	if lo_status = NotModified! or lo_status = New! then 
		ib_need_save = false;	return 0; // $$HEX13$$3d04350442042000380437043c0435043d0435043d0438043904$$ENDHEX$$
	end if

	ls_title = plb_ref.selecteditem( ) 

	If this.Object.box_id[ll_row] = '' Then
		MessageBox(ls_title, '$$HEX23$$1d04350420003e043f0440043504340435043b0435043d043e04200037043d043004470435043d04380435042000$$ENDHEX$$BOX_ID', StopSign!) 
		return 1
	ElseIf len(string(this.Object.box_id[ll_row])) <> 32 then
		MessageBox (ls_title,"$$HEX5$$1f043e043b0435042000$$ENDHEX$$BOX_ID $$HEX29$$34043e043b0436043d043e0420003e0431044f0437043004420435043b044c043d043e04200041043e043404350440043604300442044c042000$$ENDHEX$$32 $$HEX7$$410438043c0432043e043b043004$$ENDHEX$$", StopSign!)
		return 1	 
	ElseIf this.Object.dep_id[ll_row] = '' Then
		if MessageBox(ls_title, '$$HEX23$$1d04350420003e043f0440043504340435043b0435043d043e04200037043d043004470435043d04380435042000$$ENDHEX$$DEP_ID' &
			+'~r~n~r~n$$HEX22$$1f0440043e0434043e043b043604380442044c04200041043e044504400430043d0435043d04380435042000$$ENDHEX$$?', Exclamation!, YesNo!, 2) = 2 then 
			return 1
		end if
	ElseIf len(string(this.Object.dep_id[ll_row])) <> 32 then
		MessageBox (ls_title,"$$HEX5$$1f043e043b0435042000$$ENDHEX$$DEP_ID $$HEX29$$34043e043b0436043d043e0420003e0431044f0437043004420435043b044c043d043e04200041043e043404350440043604300442044c042000$$ENDHEX$$32 $$HEX7$$410438043c0432043e043b043004$$ENDHEX$$", StopSign!)
		return 1	 
	End If
//
//	$$HEX7$$14043804300434043e043a042000$$ENDHEX$$- $$HEX27$$3f043e04470442043e0432044b04350420004f04490438043a04380420003a043e043d04420440043004330435043d0442043e043204$$ENDHEX$$
//
ELSEIF this.DataObject  = 'd_ais_diadoc_agent_list' THEN 
	if this.rowcount() = 0 then 
		ib_need_save = false;	return 0; // $$HEX13$$3d04350442042000380437043c0435043d0435043d0438043904$$ENDHEX$$
	end if

	ll_row = this.getrow()
	lo_status = this.GetItemStatus(ll_row,0,Primary!)
	if lo_status = NotModified! or lo_status = New! then 
		ib_need_save = false;	return 0; // $$HEX13$$3d04350442042000380437043c0435043d0435043d0438043904$$ENDHEX$$
	end if

	ls_title = plb_ref.selecteditem( ) 

	If len(trim(string(this.Object.box_id[ll_row]))) = 0 Then
		MessageBox(ls_title, '$$HEX23$$1d04350420003e043f0440043504340435043b0435043d043e04200037043d043004470435043d04380435042000$$ENDHEX$$BOX_ID', StopSign!) 
		return 1
	ElseIf len(trim(string(this.Object.box_id[ll_row]))) <> 32 then
		MessageBox (ls_title,"$$HEX5$$1f043e043b0435042000$$ENDHEX$$BOX_ID $$HEX29$$34043e043b0436043d043e0420003e0431044f0437043004420435043b044c043d043e04200041043e043404350440043604300442044c042000$$ENDHEX$$32 $$HEX7$$410438043c0432043e043b043004$$ENDHEX$$", StopSign!)
		return 1	 
	ElseIf len(string(this.Object.box_name[ll_row])) = 0 Then
		MessageBox(ls_title, '$$HEX23$$1d04350420003e043f0440043504340435043b0435043d043e04200037043d043004470435043d04380435042000$$ENDHEX$$BOX_NAME', StopSign!) 
		return 1
	ElseIf IsNull(this.Object.subj_id[ll_row]) Then
		MessageBox(ls_title, '$$HEX23$$1d04350420003e043f0440043504340435043b0435043d043e04200037043d043004470435043d04380435042000$$ENDHEX$$CB_ID', StopSign!) 
		return 1
	ElseIf len(string(this.Object.entity_name[ll_row])) = 0 Then
		MessageBox(ls_title, '$$HEX23$$1d04350420003e043f0440043504340435043b0435043d043e04200037043d043004470435043d04380435042000$$ENDHEX$$"$$HEX12$$1d04300438043c0435043d043e04320430043d0438043504$$ENDHEX$$"', StopSign!) 
		return 1
	ElseIf len(string(this.Object.inn[ll_row])) > 0 and len(string(this.Object.inn[ll_row])) <> 10 and len(string(this.Object.inn[ll_row])) <> 12 then
		MessageBox (ls_title,"$$HEX38$$1f043e043b043504200018041d041d04200034043e043b0436043d043e0420003e0431044f0437043004420435043b044c043d043e04200041043e043404350440043604300442044c042000$$ENDHEX$$10 $$HEX4$$38043b0438042000$$ENDHEX$$12 $$HEX7$$410438043c0432043e043b043004$$ENDHEX$$", StopSign!)
		return 1	// Reject the data value and do not allow focus to change 
	End If
	
	If len(trim(string(this.Object.dep_id[ll_row]))) = 0 Then
		if MessageBox(ls_title, '$$HEX23$$1d04350420003e043f0440043504340435043b0435043d043e04200037043d043004470435043d04380435042000$$ENDHEX$$DEP_ID' &
			+'~r~n~r~n$$HEX22$$1f0440043e0434043e043b043604380442044c04200041043e044504400430043d0435043d04380435042000$$ENDHEX$$?', Exclamation!, YesNo!, 2) = 2 then 
			return 1
		end if
	ElseIf len(trim(string(this.Object.dep_id[ll_row]))) <> 32 then
		MessageBox (ls_title,"$$HEX5$$1f043e043b0435042000$$ENDHEX$$DEP_ID $$HEX29$$34043e043b0436043d043e0420003e0431044f0437043004420435043b044c043d043e04200041043e043404350440043604300442044c042000$$ENDHEX$$32 $$HEX7$$410438043c0432043e043b043004$$ENDHEX$$", StopSign!)
		return 1	 
	ElseIf len(string(this.Object.inn[ll_row])) = 0 Then
		if MessageBox(ls_title, '$$HEX26$$1d04350420003e043f0440043504340435043b0435043d043e04200037043d043004470435043d0438043504200018041d041d04$$ENDHEX$$' &
			+'~r~n~r~n$$HEX22$$1f0440043e0434043e043b043604380442044c04200041043e044504400430043d0435043d04380435042000$$ENDHEX$$?', Exclamation!, YesNo!, 2) = 2 then 
			return 1
		end if
	End If
END IF

if this.dataobject = 'd_ref_email_tmpl_list' then
	// SYBASE-15837  ABogachenkov	20.12.2024	$$HEX47$$2804300431043b043e043d044b0420003f043804410435043c04200034043b044f0420003e0442043f044004300432043a04380420003e0442044704350442043e04320420003f043e0420003f0440043e04340430043204460430043c04$$ENDHEX$$
	// $$HEX56$$3f0440043e043204350440044f0435043c0420003d0430043b04380447043804350420003d0435043e04310445043e04340438043c044b04450420004204350433043e043204200032042000420435043c043504200038042000420435043b04350420003f04380441044c043c043004$$ENDHEX$$
	ll_row = this.getrow ()
	ll_mailtype = this.object.mail_type[ll_row]
	
	if ll_mailtype < 0 then
		// $$HEX7$$3004340440043504410430042000$$ENDHEX$$email
		ls_value = nvl (trim (lower (this.object.subject[ll_row])), ' ')
		
		if Match (ls_value, ls_Match) and Not Match (ls_value, "[\.][\.]") and left (ls_value, 1) <> '.' then
			//$$HEX24$$10043404400435044104200043043a043004370430043d0420003f0440043004320438043b044c043d044b0439042000$$ENDHEX$$($$HEX13$$3f043e042000410438043d04420430043a044104380441044304$$ENDHEX$$)
			this.object.subject[ll_row] = trim (this.object.subject[ll_row])		// $$HEX14$$4304340430043b0438043c0420003f0440043e04310435043b044b04$$ENDHEX$$, $$HEX9$$350441043b04380420003504410442044c04$$ENDHEX$$
		else
			MessageBox ('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX42$$23043a043004360438044204350420003f0440043004320438043b044c043d044b04390420003004340440043504410420004d043b0435043a04420440043e043d043d043e04390420003f043e04470442044b04$$ENDHEX$$.', StopSign!)
			dw_card.setColumn ('subject')
			return 1	 
		end if
		
		// SYBASE-18076 23.12.2025 ABogachenkov  $$HEX8$$170430043c0435043d0438043b042000$$ENDHEX$$else $$HEX3$$3d0430042000$$ENDHEX$$elseif
	elseif ll_mailtype = 0 or ll_mailtype = 1 then 
		ls_value = this.object.subject[ll_row]
		if pos (ls_value, '|REP_NUMBER|') <= 0 then
			MessageBox ('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX52$$12042000420435043c04350420003f04380441044c043c04300420003e0431044f0437043004420435043b044c043d043e04200034043e043b04360435043d0420003f04400438044104430442044104420432043e043204300442044c0420004204350433042000$$ENDHEX$$|REP_NUMBER|', StopSign!)
			dw_card.setColumn ('subject')
			return 1	 
		end if	
		
		ls_value = this.object.mail_body[ll_row]
		if this.object.mail_type[ll_row] = 0 then
			//$$HEX21$$1f044004350434043204300440043804420435043b044c043d044b04390420003e044204470435044204$$ENDHEX$$
			if pos (ls_value, '|DATE_RESULT|') <= 0 then
				MessageBox ('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX54$$12042000420435043a0441044204350420003f04380441044c043c04300420003e0431044f0437043004420435043b044c043d043e04200034043e043b04360435043d0420003f04400438044104430442044104420432043e043204300442044c0420004204350433042000$$ENDHEX$$|DATE_RESULT| ($$HEX21$$34043004420430042000380442043e0433043e0432043e0433043e0420003e0442044704350442043004$$ENDHEX$$).', StopSign!)
				dw_card.setColumn ('mail_body')
				return 1	 
			end if	
		else
			//$$HEX14$$180442043e0433043e0432044b04390420003e044204470435044204$$ENDHEX$$
			if pos (ls_value, '|DATE_AGREED|') <= 0 then
				MessageBox ('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX54$$12042000420435043a0441044204350420003f04380441044c043c04300420003e0431044f0437043004420435043b044c043d043e04200034043e043b04360435043d0420003f04400438044104430442044104420432043e043204300442044c0420004204350433042000$$ENDHEX$$|DATE_RESULT| ($$HEX32$$340430044204300420003f044004350434043e0441044204300432043b0435043d0438044f04200041043e0433043b04300441043e04320430043d0438044f04$$ENDHEX$$).', StopSign!)
				dw_card.setColumn ('mail_body')
				return 1	 
			end if	
			if pos (ls_value, '|TIME_AGREED|') <= 0 then
				MessageBox ('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX54$$12042000420435043a0441044204350420003f04380441044c043c04300420003e0431044f0437043004420435043b044c043d043e04200034043e043b04360435043d0420003f04400438044104430442044104420432043e043204300442044c0420004204350433042000$$ENDHEX$$|TIME_AGREED| ($$HEX33$$3204400435043c044f0420003f044004350434043e0441044204300432043b0435043d0438044f04200041043e0433043b04300441043e04320430043d0438044f04$$ENDHEX$$).', StopSign!)
				dw_card.setColumn ('mail_body')
				return 1	 
			end if	
		end if
	end if
	
	this.object.oper[ll_row] = sqlca.logid
	this.object.date_oper[ll_row] = DateTime (Today (), Now ())
end if

if this.dataobject = 'd_ref_email_recipients_list' then
	// SYBASE-18076 $$HEX58$$23043204350434043e043c043b0435043d0438043504200038043704200010041804210420003e04310420003e043a043e043d04470430043d0438043804200034043e0432043504400435043d043d043e04410442043504390420003804200034043e0433043e0432043e0440043e0432042000$$ENDHEX$$29.12.2025 ABogachenkov
	// $$HEX7$$3004340440043504410430042000$$ENDHEX$$email
	ls_value = nvl (trim (this.object.email_list[ll_row]), '')
	ll_count = lnv_string.of_parsetoarray (ls_value, ';', ls_array)
	
	if UpperBound (ls_array) < 1 then
		MessageBox ('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX42$$1d0435043e04310445043e04340438043c043e04200043043a0430043704300442044c0420003004340440043504410420004d043b0435043a04420440043e043d043d043e04390420003f043e04470442044b04$$ENDHEX$$.', StopSign!)
		dw_card.setColumn ('email_list')
		return 1	 
	end if
	
	for i=1 to UpperBound (ls_array)
		ls_value = trim (ls_array[i])
		if ls_value = '' then continue
		if Match (ls_value, ls_Match) and Not Match (ls_value, "[\.][\.]") and left (ls_value, 1) <> '.' then
			//$$HEX24$$10043404400435044104200043043a043004370430043d0420003f0440043004320438043b044c043d044b0439042000$$ENDHEX$$($$HEX13$$3f043e042000410438043d04420430043a044104380441044304$$ENDHEX$$)
		else
			MessageBox ('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX42$$23043a043004360438044204350420003f0440043004320438043b044c043d044b04390420003004340440043504410420004d043b0435043a04420440043e043d043d043e04390420003f043e04470442044b04$$ENDHEX$$.~n$$HEX15$$1e044804380431043a043004200032042000300434044004350441043504$$ENDHEX$$: '+ ls_value, StopSign!)
			dw_card.setColumn ('email_list')
			return 1	 
		end if
	next

	this.object.oper_change[ll_row] = sqlca.logid
	this.object.date_change[ll_row] = DateTime (Today (), Now ())
end if

if this.update(true, false) <> 1 then	// NEG.
	//ls_error = sqlca.sqlerrtext
	ls_object = this.dataobject
	IF ls_object = 'd_ref_chains_sales_oss' THEN	//$$HEX55$$14043b044f04200041043f044004300432043e0447043d0438043a04300420001d043e043c0435044004200026041f0420001e042104210420003404430431043b0438043a04300442044b042000320441044204300432043b044f0442044c0420003d0435043b044c0437044f04$$ENDHEX$$, $$HEX24$$41043a043004360435043c0420003e04310420004d0442043e043c0420003f043e04200040044304410441043a043804$$ENDHEX$$!
		if il_sqldbcode_my = 2601 then
			ls_error = "$$HEX34$$12044b0420003f044b044204300435044204350441044c04200034043e04310430043204380442044c0420001d043e043c0435044004200026041f0420001e0421042104$$ENDHEX$$, ~r~n$$HEX38$$3a043e0442043e0440044b043904200043043604350420003f044004380441044304420441044204320443043504420420003204200041043f044004300432043e0447043d0438043a043504$$ENDHEX$$."
		else
			ls_error = is_errormsg_my
		end if
	ELSE
		ls_error = is_errormsg_my
	END IF
	sqlca.of_rollback()
	MessageBox("$$HEX6$$1e044804380431043a043004$$ENDHEX$$", ls_error, StopSign!, OK!, 1)
	return 1 // NEG.

else // Ok!
	ib_new = false
	ib_need_save = false
	sqlca.of_commit()
	this.ResetUpdate()
//SYBASE-14991  $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 22.10.2024 $$HEX24$$4704420435043d043804350420003f043e0441043b043504200041043e044504400430043d0435043d0438044f042000$$ENDHEX$$
IF this.DataObject  = 'd_ais_diadoc_agent_list' or this.DataObject  = 'd_ais_diadoc_setup_list' THEN 
	ll_row = this.getrow()
	ld_id = this.Object.id[ll_row]
	
	dw_list.SetRedraw(false);  dw_card.SetRedraw(false);  
	
	dw_list.EVENT pfc_Retrieve()

	if this.RowCount() > 0 then
		ll_row = dw_list.Find('id = '+string(ld_id), 1, this.RowCount())
		if NVL(ll_row,0) <=0 then &
			ll_row = 1
	else
		ll_row = 1
	end if
	dw_list.ScrollToRow(ll_row);  dw_card.ScrollToRow(ll_row);
	
	dw_list.SetRedraw(true);  dw_card.SetRedraw(true);  
END IF
end if
	ib_new = false
	ib_need_save = false

return 0 // $$HEX21$$3f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$

end event

event ue_find();choose case lower(this.dataobject)
	case 'd_report_signature_list_for_sprw'
this.setfilter('')
this.filter( )
dw_card.setfilter( '')
	dw_card.filter( )
Open(w_sprw_find)
if isValid(Message) then
	is_filter = nvl(Message.Stringparm,'')
	this.setfilter( is_filter)
	this.filter()
	dw_card.setfilter( is_filter)
	dw_card.filter( )
	if this.rowcount()> 0 then
		this.selectrow( 0, false)
		this.scrolltorow( 1)
		this.setrow(1)
		this.selectrow( 1, true)
		dw_card.scrolltorow( 1)
		dw_card.setrow( 1)
	end if	
end if	
case else
	
end choose
end event

event ue_copy();//$$HEX37$$240443043d043a04460438044f0420003a043e043f04380440043e04320430043d0438044f0420004104420440043e043a04200041043f044004300432043e0447043d0438043a043004$$ENDHEX$$
long ll_row
decimal{0} ldec_sign_id
setnull(ldec_sign_id)
datastore lds
lds = create datastore
lds.dataobject = dw_list.dataobject
ll_row = dw_list.getrow( )
if ll_row < 1 then return
dw_list.rowscopy( ll_row, ll_row, Primary!, lds, 1, Primary!)
lds.object.signature_id[1] =ldec_sign_id
lds.rowsmove( 1, 1, Primary!, dw_list, 1, Primary!)
destroy lds
dw_list.selectrow( 0, false)
dw_list.scrolltorow( 1)
dw_list.setrow( 1)
dw_list.selectrow( 1, true)
dw_card.scrolltorow( 1)
dw_card.setrow( 1)
dw_list.event ue_edit( )
end event

event type integer ue_cancel_edit();IF this.rowcount() = 0 THEN RETURN 0 // $$HEX16$$3d0435044704350433043e0420003e0442043c0435043d044f0442044c042000$$ENDHEX$$SYBASE-14991 $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 20.10.2024

if this.dataobject = 'd_ref_sellers_report' then
	//	SYBASE-14805 ABogachenkov 16.10.2024 $$HEX52$$21043f04380441043e043a0420003f0440043e0434043004320446043e043204200034043b044f0420003004320442043e043c043004420438044704350441043a043e0439042000330435043d04350440043004460438043804200030043a0442043e0432040900$$ENDHEX$$
	return 0
end if

if uf_check_save() <>0 then return 1// $$HEX11$$3504410442044c0420003e044804380431043a043804$$ENDHEX$$, $$HEX44$$3d04300434043e0420004004300437043e0431044004300442044c0441044f04200041042000420435043a044304490435043904200030043a044204380432043d043e0439042000370430043f04380441044c044e042000$$ENDHEX$$SYBASE-14991 $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 20.10.2024
uf_set_edit_mode(false)
this.SetFocus()
return 0
end event

event ue_update_cat_product(long al_row);DateTime 	dt_from, dt_to, dt_end
Long			ll_product_id
String 		ls_Sql
n_cst_string  lnv_string
n_ds_func	ds, ds_data
w_entity_tariff	lw_sheet

	
	
//	if this.getitemstatus( al_row, 'product_date_end', Primary! ) <> NotModified! then
		dt_end = this.object.product_date_end[ al_row ]
		if Not esf_iin( nvl( String( dt_end, 'yyyy-mm-dd' ), '1900-01-01' ), { '1900-01-01', '2099-01-01'  } ) then
			ll_product_id = this.object.product_id[ al_row ]
			ls_Sql = 'SELECT tr.tariff_id, tr.our_subj_id, tr.division_id, tr.date_from, tr.date_to, tr.info, tr.register_datetime, tr.register_operator, tr.state, tr.special, ' + 	&
									' MIN(tv.product_id) AS product_id ' + 																																&
						' FROM dbo.ais_cat_entity_tariff tr ' + 																																			&
						' JOIN dbo.ais_cat_entity_tariff_value tv ON tv.tariff_id = tr.tariff_id ' + 																									&
						' WHERE tr.state = ~'A~' ' + 																																						&
						' 	AND tr.date_from <= ~'' + String( dt_end, 'yyyy-mm-dd' ) +  '~' ' + 																									&
						' 	AND tr.date_to IS NULL ' + 																																						&
						' 	AND tv.product_id =  ' + 	String(ll_product_id)	+ 																															&
						' GROUP BY tr.tariff_id, tr.our_subj_id, tr.division_id, tr.date_from, tr.date_to, tr.info, tr.register_datetime, tr.register_operator, tr.state, tr.special'
			ds = Create n_ds_func
			if ds.of_sql_set( ls_Sql, True ) then
 				if ds.rowcount( ) > 0 then
					if MessageBox( '$$HEX9$$12043d0438043c0430043d04380435042000$$ENDHEX$$! $$HEX18$$1f0440043e043204350440044c044204350420003c04300442044004380446044b042000$$ENDHEX$$!', &
										'$$HEX9$$12043d0438043c0430043d04380435042000$$ENDHEX$$!' + &
										'~n$$HEX47$$1d0435043e04310445043e04340438043c043e0420003f0440043e04320435044004380442044c0420003d0430043b043804470438043504200034043504390441044204320443044e044904380445042000380430044204400438044604$$ENDHEX$$' + &
										'~n$$HEX21$$41042000370430043a0440044b0442044b043c0420003f0440043e04340443043a0442043e043c042000$$ENDHEX$$!' + &
										'~n~n~n$$HEX3$$140430042000$$ENDHEX$$( Yes ) - $$HEX26$$1d0430043904420438042000380420003f0435044004350439044204380420003a0420003c043004420440043804460430043c04$$ENDHEX$$.' + &
										'~n$$HEX4$$1d04350442042000$$ENDHEX$$( No ) - $$HEX6$$1e0442043c0435043d043004$$ENDHEX$$. $$HEX19$$170430043a0440044b0442044c0420003804200021043e044504400430043d04380442044c04$$ENDHEX$$.' &
										,StopSign! , YesNo!  ) = 1 then
										OpenSheet (lw_sheet, 'w_entity_tariff', this.getparent(), 0, original!)
										//lw_sheet.visible = False
										lw_sheet.Post event ue_w_sprw_all( dt_end, ll_product_id )
					End if
				Else
				End if
			End if
			Destroy ds
		End if
//	End if

end event

event type integer ue_update_area_commission(long al_row);DateTime 	dt_from, dt_to 
decimal {0}	ld_recept_id, ld_id
Long			ll_count
String 		ls_Find
 	
	
										// SYBASE-12817  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$.   11.11.2025
	ll_count = this.rowcount( )
	ld_recept_id = esf_nvl( Dec( this.object.recep_id[al_row]))
	if ld_recept_id = 0 then;	MessageBox( '$$HEX19$$1e044804380431043a0430042000320432043e04340430042000340430043d043d044b044504$$ENDHEX$$', '$$HEX43$$12044b0431043504400438044204350420003a0430043d0430043b0420003f0440043e04340430043604200038043704200032044b043f043004340430044e044904350433043e04200041043f04380441043a043004$$ENDHEX$$.' );									Return 1 ;			End if
	if isNull( this.object.date_from[al_row]) then;			MessageBox( '$$HEX19$$1e044804380431043a0430042000320432043e04340430042000340430043d043d044b044504$$ENDHEX$$', '$$HEX36$$23043a04300436043804420435042000340430044204430420003d043004470430043b043004200034043504390441044204320438044f042000430441043b043e04320438043904$$ENDHEX$$' );				Return 1 ;			End if
	dt_from = this.object.date_from[al_row]
	if isNull(this.object.project_participant[al_row]) 		then;			MessageBox( '$$HEX19$$1e044804380431043a0430042000320432043e04340430042000340430043d043d044b044504$$ENDHEX$$', '$$HEX19$$23043a04300436043804420435042000420438043f0420004304470430044104420438044f04$$ENDHEX$$' );						Return 1 ;			End if
	if isNull(this.object.project_calc_type[al_row]) 			then;			MessageBox( '$$HEX19$$1e044804380431043a0430042000320432043e04340430042000340430043d043d044b044504$$ENDHEX$$', '$$HEX24$$23043a0430043604380442043504200030043b0433043e044004380442043c0420004004300441044704350442043004$$ENDHEX$$' );				Return 1 ;			End if
	if isNull(this.object.prolongation_com_flag[al_row])	then;			MessageBox( '$$HEX19$$1e044804380431043a0430042000320432043e04340430042000340430043d043d044b044504$$ENDHEX$$', '$$HEX33$$23043a043004360438044204350420003f043e043b043d043e04350420001a04120420003f044004380420003f0440043e043b043e043d0433043004460438043804$$ENDHEX$$' );	Return 1 ;			End if
	if isNull(this.object.date_from[al_row]) 					then;			this.object.date_to[al_row] = DateTime( '2099-01-01' ); 	this.accepttext( ) ;			End if
	dt_to = this.object.date_to[al_row]
	ld_id =  this.object.id[al_row]
	if isNull ( ld_id  ) then
		ls_Find = '  if( isNull( id ), 0,  id )  > 0    '
	Else
		ls_Find = ' id <> ' + string(ld_id)
	End if
	ls_Find = ls_Find + ' and recep_id = ' + String(ld_recept_id) + '  and ' 
	ls_Find = ls_Find + ' Not ( daysafter( date_to , Date( ~'' + String( dt_from, 'yyyy-mm-dd' ) + '~' )) > 0  ' 
	ls_Find = ls_Find + ' or    daysafter( Date( ~'' + String( dt_to, 'yyyy-mm-dd' ) + '~' ),  date_from ) > 0   ) ' 
	
	if this.find(  ls_Find , 1, ll_count ) > 0 then
		MessageBox( '$$HEX19$$1e044804380431043a0430042000320432043e04340430042000340430043d043d044b044504$$ENDHEX$$', '$$HEX44$$1404300442044b04200043043a043004370430043d043d044b0435042000120430043c043804200034043b044f0420004d0442043e0433043e0420003a0430043d0430043b04300420003f0440043e043404300436042000$$ENDHEX$$( recep_id = ' + String(ld_recept_id) + ' ) ' + &
		'~n$$HEX50$$3f043e043f043004340430044e0442042000320420003404380430043f04300437043e043d042000400430043d0435043504200043043a043004370430043d043d043e0433043e0420003a0430043d0430043b04300420003f0440043e04340430043604$$ENDHEX$$.~n$$HEX13$$180437043c0435043d0438044204350420003404300442044b04$$ENDHEX$$.');						Return 1 ;
	End if
Return 0
end event

event constructor;call super::constructor;this.of_setsort( true )
this.inv_sort.of_setcolumnheader( true )

this.of_SetRowSelect(TRUE)
//inv_rowselect.of_SetStyle(1)

this.of_SetRowmanager(TRUE)
inv_rowmanager.of_setupdateondelete(true)
inv_rowmanager.of_setconfirmondelete(true)

this.of_setparmlinkage( TRUE )
inv_parmlinkage.of_setlinkagetype( "list" )

end event

event ue_edit;call super::ue_edit;DatawindowChild 	ldwc
String sw, sModify


IF this.rowcount() = 0 THEN RETURN // $$HEX16$$3d0435044704350433043e0420003e0442043c0435043d044f0442044c042000$$ENDHEX$$SYBASE-14991 $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 20.10.2024

long   ll_row, ll_repid
string ls_id

if this.dataobject = 'd_ref_sellers_report' then
	//	SYBASE-14805 ABogachenkov 16.10.2024 $$HEX52$$21043f04380441043e043a0420003f0440043e0434043004320446043e043204200034043b044f0420003004320442043e043c043004420438044704350441043a043e0439042000330435043d04350440043004460438043804200030043a0442043e0432040900$$ENDHEX$$
	ll_row = this.getRow ()
	if ll_row < 1 or ll_row > this.RowCount () then return
	ls_id = string (this.object.id[ll_row])
	
	openWithParm (w_ref_sellers_report_card, ls_id) 
	
	if isValid (Message) then 
		ll_repid = long (Message.stringparm)
		if ll_repid > 0 then
			// $$HEX15$$370430043f04380441044c042000380437043c0435043d0435043d043004$$ENDHEX$$
			this.setRedraw (false)
			this.event pfc_retrieve ()
			ll_row = this.find ('id = '+ string (ll_repid), 1, this.RowCount ())
			if ll_row > 0 then
				this.ScrollToRow (ll_row)
				this.SetRow (ll_row)
			end if
			this.setRedraw (true)
		end if
	end if
	dw_list.SetFocus ()
	return
elseif esf_iin( Lower(this.dataobject), { 'd_reception_area_commission_ref_edit', 'd_reception_area_commission_ref_list' })  then
				if dw_card.GetChild('recep_id' , ldwc) = 1 then
					sModify = 'recep_id.alignment=2'
					sw = ldwc.modify( sModify )
					//sModify ='datawindow.table.select="SELECT recep_id, recep_name, dep_id, report_name, used FROM mis.dbo.reception_area  Where recep_id Not in ( Select  recep_id From dbo.Reception_Area_Commission )"' 
					//sw = ldwc.modify( sModify )
					//ldwc.settransobject( SQLCA );
					//ldwc.retrieve( )
				end if	
end if

uf_set_edit_mode(TRUE)
dw_card.SetFocus()
end event

event rowfocuschanging;call super::rowfocuschanging;//Overraide
long ll_row
//dw_list.accepttext( )
//dw_card.accepttext( )
//dw_card.setcolumn( 1)
//dw_card.setcolumn( 2)
 
if uf_check_save() <>0 then return 1			// prevent changing, NEG. SYBASE-14991 $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 20.10.2024
 
if currentrow <> newrow and newrow > 0 then

	uf_set_edit_mode(FALSE)	
	ib_need_scroll = true
	dw_card.SetRow(newrow)						// $$HEX8$$41043d043004470430043b0430042000$$ENDHEX$$SetRow, $$HEX6$$3f043e0442043e043c042000$$ENDHEX$$ScrollToRow, $$HEX8$$38043d04300447043504200032042000$$ENDHEX$$dw_card $$HEX66$$3f04400438042000380441043f043e043b044c0437043e04320430043d0438043804200041044204400435043b043e043a0420003a043b0430043204380430044204430440044b04200038043d043e043304340430042000340430043d043d044b04350420003d04350420003e0431043d043e0432043b044f044e04420441044f042000$$ENDHEX$$SYBASE-14991 $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 24.10.2024
	dw_card.ScrollToRow(newrow)
	ib_need_scroll = false
 	return 0
else
	return 1
end if	
end event

event ue_delete;IF this.rowcount() = 0 THEN RETURN // $$HEX14$$3d0435044704350433043e0420004304340430043b044f0442044c04$$ENDHEX$$

IF this.DataObject  = 'd_ais_diadoc_setup_list' THEN
	If this.rowcount() = 1 Then 
		RETURN // $$HEX30$$42043e043b044c043a043e0420001e0414041d0410042000370430043f04380441044c04200034043e043b0436043d043004200031044b0442044c04$$ENDHEX$$
	ElseIf this.rowcount() > 1 and this.Object.id[this.getrow()] = 1 Then 
		RETURN // $$HEX9$$370430043f04380441044c04200041042000$$ENDHEX$$id = 1 $$HEX15$$4304340430043b044f0442044c0420003d0435043b044c0437044f042000$$ENDHEX$$
	End If
END IF

if this.dataobject = 'd_ref_email_tmpl_list' then
	// SYBASE-15837  ABogachenkov	23.12.2024	$$HEX47$$2804300431043b043e043d044b0420003f043804410435043c04200034043b044f0420003e0442043f044004300432043a04380420003e0442044704350442043e04320420003f043e0420003f0440043e04340430043204460430043c04$$ENDHEX$$
	// $$HEX21$$4304340430043b044f0442044c0420004104420440043e043a04430420003d0435043b044c0437044f04$$ENDHEX$$, $$HEX1$$3404$$ENDHEX$$.$$HEX1$$3104$$ENDHEX$$. $$HEX28$$42043e043b044c043a043e0420003e0434043d0430042000370430043f04380441044c0420003d04300420004804300431043b043e043d04$$ENDHEX$$
	return
end if

integer li_returnresult
long    ll_row=1, ll_find = 1, ll_end
dec{0}  ad_id[]

// SYBASE-16281 $$HEX10$$2004300437044004300431043e0442043a043004$$ENDHEX$$. $$HEX22$$14043e044004300431043e0442043a043004200041043f044004300432043e0447043d0438043a0430042000$$ENDHEX$$"$$HEX16$$1f043e0434043f043804410430043d0442044b04200030043a0442043e043204$$ENDHEX$$"   ABogachenkov 14.05.2025	-->>
if this.dataobject = 'd_ag_report_sign_list' then
	ll_row = this.getSelectedRow (0)		// $$HEX50$$41043e044504400430043d044f0435043c042000420435043a044304490443044e042000370430043f04380441044c0420003d043004200041043b04430447043004390420003e0442043c0435043d044b0420003e043f04350440043004460438043804$$ENDHEX$$
	ll_end = dw_list.RowCount ()
	
	ll_find = dw_list.Find ('for_delete = 1', 1, ll_end)
	if ll_find > 0 then 
		this.selectrow (0, false)
	end if
	DO WHILE ll_find > 0 
		// $$HEX15$$32044b04340435043b044f0435043c042000370430043f04380441043804$$ENDHEX$$, $$HEX33$$3e0442043c043504470435043d043d044b0435042000330430043b043e0447043a0430043c043804200034043b044f0420004304340430043b0435043d0438044f04$$ENDHEX$$
		ad_id[upperBound(ad_id) + 1] = dw_list.object.id[ll_find]
		this.selectrow (ll_find, true)
		ll_find++        
		if ll_find > ll_end then EXIT       
		ll_find = dw_list.Find ('for_delete = 1', ll_find, ll_end)
	LOOP
	
	if upperBound (ad_id) > 0 then
		// $$HEX16$$34043b044f0420004204350441044204380440043e04320430043d0438044f04$$ENDHEX$$
	   //if messageBox ('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX8$$2304340430043b044f0435043c042000$$ENDHEX$$'+ string (upperBound (ad_id)) +' $$HEX5$$4104420440043e043a04$$ENDHEX$$?', Question!, YesNo!, 2) = 2 then
		//	return
		//end if
	end if
end if
//   <<--

li_returnresult = this.Event pfc_deleterow()
IF li_returnresult > 0 THEN
	sqlca.of_Commit()
	if this.dataobject = 'd_ag_report_sign_list' then
		ll_row -= upperBound (ad_id)
		if ll_row < 1 or ll_row > this.rowCount () then ll_row = 1
	else
		ll_row = 1
	end if
ELSE
	sqlca.of_RollBack()
END IF
if this.rowcount () > 0 then
	//ll_row = 1//this.getrow( )
	if ll_row > 0 then
		
		//if this.getselectedrow( 0)<> ll_row then
			//dw_card.reset()
			this.selectrow( 0, false)
			this.scrolltorow( ll_row)
			//this.setrow( ll_row)
			this.selectrow( ll_row, true)
			//dw_card.ScrollToRow(ll_row)
			//dw_card.SetRow(ll_row)
		//end if
	end if
end if
end event

event doubleclicked;call super::doubleclicked;if row > 0 then
	if not(ib_update_mode) then
		this.event ue_edit()
	else
		this.event ue_cancel_edit()
	end if
end if

end event

event dberror;call super::dberror;
il_sqldbcode_my = sqldbcode
is_sqlerrtext_my = sqlerrtext
is_sqlsyntax_my = sqlsyntax
//idwb_buffer = buffer
il_row_my = row
is_errormsg_my = "A database error has occurred.~r~n~r~n~r~n" + &
	"Database error code:  " + String (sqldbcode) + "~r~n~r~n" + &
	"Database error message:~r~n" + sqlerrtext

//ipo_inerror = this

return 1		//$$HEX42$$1d043504200032044b0432043e04340438043c0420004104420430043d0434043004400442043d043e043504200041043e043e043104490435043d043804350420003e04310420003e044804380431043a043504$$ENDHEX$$. 0 - $$HEX7$$32044b0432043e04340438043c04$$ENDHEX$$.

end event

event clicked;call super::clicked;// SYBASE-15837  ABogachenkov 23.12.2024   
// $$HEX13$$1504410442044c0420003f0440043e0431043b0435043c043004$$ENDHEX$$:  $$HEX2$$32042000$$ENDHEX$$pfc_clicked $$HEX11$$32044b0437044b04320430043504420441044f042000$$ENDHEX$$SetRow $$HEX2$$38042000$$ENDHEX$$selectrow, $$HEX34$$470442043e0420003f044004380432043e0434043804420420003a0420003f043e04320442043e0440043d044b043c042000370430043f0440043e04410430043c042000$$ENDHEX$$
// $$HEX98$$3d043004200041043e044504400430043d0435043d04380435042000380420003e044804380431043e0447043d043e043504200032044b04340435043b0435043d043804350420004104420440043e043a04380420003f044004380420003e0431043d04300440044304360435043d043804380420003e044804380431043a043804200032042000320432043e04340438043c044b04450420003f043e043b044c0437043e0432043004420435043b0435043c042000340430043d043d044b0445042000$$ENDHEX$$
// $$HEX2$$32042000$$ENDHEX$$ue_update (return 1) $$HEX51$$3f044004380420003f043e043f044b0442043a04350420003f0435044004350439044204380420003d0430042000340440044304330443044e0420004104420440043e043a04430420003204200041043f044004300432043e0447043d0438043a0435042000$$ENDHEX$$($$HEX14$$410420003f043e0441043b043504340443044e04490438043c042000$$ENDHEX$$return 1 $$HEX2$$32042000$$ENDHEX$$rowfocuschanging)
// 

end event

type st_2 from pfc_u_st_splitbar within w_sprw_all
integer x = 1413
integer width = 23
integer height = 2660
boolean bringtotop = true
boolean border = true
borderstyle borderstyle = stylelowered!
end type

event constructor;call super::constructor;this.of_Register(plb_ref, LEFT)
this.of_Register(dw_list, RIGHT)
this.of_Register(st_title, RIGHT)
this.of_Register(st_hor, RIGHT)
this.of_Register(dw_card, RIGHT)
this.of_SetBarColor(RGB(192, 192, 192))
end event

type dw_card from u_dw within w_sprw_all
event ue_update ( )
event ue_insert ( )
event ue_find ( )
event ue_copy ( )
event ue_blockkey pbm_keydown
event ue_blockscroll pbm_vscroll
integer x = 1445
integer y = 1300
integer width = 2711
integer height = 1360
integer taborder = 30
boolean bringtotop = true
boolean enabled = false
boolean vscrollbar = false
boolean livescroll = false
end type

event ue_update();dw_list.event ue_update()
end event

event ue_insert();dw_list.event ue_insert()

end event

event ue_find();dw_list.event ue_find( )
end event

event ue_copy();dw_list.event ue_copy( )
end event

event ue_blockkey;choose case key
	case KeyDownArrow!,KeyUpArrow!,KeyPageUp!,KeyPageDown!
		return 1
end choose	
end event

event ue_blockscroll;return 1
end event

event constructor;call super::constructor;
this.of_SetRowmanager(TRUE)

this.of_setparmlinkage( TRUE )
inv_parmlinkage.of_setlinkagetype( "card" )

end event

event rowfocuschanging;//Overraide
if not ib_need_scroll then
if currentrow = dw_list.getrow() then
	return 1
else
	return 0
end if	
else
	return 0
end if	
end event

event ue_edit;call super::ue_edit;dw_list.event ue_edit()
end event

event ue_delete;call super::ue_delete;dw_list.event ue_delete()
end event

event resize;call super::resize;this.SetDetailHeight(1, this.rowcount(), this.Height - 16)
end event

event buttonclicked;call super::buttonclicked;// ************************************************
//Modified: 	08.06.2021	by: Gronskiy
//     What: 	SYBASE-8431 $$HEX42$$14043e044004300431043e0442043a043004200032044b0433044004430437043a043804200030043a0442043e0432042000380420001404210420003f043e0420003a043004420430043b043e04330430043c04$$ENDHEX$$
// ************************************************
//Modified: 	02.08.2021	by: Gronskiy
//     What: 	SYBASE-8382 $$HEX41$$180437043c0435043d0435043d04380435042000440443043d043a04460438043e043d0430043b04300420003f043e04340431043e044004300420003f043e0434043f043804410430043d0442043e043204$$ENDHEX$$
//************************************************
//  SYBASE-17155  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 2026-01-16  $$HEX20$$3b043e043304380440043e04320430043d043804350420004204300431043b04380446044b042000$$ENDHEX$$ais_cat_pdf_location
// ************************************************
any	la_subj_id, la_subj_type, la_position, la_dep_id, la_subj_name, la_entity_id, la_company_id , la_value
long	ll_subj_id, ll_null, ll_dep_id, ll_count, ll_find, ll_basis_type_id, ll_row_child
decimal{0} ldec_entity_id, ldec_company_id, ldec_null, ldec_id_dover
string	ls_per_sex, ls_per_name, ls_find, ls_flag, ls_null, ls_our_subj_list, ls_division_list, ls_name
boolean	lb_AutoCommit   

any	la_legal_code, la_entity_type_id, la_old_id, la_entity_name, la_ind_keeper
long	ll_entity_type_id, ll_old_id
string	ls_legal_code, ls_entity_name, ls_ind_keeper, ls_inface=''
n_form_in_face  lnv_fif 
Long location_id
str_arr_any		iParam
Datawindow dw

datawindowchild ldwc, ldwc_dover
if row < 1 then return
SetNull(ll_null)

choose case lower(this.dataobject) 
		
	case 'd_report_signature_card_for_sprw'
		
		choose case lower(dwo.name)
			case 'b_person'
				//$$HEX27$$21043504390447043004410420003d0435042000310443043404430420003f04350440043504340435043b044b043204300442044c04$$ENDHEX$$, $$HEX27$$3d043e04200032043f043e0441043b04350434044104420432043804380420003e0431044f0437043004420435043b044c043d043e04$$ENDHEX$$
				// $$HEX13$$32044b0431043e04400420004404380437043b04380446043004$$ENDHEX$$
				inv_parmlinkage.of_setparmvalue("subj_id", -1)
				inv_parmlinkage.of_setparmvalue("return_type", "subj_id")
					
				inv_parmlinkage.of_setselectwindow( "w_gold_selectsubject_list", "w" )
				inv_parmlinkage.of_openselectwindow()
					
				if inv_parmlinkage.of_getparmvalue("subj_id", la_subj_id) <> 1 then return
				if inv_parmlinkage.of_getparmvalue("subj_type", la_subj_type) <> 1 then return
			
				ll_subj_id = long(la_subj_id)
				if nvl(ll_subj_id, -1) = -1 then return
				if string(la_subj_type) <> 'P' then return
	
				select per_sex, rtrim(isnull(per_last_name, '') +' '+ltrim(isnull(per_first_name, '') + ' '+ isnull(per_middle_name, '')))
				into :ls_per_sex, :ls_per_name
				from mis.dbo.person
				where subj_id = :ll_subj_id
				using sqlca;
				if sqlca.sqlcode < 0 then
					MessageBox("$$HEX6$$1e044804380431043a043004$$ENDHEX$$", sqlca.sqlerrtext, StopSign!)
					return
				end if
	
				this.SetItem(row, "person_subj_id",  ll_subj_id)
				this.SetItem(row, "per_sex",  ls_per_sex)
				this.SetItem(row, "per_name",  ls_per_name)
	

			case else
				
			end choose
		
	case 'd_ais_cat_basis_type_card'
		choose case lower(dwo.name)
				case'bt_del'	
					setnull(ll_null)
					this.object.entity_type[row] = ll_null
				case'bt_del_macro'	
					setnull(ldec_null)
					this.object.macrotype[row] = ldec_null	
				case'bt_del_parent_type_id'	
					setnull(ll_null)
					this.object.parent_type_id[row] = ll_null
				case else
				
		end choose
	case 'd_ref_act_template_free'	
				choose case lower(dwo.name)
				case'bt_del'	
					setnull(ldec_null)
					this.object.basis_type_id[row] = ldec_null	
				case else
				
				end choose
	//SYBASE-3581 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 28.06.2016 $$HEX1$$3304$$ENDHEX$$.			
	case 'd_ref_agreement_template_free'
	choose case lower(dwo.name)
		case 'bt_del_recep_id'
		setnull(ll_null)
				this.object.recep_id[row] = ll_null
		case else
				
				end choose
	// SYBASE-11332 $$HEX8$$25043e0445043b043e04320420001004$$ENDHEX$$. 16.02.2023
	case 'd_ref_ais_entity_test_partners_free'	
		choose case lower(dwo.name)
				case'bt_del_entity'	
					setnull(ll_null)
					this.object.entity_id[row] = ll_null
					this.object.subj_id[row] = ll_null
					this.object.old_id[row] = ll_null
					this.object.entity_name[row] = ""
					this.object.legal_code[row] = ""
					this.object.entity_type_id[row] = ll_null
					ib_need_save = true
				case 'bt_sel_entity'
					inv_parmlinkage.of_setselectwindow( "w_select_entity", "w" )
					
					inv_parmlinkage.of_setparmvalue("return_subj_id", -1)
					inv_parmlinkage.of_setparmvalue("return_entity_name",  "")
					inv_parmlinkage.of_openselectwindow()

					IF inv_parmlinkage.of_getparmvalue("return_entity_id",la_entity_id) = 1 THEN
						ldec_entity_id = dec(la_entity_id)
						if nvl(ldec_entity_id, -1) = -1 then return
						this.SetItem(row, "entity_id",  ldec_entity_id)
										
						IF inv_parmlinkage.of_getparmvalue("return_subj_id",la_subj_id) = 1 THEN
							ll_subj_id = long(la_subj_id)
							if nvl(ll_subj_id, -1) = -1 then return
							this.SetItem(row, "subj_id", ll_subj_id)
						END IF
						IF inv_parmlinkage.of_getparmvalue("return_entity_type_id", la_entity_type_id) = 1 THEN
							ll_entity_type_id = long(la_entity_type_id)
							this.SetItem(row, "entity_type_id", ll_entity_type_id)
						END IF	
						IF inv_parmlinkage.of_getparmvalue("return_entity_name", la_entity_name) = 1 THEN
							ls_entity_name = string(la_entity_name)
							this.SetItem(row, "entity_name", ls_entity_name)
						END IF	
						
						select legal_code, old_id 
							into :ls_legal_code, :ll_old_id
						from dbo.ais_entity
						where entity_id = :ldec_entity_id using sqlca;
						
						this.SetItem(row, "legal_code", ls_legal_code)
						this.SetItem(row, "old_id", ll_old_id)			
						ib_need_save = true
					END IF
		case else
				
		end choose
	// SYBASE-11481  $$HEX8$$25043e0445043b043e04320420001004$$ENDHEX$$. 16.02.2023	
	case 'd_ref_ais_entity_e_service_free'	
		choose case lower(dwo.name)
				case 'bt_del_entity'	
					setnull(ll_null)
					this.object.entity_id[row] = ll_null
					this.object.entity_name[row] = ""
					// SYBASE-12524 $$HEX8$$25043e0445043b043e04320420001004$$ENDHEX$$. 27.07.2023
					this.object.ag_id[row] = ll_null
					this.object.number[row] = ""
					this.object.basis_type_id[row] = ll_null
					ib_need_save = true
				// SYBASE-12524 $$HEX8$$25043e0445043b043e04320420001004$$ENDHEX$$. 27.07.2023
				case 'bt_del_ag_id'
					this.object.ag_id[row] = ll_null
					this.object.number[row] = ""
					this.object.basis_type_id[row] = ll_null
					ib_need_save = true
				case 'bt_sel_entity'
					inv_parmlinkage.of_setselectwindow( "w_select_entity", "w" )
					
					inv_parmlinkage.of_setparmvalue("return_subj_id", -1)
					inv_parmlinkage.of_setparmvalue("return_entity_name",  "")
					inv_parmlinkage.of_openselectwindow()

					IF inv_parmlinkage.of_getparmvalue("return_entity_id",la_entity_id) = 1 THEN
						ldec_entity_id = dec(la_entity_id)
						if nvl(ldec_entity_id, -1) = -1 then return
						this.SetItem(row, "entity_id",  ldec_entity_id)
										
						IF inv_parmlinkage.of_getparmvalue("return_entity_name", la_entity_name) = 1 THEN
							ls_entity_name = string(la_entity_name)
							this.SetItem(row, "entity_name", ls_entity_name)
						END IF	
						ib_need_save = true
				END IF
		case else
				
		end choose
	// SYBASE-12549  $$HEX8$$25043e0445043b043e04320420001004$$ENDHEX$$. 04.08.2023	
	case 'd_ref_ais_entity_e_service_nt_free'	
		choose case lower(dwo.name)
				case 'bt_del_entity'	
					setnull(ll_null)
					this.object.entity_id[row] = ll_null
					this.object.entity_name[row] = ""
					this.object.ag_id[row] = ll_null
					this.object.number[row] = ""
					this.object.basis_type_id[row] = ll_null
					ib_need_save = true
				case 'bt_del_ag_id'
					this.object.ag_id[row] = ll_null
					this.object.number[row] = ""
					this.object.basis_type_id[row] = ll_null
					ib_need_save = true
				case 'bt_sel_entity'
					inv_parmlinkage.of_setselectwindow( "w_select_entity", "w" )
					
					inv_parmlinkage.of_setparmvalue("return_subj_id", -1)
					inv_parmlinkage.of_setparmvalue("return_entity_name",  "")
					inv_parmlinkage.of_openselectwindow()

					IF inv_parmlinkage.of_getparmvalue("return_entity_id",la_entity_id) = 1 THEN
						ldec_entity_id = dec(la_entity_id)
						if nvl(ldec_entity_id, -1) = -1 then return
						this.SetItem(row, "entity_id",  ldec_entity_id)
										
						IF inv_parmlinkage.of_getparmvalue("return_entity_name", la_entity_name) = 1 THEN
							ls_entity_name = string(la_entity_name)
							this.SetItem(row, "entity_name", ls_entity_name)
						END IF	
						ib_need_save = true
				END IF
		case else
				
		end choose
		//Sybase-1677 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 25.07.2013 $$HEX1$$3304$$ENDHEX$$.
	case 'd_ag_report_sign_free'	
		choose case lower(dwo.name)
				case'bt_del_entity'	
					setnull(ll_null)
					this.object.entity_id[row] = ll_null
				case 'bt_sel_entity'
					inv_parmlinkage.of_setselectwindow( "w_select_entity", "w" )
					inv_parmlinkage.of_setparmvalue("return_entity_id",-1)
					inv_parmlinkage.of_setparmvalue("return_entity_name", "")
				//	inv_parmlinkage.of_setparmvalue("return_entity_type_id", 4)
					inv_parmlinkage.of_setparmvalue("return_entity_type_id", -1) // SYBASE-8382
					inv_parmlinkage.of_setparmvalue("company_id", nvl(this.GetItemDecimal(row, "our_subj_id"),-1))
					inv_parmlinkage.of_setparmvalue("return_position",'')
					inv_parmlinkage.of_setparmvalue("return_ais_dep_id", -1)
					inv_parmlinkage.of_setparmvalue("return_type","entity_sign")
					inv_parmlinkage.of_setparmvalue("return_company_id",-1)
					inv_parmlinkage.of_openselectwindow()
					IF inv_parmlinkage.of_getparmvalue("return_entity_id",la_entity_id) = 1 THEN
						ldec_entity_id = dec(la_entity_id)
						if nvl(ldec_entity_id, -1) = -1 then return
						this.SetItem(row, "entity_id",  ldec_entity_id)
						this.getchild( 'id_dover', ldwc_dover)
						ldwc_dover.settransobject( sqlca)
						ldwc_dover.retrieve(ldec_entity_id )
						inv_parmlinkage.of_getparmvalue("return_entity_name", la_subj_name)
						ls_per_name = string(la_subj_name)
						inv_parmlinkage.of_getparmvalue("return_position", la_position)
						inv_parmlinkage.of_getparmvalue("return_ais_dep_id", la_dep_id)
						inv_parmlinkage.of_getparmvalue("return_company_id", la_company_id)
						ldec_company_id = dec(la_company_id)
						this.SetItem(row, "full_name", ls_per_name)
						this.SetItem(row, "short_name",  left(ls_per_name, pos(ls_per_name,' ') - 1) + mid(ls_per_name,pos(ls_per_name,' '),2 )+'.' + mid(ls_per_name,lastpos(ls_per_name,' '),2 )+'.' )
						this.SetItem(row, "position",  string(la_position))
						this.SetItem(row, "district_id",  dec(la_dep_id))
						if nvl(this.object.our_subj_id[row],-1)=-1 and ldec_company_id > 0 then
							this.SetItem(row, "our_subj_id", ldec_company_id)
						end if 
					END IF	
		case 'bt_del_district'
			setnull(ll_null)
			this.object.district_id[row] = ll_null
		case 'bt_sel_district'
			
		inv_parmlinkage.of_setselectwindow( "w_select_department", "w" )
		inv_parmlinkage.of_setparmvalue("ais_dep_id", -1)
		inv_parmlinkage.of_setparmvalue("dep_id", this.GetItemDecimal(row, "district_id"))
		inv_parmlinkage.of_openselectwindow()
		IF inv_parmlinkage.of_getparmvalue("ais_dep_id",la_dep_id) = 1 THEN
			ll_dep_id = long(la_dep_id)
			if nvl(ll_dep_id, -1) = -1 then return
			this.getchild( 'district_id', ldwc)
			ll_count = ldwc.rowcount( )
			if ll_count > 0 then
				ls_find = 'ais_dep_id ='+string(ll_dep_id)
				ll_find = ldwc.find( ls_find, 1, ll_count)
				if ll_find > 0 then
					ls_flag = nvl(ldwc.getitemstring( ll_find, 'flag_not_used'),'Y')
					if ls_flag='Y' then
						MessageBox('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!','$$HEX32$$12044b043104400430043d043e0420003d04350430043a044204380432043d043e04350420003f043e043404400430043704340435043b0435043d0438043504$$ENDHEX$$!',StopSign!)
						return 
					end if	
				end if
			end if
			this.SetItem(row, "district_id", ll_dep_id)
	end if
	case 'bt_del_basis_type'
		setnull(ll_null)
				this.object.basis_type_id[row] = ll_null
							ldec_entity_id = nvl(this.object.entity_id[row],-1)
					ll_basis_type_id = nvl(this.object.basis_type_id[row],-1)
					ldec_id_dover = nvl(this.object.id_dover[row],-1)
					this.getchild( 'id_dover', ldwc_dover)
					ldwc_dover.settransobject( sqlca)
					ldwc_dover.retrieve(ldec_entity_id, ll_basis_type_id )
				
					ll_find = ldwc_dover.find('id='+string(ldec_id_dover), 1 , ldwc.rowcount())
					if ll_find > 0 then
						this.object.fix_poln[row] =ldwc_dover.getitemdecimal( ll_find, 'fix_poln') 
						this.object.id_state[row] =ldwc_dover.getitemdecimal( ll_find, 'id_state') 
						this.object.date_from[row] =ldwc_dover.getitemdatetime( ll_find, 'date_from') 
						this.object.date_to[row] =ldwc_dover.getitemdatetime( ll_find, 'date_to') 
						this.object.date_cancel[row] =ldwc_dover.getitemdatetime( ll_find, 'date_cancel') 
					else
						this.object.fix_poln[row] =0
					end if	
					
	case 'bt_form_in_face'
		//string ls_dolgnost, ls, ls_dep, ls_fio, ls_dover, ls_im
		//long ll_len, ll_ais_dep_id, ll_ret, ll_sex
		
		// SYBASE-14392 ABogachenkov 31.05.2024   $$HEX3$$100418042104$$ENDHEX$$. $$HEX16$$170430043f043e043b043d0435043d043804350420003f043e043b044f042000$$ENDHEX$$"$$HEX6$$120420003b04380446043504$$ENDHEX$$" $$HEX9$$3f043e0420003a043d043e043f043a043504$$ENDHEX$$
		// $$HEX35$$350441043b04380420003204200034043e0432043504400435043d043d043e044104420438042000370430043f043e043b043d0435043d043e0420003f043e043b0435042000$$ENDHEX$$"$$HEX6$$120420003b04380446043504$$ENDHEX$$", $$HEX31$$42043e04200042044f043d0435043c042000340430043d043d044b04350420003804370420004d0442043e0433043e0420003f043e043b044f0420002000$$ENDHEX$$-->>
		ldec_id_dover = nvl (this.object.id_dover[row], -1)
		if ldec_id_dover = -1 then return
		
		select isNull (person_info, '') into :ls_inface from dbo.ais_entity_dover where id = :ldec_id_dover ;
		if sqlca.sqlcode < 0 then
			MessageBox ('$$HEX9$$1e044804380431043a043004200011041404$$ENDHEX$$','$$HEX40$$1e044804380431043a04300420003f044004380420003f043e043b044304470435043d04380438042000340430043d043d044b044504200034043e0432043504400435043d043d043e04410442043804$$ENDHEX$$: ~n'+ sqlca.sqlErrtext, StopSign!)
			ls_inface=''
		end if
		
		if trim (ls_inface) <> '' then
			this.object.in_face[row] = ls_inface
			//  <<--
		else
			// $$HEX20$$3f043e043504450430043b04380420003f043e042000410442043004400438043d043a0435042000$$ENDHEX$$...
			// SYBASE-16695 $$HEX27$$1a043e044004400435043a044204380440043e0432043a043004200044043e0440043c04380440043e04320430043d0438044f042000$$ENDHEX$$"$$HEX6$$120420003b04380446043504$$ENDHEX$$"  ABogachenkov 14.05.2025	-->>
			// $$HEX32$$42043e043b044c043a043e04200034043b044f042000310443043c04300436043d043e043904200034043e0432043504400435043d043d043e04410442043804$$ENDHEX$$, $$HEX35$$3f0440043e0420001c04270414042000340430043d043d044b043904200041043f044004300432043e0447043d0438043a0420003d043504200037043d043004350442042000$$ENDHEX$$!!!
			lnv_fif = create n_form_in_face

			ls_inface = lnv_fif.uf_form_in_face4dover (ldec_id_dover, 0, 1)
			
			this.object.in_face[row] = ls_inface
			destroy lnv_fif
			/*
			//$$HEX9$$14043e043b0436043d043e04410442044c04$$ENDHEX$$
			ls_dolgnost = nvl(this.object.position[row],'')
			ls = Space(1024)
			ll_len = Len(ls)
			GetAppointmentPadeg(ls_dolgnost, 4,ref ls, ll_len)
			ls_dolgnost = lower(ls)
			if right(ls_dolgnost,3) ='$$HEX3$$42043e044004$$ENDHEX$$' or right(ls_dolgnost,3) ='$$HEX3$$380441044204$$ENDHEX$$' then ls_dolgnost += '$$HEX1$$3004$$ENDHEX$$'
			//$$HEX13$$1f043e043404400430043704340435043b0435043d0438043504$$ENDHEX$$
				ll_ais_dep_id = nvl(this.object.district_id[row],0)
			if ll_ais_dep_id > 0 then
				ls_dep = trim(uf_get_ais_dep(ll_ais_dep_id, '') )
				if pos(lower(ls_dep),'$$HEX10$$3c0435043d043504340436043c0435043d044204$$ENDHEX$$')> 0 then
					ls_dep = env.uf_replace(ls_dep, '$$HEX11$$1c0435043d043504340436043c0435043d0442043004$$ENDHEX$$', '')
					ls_dep = env.uf_replace(ls_dep, '$$HEX11$$3c0435043d043504340436043c0435043d0442043004$$ENDHEX$$', '')
					ls_dep = env.uf_replace(ls_dep, '$$HEX10$$1c0435043d043504340436043c0435043d044204$$ENDHEX$$', '')
					ls_dep = env.uf_replace(ls_dep, '$$HEX10$$3c0435043d043504340436043c0435043d044204$$ENDHEX$$', '')
					ls_dep = env.uf_replace(ls_dep, '  ', ' ')		
				end if
			end if
			if trim(ls_dep) <> '' then ls_dolgnost += ' '+ls_dep
			//$$HEX44$$1f043e043f0440043e043104430435043c0420003e043f0440043504340435043b04380442044c0420003f043e043b0420003f043e04200038043c0435043d04380420003f043e0441044004350434043d0438043a043004$$ENDHEX$$
			ls_name = nvl(this.object.full_name[row],'')
			ll_ret = GetSex(ls_name)
			choose case ll_ret
				case 0
					//$$HEX7$$360435043d0441043a0438043904$$ENDHEX$$
					ll_sex = 2
					ls_im = ' $$HEX38$$34043504390441044204320443044e04490443044e0420003d04300420003e0441043d043e04320430043d0438043804200034043e0432043504400435043d043d043e044104420438042000$$ENDHEX$$'
				case 1
					//$$HEX7$$3c044304360441043a043e043904$$ENDHEX$$
					ll_sex = 1
					ls_im = ' $$HEX39$$34043504390441044204320443044e044904350433043e0420003d04300420003e0441043d043e04320430043d0438043804200034043e0432043504400435043d043d043e044104420438042000$$ENDHEX$$'
				case -1
					ll_sex = -1
					ls_im = ' $$HEX39$$34043504390441044204320443044e044904350433043e0420003d04300420003e0441043d043e04320430043d0438043804200034043e0432043504400435043d043d043e044104420438042000$$ENDHEX$$'
			end choose			
			ls = Space(1024)
			ls_fio =ls_name
			ll_len = Len(ls)
			choose case ll_sex
				case 1
					GetFIOPadegFS(ls_fio,true, 2, ls, ll_len)
				case 2
					GetFIOPadegFS(ls_fio,false,  2, ls, ll_len)
				case else
				GetFIOPadegFSAS(ls_fio,  2, ls, ll_len)
				
			end choose
			ls_name = ls
			ls = "Evaluate('LookUpDisplay(id_dover)', " + String(row) + ")"
			ls_dover = this.Describe(ls)
			//ls_dover = env.uf_replace(ls_dover, ' $$HEX3$$3e0442042000$$ENDHEX$$', '$$HEX9$$32044b04340430043d043d043e0439042000$$ENDHEX$$')
			this.SetItem(row, "in_face", ls_dolgnost +' '+ls_name +',' + ls_im +ls_dover)
			*/
			//   <<--
		end if
			
	case 'bt_del_recep_id'
		setnull(ll_null)
				this.object.recep_id[row] = ll_null
	
	case else
				
	end choose		
		
	// SYBASE-3008 $$HEX11$$13043e043b043e043204300447043504320430042000$$ENDHEX$$27.07.2015
	// $$HEX27$$100434044004350441043004200034043b044f04200041043e044504400430043d0435043d0438044f04200030043a0442043e043204$$ENDHEX$$-PDF
	case 'd_ref_pdf_location_card','d_ref_pdf_location_card_9039'
		
		SetNull(ls_name)
		SetNull(ll_dep_id)
		setnull(ll_null)
		SetNull(ls_null)
		CHOOSE CASE lower(dwo.name)
			case'bt_del_entity'	
					this.object.entity_id[row] = ll_null
				case 'bt_sel_entity'
		inv_parmlinkage.of_setselectwindow( "w_select_entity", "w" )
		inv_parmlinkage.of_setparmvalue("return_entity_id",-1)
		inv_parmlinkage.of_setparmvalue("return_entity_name", "")
		If this.dataobject = 'd_ref_pdf_location_card_9039' Then
			inv_parmlinkage.of_setparmvalue("return_entity_type_id", 2) //$$HEX14$$12044b0431043e0440042000310440043e043a04350440043e043204$$ENDHEX$$
		Else
			inv_parmlinkage.of_setparmvalue("return_entity_type_id", -1)			
		End If
		inv_parmlinkage.of_setparmvalue("company_id", nvl(this.GetItemDecimal(row, "our_subj_id"),-1))
		inv_parmlinkage.of_setparmvalue("return_position",'')
		inv_parmlinkage.of_setparmvalue("return_ais_dep_id", -1)
		inv_parmlinkage.of_setparmvalue("return_type","entity_sign")
		inv_parmlinkage.of_setparmvalue("return_company_id",-1)
		inv_parmlinkage.of_openselectwindow()
		IF inv_parmlinkage.of_getparmvalue("return_entity_id",la_entity_id) = 1 THEN
			ldec_entity_id = dec(la_entity_id)
			if nvl(ldec_entity_id, -1) = -1 then return
			this.SetItem(row, "entity_id",  ldec_entity_id)
			inv_parmlinkage.of_getparmvalue("return_entity_name", la_subj_name)
			ls_per_name = string(la_subj_name)
			this.object.ais_dep_id[row] =ll_dep_id
			this.object.dep_full_name[row] =ls_null
//			inv_parmlinkage.of_getparmvalue("return_position", la_position)
//			inv_parmlinkage.of_getparmvalue("return_ais_dep_id", la_dep_id)
			inv_parmlinkage.of_getparmvalue("return_company_id", la_company_id)
			ldec_company_id = dec(la_company_id)
			this.SetItem(row, "entity_name", ls_per_name)
//			this.SetItem(row, "position",  string(la_position))
//			this.SetItem(row, "district_id",  dec(la_dep_id))
			//$$HEX25$$1c0435043d044f0435043c04200042043e043b044c043a043e042000350441043b04380420003f044304410442043e043504$$ENDHEX$$, $$HEX24$$3f043e0441043a043e043b044c043a04430420003d0435043f043e043d044f0442043d043e0420003f043e043a043004$$ENDHEX$$, $$HEX9$$470442043e042000380420003a0430043a04$$ENDHEX$$
			if nvl(this.object.our_subj_id[row],-1)=-1 and ldec_company_id > 0 then
				this.SetItem(row, "our_subj_id", ldec_company_id)
			end if 
		END IF		
			// $$HEX22$$1e044704380441044204380442044c0420003f043e043404400430043704340435043b0435043d0438043504$$ENDHEX$$
			CASE 'b_del_dep'
				this.object.dep_full_name[row] = ls_name
				this.object.ais_dep_id[row] = ll_dep_id
				
			// $$HEX19$$12044b0431043e04400420003f043e043404400430043704340435043b0435043d0438044f04$$ENDHEX$$
			CASE 'b_sel_dep'

				this.AcceptText()
				inv_parmlinkage.of_setselectwindow( "w_select_department", "w" )
				inv_parmlinkage.of_setparmvalue("ais_dep_id", -1)
				inv_parmlinkage.of_setparmvalue("dep_id", this.GetItemDecimal(row, "ais_dep_id"))
				inv_parmlinkage.of_setparmvalue("company_id", this.GetItemDecimal(row, "our_subj_id"))
				
				inv_parmlinkage.of_openselectwindow()
				
				IF inv_parmlinkage.of_getparmvalue("ais_dep_id",la_value) <>  1 THEN RETURN
				ll_dep_id = long(la_value)
				if nvl(ll_dep_id, -1) = -1 THEN RETURN
				
				IF inv_parmlinkage.of_getparmvalue("dep_name",la_value) <>  1 THEN RETURN
				ls_name = string(la_value)
				
				IF inv_parmlinkage.of_getparmvalue("flag_not_used",la_value) <>  1 THEN RETURN
				IF string(la_value) = 'Y' Then
					MessageBox('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!','$$HEX32$$12044b043104400430043d043e0420003d04350430043a044204380432043d043e04350420003f043e043404400430043704340435043b0435043d0438043504$$ENDHEX$$!',StopSign!)
					RETURN 
				END IF
				
				this.object.ais_dep_id[row] = ll_dep_id
				this.object.dep_full_name[row] = ls_name
				this.object.entity_id[row] = ll_null
				this.object.entity_name[row] =ls_null
			CASE 'b_del_path'
				this.object.location_path[row] = ls_name

			CASE 'b_del_com_deducted'		//SYBASE-9955 30-03-2023	Gurin		
				this.object.com_deducted[row] = ll_null
				
			CASE 'b_sel_path'
				ls_name = NVL(this.object.location_path[row] , "")
				IF GetFolder ( "$$HEX12$$12044b0431044004300442044c0420003f04430442044c04$$ENDHEX$$", ls_name ) = 1 THEN this.object.location_path[row] = ls_name
			//<!-- SYBASE-8431
			case'b_del_manager'	
					this.object.manager_id[row] = ll_null
			case 'b_sel_manager'
					inv_parmlinkage.of_setselectwindow( "w_select_entity", "w" )
					inv_parmlinkage.of_setparmvalue("return_entity_id",-1)
					inv_parmlinkage.of_setparmvalue("return_entity_name", "")
					inv_parmlinkage.of_setparmvalue("return_entity_type_id", -1)
					inv_parmlinkage.of_setparmvalue("company_id", nvl(this.GetItemDecimal(row, "our_subj_id"),-1))
					inv_parmlinkage.of_setparmvalue("return_position",'')
					inv_parmlinkage.of_setparmvalue("return_ais_dep_id", -1)
					inv_parmlinkage.of_setparmvalue("return_type","entity_sign")
					inv_parmlinkage.of_setparmvalue("return_company_id",-1)
					inv_parmlinkage.of_openselectwindow()
					IF inv_parmlinkage.of_getparmvalue("return_entity_id",la_entity_id) = 1 THEN
						ldec_entity_id = dec(la_entity_id)
						if nvl(ldec_entity_id, -1) = -1 then return
						this.SetItem(row, "manager_id",  ldec_entity_id)
						inv_parmlinkage.of_getparmvalue("return_entity_name", la_subj_name)
						ls_per_name = string(la_subj_name)
						this.SetItem(row, "manager_name", ls_per_name)
					END IF
				case "b_recep_name" 
					uf_multiselect(this, row, this.object.recep_name, dwo, "", "RECEP", 150, 1)
				case "b_del_recep_name"	
					this.SetItem(row, "recep_name",'%')
				case 'b_audit_ais_cat_pdf_location'  							//  SYBASE-17155  $$HEX6$$270430043304300420001204$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 2026-01-16  $$HEX20$$3b043e043304380440043e04320430043d043804350420004204300431043b04380446044b042000$$ENDHEX$$ais_cat_pdf_location	 		
						dw = this
						location_id = this.object.location_id[ row ]
						iParam.tparm[ 1 ] = 'd_audit_ais_cat_pdf_location'																					// $$HEX13$$1d04300438043c0435043d043e04320430043d04380435042000$$ENDHEX$$DataObject DW $$HEX34$$3e0442043e043104400430043604300435043c043e0439042000320420003e043a043d04350420003604430440043d0430043b0430042000300443043404380442043004$$ENDHEX$$
						iParam.tparm[ 2 ] = True																													// $$HEX40$$1f0440043e0432043e043404380442044c0420003f043e04380441043a042000380437043c0435043d0435043d04380439042000320420003f043e043b044f0445042000300443043404380442043004$$ENDHEX$$, $$HEX33$$34043b044f04200038044504200032044b04340435043b0435043d0438044f0420003f044004380420003e0442043e04310440043004360435043d04380438042000$$ENDHEX$$
						iParam.tparm[ 3 ] = 'register_datetime,register_operator,id_audit,change_datetime,change_operator,state_mode'	// $$HEX59$$21043f04380441043e043a0420003f043e043b043504390420004204300431043b04380446044b042000380441043a043b044e044704300435043c044b04450420003804370420003e0442043e04310440043004360435043d0438044f042000380420003e0431044004300431043e0442043a043804$$ENDHEX$$
						iParam.tparm[ 4 ] = 'ais_cat_pdf_location_audit'																						// $$HEX14$$2204300431043b043804460430042000300443043404380442043004$$ENDHEX$$
						iParam.tparm[ 5 ] = 'location_id'																											// $$HEX17$$1d04300438043c0435043d043e04320430043d043804350420003f043e043b044f04$$ENDHEX$$, $$HEX48$$3f043e0420003a043e0442043e0440043e043c0443042000340435043b0430043504420441044f04200032044b0431043e0440042000370430043f0438044104350439042000320420003e043a043d043e042000300443043404380442043004$$ENDHEX$$
						iParam.tparm[ 6 ] = String( this.object.location_id[ row ] )																			// $$HEX13$$17043d043004470435043d043804350420003f043e043b044f04$$ENDHEX$$, $$HEX49$$3f043e0420003a043e0442043e0440043e043c0443042000340435043b0430043504420441044f04200032044b0431043e0440042000370430043f0438044104350439042000320420003e043a043d043e0420003004430434043804420430042000$$ENDHEX$$
						iParam.tparm[ 7 ] = 'change_datetime'																									// $$HEX17$$1d04300438043c0435043d043e04320430043d043804350420003f043e043b044f04$$ENDHEX$$, $$HEX22$$320420003a043e0442043e0440043e043c04200043043a043004370430043d044b0420003404300442044b04$$ENDHEX$$-$$HEX18$$3204400435043c0435043d044f042000380437043c0435043d0435043d04380439042000$$ENDHEX$$
						iParam.tparm[ 8 ] = 'change_operator'																									// $$HEX17$$1d04300438043c0435043d043e04320430043d043804350420003f043e043b044f04$$ENDHEX$$, $$HEX33$$320420003a043e0442043e0440043e043c04200043043a043004370430043d0420003004320442043e04400430042000380437043c0435043d0435043d0438043904$$ENDHEX$$
						iParam.tparm[ 9 ] = 'register_datetime,register_operator,use_face,entity_id,entity_type_id,id_audit' 						// $$HEX12$$21043f04380441043e043a0420003f043e043b0435043904$$ENDHEX$$, $$HEX103$$3a043e0442043e0440044b043504200034043e043b0436043d044b04200031044b0442044c0420003f0440043e04460435043404430440043e04390420003f0440043e04380433043d043e044004380440043e04320430043d044b04200038042000380441043a043b044e04470435043d044b04200020003f0440043804200044043e0440043c04380440043e04320430043d04380438042000400435043a043e04400434044104350442043004200034043b044f0420003e043a043d0430042000430430043404380442043004$$ENDHEX$$
						iParam.tparm[ 10 ] = 'id_audit'																												// $$HEX8$$18043c044f0420003f043e043b044f04$$ENDHEX$$-$$HEX13$$3a043b044e044704300420004204300431043b04380446044b04$$ENDHEX$$
						iParam.tparm[ 11 ] = 1																														// $$HEX17$$20043504360438043c04200020003f0440043e04460435043404430440044b042000$$ENDHEX$$:  1 - $$HEX16$$32044b043404300442044c042000400435043a043e0440043404410435044204$$ENDHEX$$
						iParam.tparm[ 12 ] = dw																													
						iParam.tparm[ 13 ] = this.getrow()
						iParam.tparm[ 14 ] = this.getparent( )
						iParam.tparm[ 15 ] =  4000 																												// $$HEX34$$180437043c0435043d04380442044c04200048043804400438043d04430420003e043a043d04300420003d043004200043043a043004370430043d043d0443044e042000$$ENDHEX$$( $$HEX5$$350441043b0438042000$$ENDHEX$$<> 0 )
						iParam.tparm[ 16 ] = 0 																														// $$HEX34$$180437043c0435043d04380442044c04200032044b0441043e044204430420003e043a043d04300420003d043004200043043a043004370430043d043d0443044e042000$$ENDHEX$$( $$HEX5$$350441043b0438042000$$ENDHEX$$<> 0 )
						OpenWithParm( w_audit_show, iParam )  
			//-->		
			CASE ELSE
		END CHOOSE
		
	// SYBASE-3330 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$, 18.04.2016 	 "$$HEX73$$21043f044004300432043e0447043d0438043a042000370430043a0440044b0442044b04450420003f043504400438043e0434043e043204200034043b044f04200031043b043e043a04380440043e0432043a043804200032044b043f043b043004420420001a04120420003f043e042000380441043a043e0432043e04390420003404300432043d043e04410442043804$$ENDHEX$$"
	case 'd_ref_ais_cat_closed_period_card'
		choose case lower(dwo.name)
			case 'b_clear_company'
				this.SetItem(row, "our_subj_id", ll_null)
				this.SetItem(row, "our_subj_list", '')
				this.object.t_filial_info.Text = ''
			case 'b_clear_division'
				this.SetItem(row, "division_id", ll_null)
				this.SetItem(row, "division_list", '')
				this.object.t_division_info.Text = ''
				
			case 'b_select_company' //$$HEX28$$1c043d043e043604350441044204320435043d043d044b043904200032044b0431043e04400420003a043e043c043f0430043d0438043904$$ENDHEX$$
				
				ls_our_subj_list = this.object.our_subj_list[row]
				IF NVL(this.object.our_subj_id[row], 0) = -1 THEN  ls_our_subj_list = '-1'
 				OpenWithParm(w_sel_division, ls_our_subj_list) //$$HEX32$$1e0442043a0440044b043204300435043c042000410420003f043004400430043c0435044204400430043c0438042000440438043b04380430043b043e043204$$ENDHEX$$
				 
				if IsValid(Message) then
					if trim(nvl(Message.stringparm,'')) <> '' then
						ls_our_subj_list = trim(nvl(Message.stringparm,''))
				
						this.getchild( 'our_subj_id', ldwc) 
						ll_row_child =  ldwc.Find('subj_id = -2', 1, ldwc.rowcount())  
						if ls_our_subj_list<>'' and pos(ls_our_subj_list,',')> 0 then
							IF ll_row_child <= 0 THEN
								ldwc.SetFilter("")
								ldwc.Filter()
							END IF
							this.object.our_subj_id[row] = -2
						else
							// if this.object.our_subj_id[row] <> dec(ls_our_subj_list) and dec(ls_our_subj_list) > 0 then this.post event ue_change_company(dec(is_id_filial))
							this.object.our_subj_id[row] = dec(ls_our_subj_list)
							IF ll_row_child > 0 THEN ldwc.DeleteRow(ll_row_child)
						end if	
						this.object.our_subj_list[row] =  ls_our_subj_list
						this.object.t_filial_info.text = uf_get_company_list( ls_our_subj_list, ldwc)

						
					end if
				end if			
			case else
				
		end choose
	case  'd_ref_our_company_name_free'				
			choose case lower(dwo.name)
			case 'bt_del_bank_id'
				this.SetItem(row, "bank_id", ll_null)
			case 	'bt_del_addr_id'
				this.SetItem(row, "addr_id", ll_null)
		end choose	
	//SYBASE-4681/4714 $$HEX16$$1f0440043e0435043a044204200018043c043f043e0440044204350440044b04$$ENDHEX$$. $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2018-03-26	
	//$$HEX47$$1e0431043d043e0432043b0435043d043804350420003f0435044004350447043d044f0420003c04300440043e043a0420003f043e0420003f0440043e043304400430043c043c043504200038043c043f043e0440044204350440043004$$ENDHEX$$.
	case 'd_ref_importers_programm_free'
		choose case lower(dwo.name)
			case 'b_update_brand_list'
				ldec_entity_id = this.GetItemDecimal (row, "programm_id", Primary!, True) 
				//messagebox ("$$HEX22$$1e0431043d043e04320438043c0420003f04350440043504470435043d044c0420003c04300440043e043a04$$ENDHEX$$.", "$$HEX2$$1d044304$$ENDHEX$$, $$HEX3$$3a0430043a04$$ENDHEX$$-$$HEX6$$42043e042000420430043a04$$ENDHEX$$. $$HEX42$$17043404350441044c0420003d04300434043e0420003f0440043e04460435043404430440044304200032044b04370432044b0442044c042000410420003f043004400430043c043504420440043e043c042000$$ENDHEX$$- $$HEX15$$1d043e043c043504400420003f0440043e043304400430043c043c044b04$$ENDHEX$$: " + string(ldec_entity_id) + "!") 
				//$$HEX41$$1f0440043e0432043504400438043c0420003d0430043b04380447043804350420003c04300440043e043a04200034043b044f0420004d0442043e04390420003f0440043e043304400430043c043c044b04$$ENDHEX$$
				SELECT count(rib.Id_rec) 
				into :ll_count
				FROM dbo.ref_importers_car_brand rib
				where rib.Programm_id = :ldec_entity_id
				using sqlca;
				if sqlca.sqlcode < 0 then
					MessageBox("$$HEX6$$1e044804380431043a043004$$ENDHEX$$!", sqlca.sqlerrtext, StopSign!)
					return
				else
					if ll_count = 0 then 
						MessageBox( "$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!", "$$HEX16$$14043b044f0420003f0440043e043304400430043c043c044b04200016212000$$ENDHEX$$" + string(ldec_entity_id) + &
																 "~r~n~r~n$$HEX17$$41043f04380441043e043a0420003c04300440043e043a0420003f04430441044204$$ENDHEX$$!" + &
																 "~r~n~r~n$$HEX40$$170430043f043e043b043d04380442043504200041043f04380441043e043a0420003204200041043f044004300432043e0447043d0438043a043504200018043c043f043e0440044204350440044b04$$ENDHEX$$-$$HEX5$$3c04300440043a043804$$ENDHEX$$.", StopSign!)
						//return
					end if
				end if
				lb_AutoCommit = sqlca.AutoCommit   
				sqlca.AutoCommit = TRUE
				ll_count = sqlca.usp_get_importer_brand_list(ldec_entity_id)
				sqlca.AutoCommit = lb_AutoCommit
				if ll_count < 0 then 
					MessageBox ( '$$HEX11$$1e044804380431043a04380420003204200011041404$$ENDHEX$$', '$$HEX40$$1e044804380431043a04300420003e0431043d043e0432043b0435043d0438044f042000340430043d043d044b04450420003f043e0420003f0440043e043304400430043c043c043504200016212000$$ENDHEX$$' + string(ldec_entity_id))
				end if
				//ll_count = row
				ll_count = plb_ref.selectedindex( )
				//$$HEX33$$170430043d043e0432043e0420003f04350440043504470438044204300435043c0420004d0442043e044204200041043f044004300432043e0447043d0438043a04$$ENDHEX$$, $$HEX31$$3404300431044b042000430437044004350442044c04200032043d043504410435043d043d044b0435042000380437043c0435043d0435043d0438044f04$$ENDHEX$$. 
				plb_ref.event selectionchanged( ll_count)
				dw_list.scrolltorow( row)
			case else
		end choose
	//SYBASE-4681/4714 $$HEX16$$1f0440043e0435043a044204200018043c043f043e0440044204350440044b04$$ENDHEX$$. $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2018-03-26	$$HEX13$$1a043e043d04350446042000320441044204300432043a043804$$ENDHEX$$.
	
	//SYBASE-7367 $$HEX25$$100418042104200012044b043f043004340430044e04490438043904200041043f04380441043e043a04200026041f042000$$ENDHEX$$2021-04-08 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.
	case 'd_ref_chains_sales_oss_free'
		choose case lower(dwo.name)
			case 'b_load_from_file'
			//$$HEX57$$1704300433044004430437043a0430042000340430043d043d044b04450420003204200041043f044004300432043e0447043d0438043a042000260435043f043e0447043a04380420003f0440043e0434043004360420001e042104210420003804370420004404300439043b0430042000$$ENDHEX$$Excel
			
			//$$HEX15$$21043e0437043404300451043c0420003e0431044a0435043a0442042000$$ENDHEX$$Excel. 
			OLEObject 	myoleobject
			oleobject		myWorkBook	
			any			la_AnyValue		//$$HEX40$$140430043b04300435043c0420003f043504400435043c0435043d043d0443044e04200034043b044f0420003b044e0431043e0433043e042000420438043f0430042000340430043d043d044b044504$$ENDHEX$$
			int				li_Ret
			string			ls_Excel_path
			string			ls_path
			string			ls_file_name
			long			ll_next_row
			date			ld_current_date
			
			//$$HEX39$$1f043504400435043c0435043d043d044b043504200034043b044f042000340430043d043d044b04450420003804370420004404300439043b04300420003704300433044004430437043a043804$$ENDHEX$$
			long			ll_chain_id
			string			ls_info

			string			ls_header_col
			long			ll_col_num
			string			ls_err
			int				li_RC
			
			long			ll_rows_num
			long			ll_col_rep
			long			ll_col_last
			string			ls_header_card
			
			if MessageBox("$$HEX57$$1704300433044004430437043a0430042000340430043d043d044b04450420003204200041043f044004300432043e0447043d0438043a042000260435043f043e0447043a04380420003f0440043e0434043004360420001e042104210420003804370420004404300439043b0430042000$$ENDHEX$$Excel.", &
								"$$HEX29$$11044304340435043c0420003304400443043704380442044c042000340430043d043d044b04350420003804370420004404300439043b043004$$ENDHEX$$?" + &
								"~r~n~r~n", Question!, YesNo!) = 1 then
				myoleobject = CREATE OLEObject
				li_Ret = myoleobject.ConnectToNewObject ( "Excel.Application" )
				IF li_Ret  <>  0 THEN
					MessageBox("$$HEX6$$1e044804380431043a043004$$ENDHEX$$", "Error on Connect to Excel application: " + string(li_Ret))
					DESTROY(myoleobject)
					return -1
				END IF
				myoleobject.Visible = True
				ls_Excel_path = myoleobject.Path 
				ls_path = 'c:\*.xlsx'
				ls_file_name = ''
				li_Ret = GetFileOpenName ( "$$HEX11$$12044b0431043e04400420004404300439043b043004$$ENDHEX$$",  ls_path, ls_file_name, "XLS", "$$HEX6$$2404300439043b044b042000$$ENDHEX$$Excel (*.xls;*.xlsx),*.xls;*.xlsx" , "C:\")
				IF li_Ret <> 1 Then return -1
			
				myWorkBook = myoleobject.Workbooks.Open(ls_path)
				//$$HEX28$$21044204400443043a04420443044004300420004404300439043b043004200034043b044f0420003704300433044004430437043a043804$$ENDHEX$$.
				/*
				|1					|2								|
				------------------------------------------------
				|chai_id			|info							|
				------------------------------------------------
				|81				|$$HEX17$$220435043a044104420420003a043e043c043c0435043d0442043004090009000900$$ENDHEX$$|
				------------------------------------------------
				|ll_chain_id		|ls_info						|
				*/
			
				SetPointer(HourGlass!)
				ll_next_row = 0
				ld_current_date = Today()
				ll_rows_num = myWorkBook.Sheets(1).Range("A1", myWorkBook.Sheets(1).Range("A1").End(-4121)).Rows.Count
				// $$HEX26$$2704420435043d043804350420004104420440043e043a0420003f043504400432043e0433043e0420003b043804410442043004$$ENDHEX$$
				ll_chain_id =  1	//$$HEX53$$270442043e0431044b0420003f043e0441043b04350420004704420435043d0438044f0420003f043504400432043e04390420004104420440043e043a04380420003d043504200032044b0445043e043404380442044c042000380437042000460438043a043b043004$$ENDHEX$$.
				ls_header_card = st_hor.text
				do
					ll_next_row = ll_next_row + 1
					st_hor.text = ls_header_card + " $$HEX17$$1704300433044004430437043a04300420003804370420004404300439043b043004$$ENDHEX$$. $$HEX21$$1e043104400430043104300442044b04320430044e0420004104420440043e043a044304200016212000$$ENDHEX$$" + string(ll_next_row) + " $$HEX3$$380437042000$$ENDHEX$$" + string(ll_rows_num)
					//w_frame_ag.SetMicroHelp("$$HEX17$$1704300433044004430437043a04300420003804370420004404300439043b043004$$ENDHEX$$. $$HEX21$$1e043104400430043104300442044b04320430044e0420004104420440043e043a044304200016212000$$ENDHEX$$" + string(ll_next_row) + " $$HEX3$$380437042000$$ENDHEX$$" + string(ll_rows_num))
					
					if ll_next_row = 1 then		//$$HEX46$$120420003f043504400432043e04390420004104420440043e043a043504200034043e043b0436043d044b04200031044b0442044c0420003704300433043e043b043e0432043a0438042000410442043e043b04310446043e043204$$ENDHEX$$
							do
								//$$HEX24$$270438044204300435043c04200041043b043504340443044e0449043804350420003a043e043b043e043d043a043804$$ENDHEX$$.
								ll_col_num = ll_col_num + 1
								la_AnyValue = myWorkBook.Sheets(1).Cells(ll_next_row, ll_col_num).Value
								if Not IsNull(la_AnyValue) then
									ls_header_col = string(la_AnyValue)
								end if				
							loop until IsNull(la_AnyValue)	//$$HEX26$$150441043b04380420003704300433043e043b043e0432043a04300420003a043e043b043e043d043a04380420003d0435044204$$ENDHEX$$, $$HEX64$$370430043204350440044804300435043c042000460438043a043b0420003f043e0420003a043e043b043e043d043a0430043c04200038042000370430043f0438043c0438043d04300435043c0420003d043e043c043504400420003a043e043b043e043d043a043804200034043b044f0420003e0442044704510442043004$$ENDHEX$$.
							ll_col_rep = ll_col_num			//$$HEX13$$1d043e043c043504400420003a043e043b043e043d043a043804$$ENDHEX$$, $$HEX43$$3a04430434043004200031044304340435043c0420003f0438044104300442044c04200040043504370443043b044c0442043004420420003704300433044004430437043a04380420004104420440043e043a043804$$ENDHEX$$.
							ll_col_last = ll_col_num - 1		//$$HEX42$$1d043e043c043504400420003a044004300439043d043504390420003a043e043b043e043d043a0438042000340430043d043d044b044504200034043b044f0420003704300433044004430437043a0438042000$$ENDHEX$$($$HEX18$$37043404350441044c04200034043e043b0436043d043e04200031044b0442044c042000$$ENDHEX$$2)
					end if
					if ll_next_row > 1 then
						//$$HEX32$$270438044204300435043c04200037043d043004470435043d04380435042000320420003f043504400432043e04390420003a043e043b043e043d043a043504$$ENDHEX$$, $$HEX28$$420430043c0420003e0431044f0437043004420435043b044c043d043e04200034043e043b04360435043d04200031044b0442044c042000$$ENDHEX$$chain_id ($$HEX8$$1d043e043c0435044004200026041f04$$ENDHEX$$) 
						ll_col_num = 1
						la_AnyValue = myWorkBook.Sheets(1).Cells(ll_next_row, ll_col_num).Value
						if IsNull(la_AnyValue) then 
							ll_chain_id =  0 
						else 
							ll_chain_id = long(la_AnyValue)
						end if
						//$$HEX26$$150441043b04380420003f0435044004320430044f0420003a043e043b043e043b043d043a04300420003f044304410442043004$$ENDHEX$$, $$HEX41$$42043e042000470438044204300442044c04200034044004430433043804350420003a043e043b043e043d043a0438042000380420004104420440043e043a04380420003d04350420003d04300434043e04$$ENDHEX$$, $$HEX10$$3f043e0440043004200034043e043c043e043904$$ENDHEX$$.
						if ll_chain_id > 0 then
							//$$HEX24$$270438044204300435043c04200041043b043504340443044e0449043804350420003a043e043b043e043d043a043804$$ENDHEX$$.
							//ll_col_num = ll_col_num + 1
							for ll_col_num = 1 to ll_col_last
								la_AnyValue = myWorkBook.Sheets(1).Cells(ll_next_row, ll_col_num).Value
									choose case ll_col_num
										case 1
											ll_chain_id = long(la_AnyValue) 
										case 2
											ls_info = string(la_AnyValue) 
										//$$HEX30$$140430043b044c044804350420003a043e043b043e043d043a04380420003c043e0436043d043e0420003d0435042000470438044204300442044c04$$ENDHEX$$, $$HEX31$$420430043c042000340430043d043d044b043504200047043804410442043e04200034043b044f04200038043d0444043e0440043c043804460438043804$$ENDHEX$$.
										case else
											/*statementblock*/	
									end choose
							next
							//$$HEX21$$12044104350420003a043e043b043e043d043a04380420003f0440043e0447043804420430043b043804$$ENDHEX$$, $$HEX37$$3c043e04360435043c04200034043e04310430043204380442044c0420003d043e04320443044e042000370430043f04380441044c042000320420004204300431043b04380446044304$$ENDHEX$$.
							ls_err = ""
							li_Ret = 0
							//$$HEX16$$120441044204300432043b044f0435043c042000340430043d043d044b043504$$ENDHEX$$, $$HEX28$$350441043b04380420003a043e043d04420440043e043b044c0420003f0440043e04480451043b042000430441043f04350448043d043e04$$ENDHEX$$.
							ls_err = "$$HEX19$$17043004330440044304360435043d043e0420003804370420004404300439043b0430042000$$ENDHEX$$" + string(ld_current_date, "yyyy-mm-dd") + " " + string(Now(), "hh:mm:ss") + "."
							INSERT INTO dbo.ref_chains_sales_OSS 
								( chain_id, info ) 
							VALUES ( :ll_chain_id, :ls_info ) 
							USING sqlca;
							li_RC = sqlca.SQLCode 
							if li_RC <> 0  then
								li_Ret = SQLCA.SQLDBCode
								ls_err = "$$HEX56$$1e044804380431043a043004200034043e043104300432043b0435043d0438044f042000370430043f0438044104380420003204200041043f044004300432043e0447043d0438043a042000260435043f043e0447043a04380420003f0440043e0434043004360420001e0421042104$$ENDHEX$$.~r~nSQLDBCode = " + String(SQLCA.SQLDBCode) + "~r~n" + sqlca.sqlerrtext
								//exit		//$$HEX28$$150441043b043804200041043b044304470438043b04300441044c042000420430043a0430044f0420003e044804380431043a0430042000$$ENDHEX$$- $$HEX16$$32044b0445043e04340438043c042000380437042000460438043a043b043004$$ENDHEX$$, $$HEX25$$4d0442043e0420003f0440043e04410442043e042000420430043a0420003d04350420003b04350447043804420441044f04$$ENDHEX$$.
							else
								//ls_err = "$$HEX54$$14043e043104300432043b0435043d04300420003d043e04320430044f042000370430043f04380441044c0420003204200041043f044004300432043e0447043d0438043a042000260435043f043e0447043a04380420003f0440043e0434043004360420001e0421042104$$ENDHEX$$."
								sqlca.of_commit()
							end if
							//$$HEX21$$1f043804480435043c042000320420004104420440043e043a044304200015043a04410435043b044f04$$ENDHEX$$, $$HEX10$$320420003a043e043b043e043d043a0443042000$$ENDHEX$$14 $$HEX26$$40043504370443043b044c0442043004420420003e0431044004300431043e0442043a04380420004104420440043e043a043804$$ENDHEX$$.
							myWorkBook.Sheets(1).Cells(ll_next_row, ll_col_rep).Value = ls_err
							
							if li_RC = 0 or (li_RC = -1 and li_Ret = 2601) then
								//$$HEX20$$150441043b04380420003e044804380431043a04380420003d043504200031044b043b0430042000$$ENDHEX$$
								//$$HEX3$$38043b043804$$ENDHEX$$, $$HEX16$$350441043b043804200031044b043b04300420003e044804380431043a043004$$ENDHEX$$: SQLDBCode = 2601. Attempt to insert duplicate key row in object 'ref_chains_sales_OSS' with unique index 'PK_chain_id',
								//$$HEX19$$42043e0420003d0438044704350433043e042000410442044004300448043d043e0433043e04$$ENDHEX$$, $$HEX52$$3f043804480435043c042000320420004104420440043e043a04430420004404300439043b043004200041043e043e043104490435043d04380435042000380420003f0440043e0434043e043b043604300435043c04200040043004370433043e0432043e044004$$ENDHEX$$.
								li_RC = 0
							else
								exit		//$$HEX29$$150441043b043804200041043b044304470438043b04300441044c042000340440044304330430044f0420003e044804380431043a0430042000$$ENDHEX$$- $$HEX16$$32044b0445043e04340438043c042000380437042000460438043a043b043004$$ENDHEX$$, $$HEX25$$4d0442043e0420003f0440043e04410442043e042000420430043a0420003d04350420003b04350447043804420441044f04$$ENDHEX$$.
							end if
						end if	
					end if
				loop until ll_chain_id = 0					//$$HEX13$$1f0443044104420430044f0420004104420440043e043a043004$$ENDHEX$$, $$HEX13$$1d043e043c04350440043004200026041f0420003d0435044204$$ENDHEX$$, $$HEX13$$3f043e0440043004200032044b0445043e043404380442044c04$$ENDHEX$$.
				myoleobject.DisplayAlerts = False		//$$HEX24$$1e0442043a043b044e044704300435043c0420003f0440043504340443043f04400435043604340430043b043a044304$$ENDHEX$$, $$HEX41$$470442043e0431044b0420003f04350440043504370430043f0438044104300442044c0420004404300439043b04200041042000420430043a0438043c04200036043504200038043c0435043d0435043d04$$ENDHEX$$, $$HEX16$$350441043b04380420003e043d04200043043604350420003504410442044c04$$ENDHEX$$.
				myWorkBook.Save							//$$HEX47$$21043e044504400430043d0438043c042000320420004404300439043b043504200040043504370443043b044c044204300442044b0420003f0440043e043204350440043a0438042000380420003704300433044004430437043a043804$$ENDHEX$$.
				myoleobject.DisplayAlerts = True		//$$HEX24$$1e0442043a043b044e044704300435043c0420003f0440043504340443043f04400435043604340430043b043a044304$$ENDHEX$$, $$HEX41$$470442043e0431044b0420003f04350440043504370430043f0438044104300442044c0420004404300439043b04200041042000420430043a0438043c04200036043504200038043c0435043d0435043d04$$ENDHEX$$, $$HEX16$$350441043b04380420003e043d04200043043604350420003504410442044c04$$ENDHEX$$.
				myWorkBook.Close(False)
				myoleobject.quit			//$$HEX56$$150441043b04380420004d0442043e0433043e0420003d04350420004104340435043b04300442044c04200015041a04210415041b042c0420003e044104420430043d043504420441044f042000320420003f0440043e0446043504410441043004450420003a043e043c043f043004$$ENDHEX$$. DESTROY(myoleobject) $$HEX16$$37043404350441044c0420003d04350420003f043e043c043e04360435044204$$ENDHEX$$!
				//myoleobject.disconnectobject
				DESTROY(myoleobject)
				if li_RC = 0 then ls_err = "$$HEX18$$1704300433044004430437043a043004200032044b043f043e043b043d0435043d043004$$ENDHEX$$." 
				st_hor.text = ls_header_card
				MessageBox("$$HEX28$$1704300433044004430437043a0430042000410440043e043a043e04320420003f043504400435044704380441043b0435043d0438044f04$$ENDHEX$$.", ls_err + " $$HEX28$$20043504370443043b044c044204300442044b0420003704300433044004430437043a0438042000320420004404300439043b0435042000$$ENDHEX$$'" + ls_path + "' $$HEX12$$320420003a043e043b043e043d043a043504200016212000$$ENDHEX$$" + string(ll_col_rep) + ".", Information!, Ok!)
				return 0
			end if
				
		end choose		
	//SYBASE-7754 $$HEX65$$10041804210420001d0430044104420440043e04350447043d0430044f0420004204300431043b043804460430042000380420003b043e04330438043a04300420003e043f0440043504340435043b0435043d0438044f042000410440043e043a043e04320420003f043504400435044704380441043b0435043d0438044f042000$$ENDHEX$$2021-04-27 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.
	case 'd_ref_ais_basis_td_param_free'
		choose case lower(dwo.name)
			case 'b_delete'
				this.SetItem(row, "entity_id", -1)
				//SetNull(ll_mid_id)
				//this.SetItem(row, "mid_name", this.Describe("Evaluate('LookupDisplay(entity_id)', 1)"))
		
				/*
				long			ll_mid_id, ll_row_child
				any 			la_mid_id, li_et
				string			ls_com_type, ls_button_name, ls_enabled
	
				ls_button_name = lower(dwo.name)
				if left(ls_button_name,2)<>'b_' then return 0
	
				ls_enabled = dwo.Enabled 
				IF UPPER(ls_enabled) = 'NO' or UPPER(ls_enabled)  = '0'  THEN RETURN 0
				*/
			case  'b_select'  
	
				//if (gnv_app.ib_admin_role   or gnv_app.ib_operator_role) then
				int		li_entity_type_id 
				li_entity_type_id = this.GetItemNumber(row, "entity_type_id")
				
				inv_parmlinkage.of_setselectwindow( "w_select_entity", "w" )
				inv_parmlinkage.of_setparmvalue("return_external_id",-1)
				inv_parmlinkage.of_setparmvalue("return_entity_type_id", li_entity_type_id)
				
				//if ls_com_type = 'A' then
				//	inv_parmlinkage.of_setparmvalue("return_entity_type_id", 1)
				//elseif ls_com_type = 'B' then
				//	inv_parmlinkage.of_setparmvalue("return_entity_type_id", 2)
				//else
				//	inv_parmlinkage.of_setparmvalue("return_entity_type_id", 3)
				//end if
				inv_parmlinkage.of_setparmvalue("company_id", this.GEtItemDecimal(1, "filial_id"))
				inv_parmlinkage.of_setparmvalue("return_type","middleman")
				inv_parmlinkage.of_openselectwindow()

				IF inv_parmlinkage.of_getparmvalue("return_entity_id",la_entity_id) = 1 THEN
					ldec_entity_id = dec(la_entity_id)
					ldec_entity_id = nvl(ldec_entity_id, -1)
					//if nvl(ldec_entity_id, -1) = -1 then return
					this.SetItem(row, "entity_id",  ldec_entity_id)
				
					//19.11.2014, $$HEX9$$12043e0440043e043d0438043d0420001004$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$., $$HEX21$$34043e044004300431043e0442043a043004200032042000400430043c043a0430044504200022041f04$$ENDHEX$$. $$HEX23$$12043e04370432044004300442042000420438043f04300420003f043e0441044004350434043d0438043a043004$$ENDHEX$$.
					inv_parmlinkage.of_getparmvalue("return_entity_type_id", la_value)
					ll_subj_id = long(la_value)
					if li_entity_type_id <> ll_subj_id then
						this.SetItem(row, "entity_type_id",  ll_subj_id)
					end if
						
					//if li_et = 1 then
					//	this.SetItem(row, "com_type",'A')
					//elseif	 li_et = 2 then
					//	this.SetItem(row, "com_type",'B')				
					//elseif	 li_et = 3 then
					//	this.SetItem(row, "com_type",'S')				
					//else
					//	this.SetItem(row, "com_type",'%')
					//end if 
					
				END IF
				//IF inv_parmlinkage.of_getparmvalue("return_entity_name",la_mid_id) = 1 THEN
				//	this.SetItem(row, "mid_name", string(la_mid_id))
				//END IF
		end choose
	case else
		
end choose
end event

event scrollvertical;call super::scrollvertical;	return 1
end event

event itemchanged;// ************************************************
//Modified: 	02.08.2021	by: Gronskiy
//     What: 	SYBASE-8382 $$HEX41$$180437043c0435043d0435043d04380435042000440443043d043a04460438043e043d0430043b04300420003f043e04340431043e044004300420003f043e0434043f043804410430043d0442043e043204$$ENDHEX$$
// ************************************************
//Modified: 	14.10.2024 $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 
//     What:		SYBASE-14991  $$HEX18$$3a043e043d04420440043e043b044c04200037043d043004470435043d04380439042000$$ENDHEX$$GUID $$HEX41$$380420003404400443043304380445042000400435043a04320438043704380442043e04320420003204200041043f044004300432043e0447043d0438043a0430044504200014043804300434043e043a04$$ENDHEX$$
// ************************************************
//Overraide
long ll_find, ll_count, ll_row, ll_cnt
string ls_find, ls_our_subj_list
decimal{0} ldec_null, ldec_entity_id, ldec_id
long ll_basis_type_id
DatawindowChild ldwc, ldwc_dover
datetime ldt_null
int li_next_id
string	ls_dbo_name
int li_res = 0
datawindowchild ldw_ag
dwitemstatus lo_sts
datetime ldt_product_df, ldt_product_de, ldt_val

if nvl(data,'') <> nvl(string (dwo.Primary[row]),'') then
ib_need_save = true
end if
choose case lower(this.dataobject)
	case 'd_ref_act_template_free'
		choose case lower(dwo.name)
			case 'act_type'
				if data ='1' and nvl(data,'') <> nvl(string (dwo.Primary[row]),'') then
					SetNull(ldec_null)
					this.object.basis_type_id[row] =ldec_null
				end if
					
			case else
				
				
		end choose
	case 'd_ag_report_sign_free'
		choose case lower(dwo.name)
			case 'position', 'district_id'
				//$$HEX1$$2404$$ENDHEX$$-$$HEX17$$4f0420003d0435042000380441043f043e043b044c04370443043504420441044f04$$ENDHEX$$. 
				//$$HEX72$$14043b044f04200041044004300432043d0435043d0438044f04200037043d043004470435043d043804390420003204200041043f044004300432043e0447043d0438043a0435042000380420003a043004400442043e0447043a04350420003f043e0441044004350434043d0438043a043004200034043e0431043004320438043b0420003f043e043b044f042000$$ENDHEX$$position_compare,  district_compare $$HEX2$$32042000$$ENDHEX$$d_ag_report_sign_free
				//li_res = uf_compare_with_ref(dwo.name, this, row) //SYBASE-8382
			case 'id_dover'	
				this.GetChild('id_dover' , ldwc)
				ll_find = ldwc.find('id='+data, 1 , ldwc.rowcount())
				if ll_find > 0 then
					this.object.fix_poln[row] =ldwc.getitemdecimal( ll_find, 'fix_poln') 
					this.object.id_state[row] =ldwc.getitemdecimal( ll_find, 'id_state') 
					this.object.date_from[row] =ldwc.getitemdatetime( ll_find, 'date_from') 
					this.object.date_to[row] =ldwc.getitemdatetime( ll_find, 'date_to') 
					this.object.date_cancel[row] =ldwc.getitemdatetime( ll_find, 'date_cancel') 
				end if	
			case 'basis_type_id'	
				ldec_entity_id = nvl(this.object.entity_id[row],-1)
				ll_basis_type_id = long(nvl(data,'-1'))
				this.getchild( 'id_dover', ldwc_dover)
				ldwc_dover.settransobject( sqlca)
				ldwc_dover.retrieve(ldec_entity_id, ll_basis_type_id )
				
				SetNull(ldt_null)
				SetNull(ldec_null)
				
				ls_find	=	'date_from  <= datetime(today()) and date_to >=  datetime(today())'
				
				ll_find = ldwc_dover.find(ls_find, 1 , ldwc.rowcount())
			
				if ll_find > 0 then
					this.object.id_dover[row]=ldwc_dover.getitemdecimal( ll_find, 'id') 
					this.object.fix_poln[row] =ldwc_dover.getitemdecimal( ll_find, 'fix_poln') 
					this.object.id_state[row] =ldwc_dover.getitemdecimal( ll_find, 'id_state') 
					this.object.date_from[row] =ldwc_dover.getitemdatetime( ll_find, 'date_from') 
					this.object.date_to[row] =ldwc_dover.getitemdatetime( ll_find, 'date_to') 
					this.object.date_cancel[row] =ldwc_dover.getitemdatetime( ll_find, 'date_cancel') 
				else
					this.object.fix_poln[row] =0
					this.object.id_dover[row]=ldec_null
					this.object.id_state[row]=ldec_null
					this.object.date_from[row]	=	ldt_null
					this.object.date_to[row]	=	ldt_null
					this.object.date_cancel[row]=ldt_null
				end if
				
				
			case else
				
	     end choose
		
	// SYBASE-3330 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$, 18.04.2016 	 "$$HEX73$$21043f044004300432043e0447043d0438043a042000370430043a0440044b0442044b04450420003f043504400438043e0434043e043204200034043b044f04200031043b043e043a04380440043e0432043a043804200032044b043f043b043004420420001a04120420003f043e042000380441043a043e0432043e04390420003404300432043d043e04410442043804$$ENDHEX$$"
	case 'd_ref_ais_cat_closed_period_card'
		IF lower(dwo.name) = 'our_subj_id' THEN
			if long(nvl(data,'0')) <>-2  and nvl(this.object.our_subj_id[row],0)=-2 then
				this.getchild( 'our_subj_id', ldwc)
				ls_find = 'subj_id = -2'
				ll_find = ldwc.find( ls_find, 1, ldwc.rowcount( ) )
				if ll_find > 0 then
					 ldwc.Setfilter('subj_id <> -2')
					 ldwc.Filter()
//					 ldwc.Sort()
//						ldwc.deleterow( ll_find)
					 if data<>'-1' then  
						ls_our_subj_list = trim(data) 
					else 
						ls_our_subj_list = ''
						ll_count = ldwc.rowcount( )
						for ll_row = 1 to ll_count
							ldec_id = nvl(ldwc.getitemdecimal(ll_row, 'subj_id' ),0)
							//if ldec_id > 0 then
							ls_our_subj_list +=string(ldec_id)
							if ll_row<>ll_count then ls_our_subj_list +=','
						next	
					end if	
				
				end if	
			else 
				ls_our_subj_list =data
			end if
			
			this.setitem(row, "our_subj_list", ls_our_subj_list)
			this.object.t_filial_info.text = uf_get_company_list( ls_our_subj_list, ldwc)
		 
		END IF
		//SYBASE-3919 $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 08.02.2017 
		//$$HEX33$$1d0430044104420440043e0439043a0430042000430441043b04430433042000140412041e04230420003f043e0420003f0440043e04340443043a04420430043c04$$ENDHEX$$
	case 'd_ref_act_setup_dvou_free'
		choose case lower(dwo.name)
			case 'service_id'	
				this.GetChild('service_id' , ldwc)
				ll_find = ldwc.find('id='+data, 1 , ldwc.rowcount())
				if ll_find > 0 then
					this.object.service_order[row] =ldwc.getitemdecimal( ll_find, 'default_order') 
				end if	
			case else
				
	     end choose		
	//SYBASE-5333 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 14.02.2019 $$HEX17$$21043f044004300432043e0447043d0438043a0420001a041f0420001e0421042104$$ENDHEX$$
	case 'd_reception_area_oss_list_ref_free'
		//$$HEX18$$150441043b043804200031044b043b043e042000320432043504340435043d043e042000$$ENDHEX$$($$HEX8$$380437043c0435043d0435043d043e04$$ENDHEX$$) $$HEX50$$3d04300438043c0435043d043e04320430043d043804350420003a0430043d0430043b04300420003f0440043e04340430043604200034043b044f04200021043f044004300432043e0447043d0438043a04300420001a041f0420001e04210421042000$$ENDHEX$$
		//$$HEX39$$3f043504400435044704380442044b043204300435043c04200041043f04380441043e043a04200032043e0437043c043e0436043d044b044504200037043d043004470435043d04380439042000$$ENDHEX$$recep_id $$HEX29$$38043704200041043f044004300432043e0447043d0438043a04300420001a0430043d0430043b043e04320420003f0440043e04340430043604$$ENDHEX$$.
		//$$HEX16$$2d0442043e0420003104430434044304420420004104420440043e043a043804$$ENDHEX$$, $$HEX46$$3d04300438043c0435043d043e04320430043d043804350420001a041f042000320420003a043e0442043e0440044b044504200041043e0432043f04300434043004350442042000410420003f043504400432044b043c0438042000$$ENDHEX$$8 $$HEX29$$410438043c0432043e043b0430043c04380420003d04300438043c0435043d043e04320430043d0438044f0420001a041f0420001e0421042104$$ENDHEX$$.
		if lower(dwo.name) = 'reception_area_name' then	
				this.GetChild('recep_id' , ldwc)
				ldwc.settransobject( sqlca)
				ldwc.retrieve( data )
		end if
		if lower(dwo.name) = 'recep_id' then	
				//$$HEX33$$150441043b043804200031044b043b043e042000380437043c0435043d0435043d043e04200037043d043004470435043d043804350420003f043e043b044f042000$$ENDHEX$$recep_id, $$HEX24$$3f0440043e0432043504400438043c0420003d0430043b0438044704380435042000420430043a043e0433043e042000$$ENDHEX$$ID $$HEX28$$3204200041043f044004300432043e0447043d0438043a04350420001a0430043d0430043b043e04320420003f0440043e04340430043604$$ENDHEX$$.
				ll_find = long(data)
				
				select ra.recep_id
				into :ll_row
				FROM mis.dbo.reception_area ra
				WHERE ra.recep_id = :ll_find
				using sqlca;
				if sqlca.sqlcode = 100 or ll_row = 0 then
					MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!","ID $$HEX7$$3a0430043d0430043b0430042000$$ENDHEX$$" + data + " $$HEX41$$3e044204410443044204410442043204430435044204200032042000200041043f044004300432043e0447043d0438043a04350420001a0430043d0430043b043e04320420003f0440043e04340430043604$$ENDHEX$$.", StopSign! )
					return 1
				end if
		end if
	//SYBASE-5777 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 30.10.2019 $$HEX16$$2804300431043b043e043d044b0420001004140420003f043e04200024041704$$ENDHEX$$-54
	case 'd_ref_agreement_template_free'
		if lower(dwo.name) = 'recep_id' then	
			//$$HEX20$$150441043b043804200032044b043104400430043b0438042000420438043f0420001a041a042204$$ENDHEX$$, $$HEX22$$3f043e043404410442043004320438043c04200038043d04440443042000320420003f043e043b0435042000$$ENDHEX$$recep_name
			this.GetChild('recep_id' , ldwc)
			ll_find = ldwc.find('id='+data, 1 , ldwc.rowcount())
			if ll_find > 0 then 
				this.object.recep_name[row] = ldwc.GetItemString(ll_find, 'info') 
			end if
		end if
	case 'd_ref_reestr_sent_address_card'
		if lower(dwo.name) = 'reestr_type_id' and ib_new then	
			//$$HEX15$$1f043e04410442043004320438043c0420003d043e0432044b0439042000$$ENDHEX$$ID
			SELECT max(rsa.id) 
			INTO :li_next_id
			FROM dbo.ref_reestr_sent_address rsa
			USING SQLCA;
			li_next_id = nvl(li_next_id, 0) + 1
			this.setitem( il_new_row, "id", li_next_id)
			this.setitem( il_new_row, "used", 1)
		end if
	case 'd_err_oss_sent_address_card'
		if lower(dwo.name) = 'reestr_type_id' and ib_new then	
			//$$HEX15$$1f043e04410442043004320438043c0420003d043e0432044b0439042000$$ENDHEX$$ID
			SELECT max(rsa.id) 
			INTO :li_next_id
			FROM dbo.ref_reestr_sent_address rsa
			USING SQLCA;
			li_next_id = nvl(li_next_id, 0) + 1
			this.setitem( il_new_row, "id", li_next_id)
			this.setitem( il_new_row, "used", 1)
		end if
	case 'd_ref_importers_car_brand_model_card'	
		/*
		If dwo.name = 'car_brand_id' Then
			this.GetChild('car_brand_id' , ldwc)
			ll_find = ldwc.find('car_brand_id='+data, 1 , ldwc.rowcount())
			If ll_find > 0 then 
				this.object.car_brand[row] = ldwc.GetItemString(ll_find, 'car_brand') 
				this.object.car_brand.Protect='1'
			Else
				this.object.car_brand.Protect='0'
			End if
		End If
		*/
	//SYBASE-7754 $$HEX11$$2004300437044004300431043e0442043a0430042000$$ENDHEX$$-$$HEX61$$1d0430044104420440043e04350447043d0430044f0420004204300431043b043804460430042000380420003b043e04330438043a04300420003e043f0440043504340435043b0435043d0438044f042000410440043e043a043e04320420003f043504400435044704380441043b0435043d0438044f042000$$ENDHEX$$04.05.2021 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 
	case 'd_ref_ais_basis_td_param_free'
		ls_dbo_name = lower(dwo.name)
		choose case ls_dbo_name
			case 'ds_137', 'ds_139', 'ds_140'
				ll_row = long(row)
				if data = "1" then		//$$HEX20$$150441043b04380420003f044204380447043a043004200041044204300432043804420441044f04$$ENDHEX$$, $$HEX14$$3d04300434043e0420003f0440043e04320435044004380442044c04$$ENDHEX$$, $$HEX32$$470442043e0420003504410442044c0420001e04140418041d0420003e0442043c043504470435043d043d044b043904200034043e0433043e0432043e044004$$ENDHEX$$. 
					ll_count = 0
					if ls_dbo_name <> 'ds_137' then ll_count = ll_count + nvl(this.GetItemNumber(ll_row, 'ds_137'), 0)
					if ls_dbo_name <> 'ds_139' then ll_count = ll_count + nvl(this.GetItemNumber(ll_row, 'ds_139'), 0)
					if ls_dbo_name <> 'ds_140' then ll_count = ll_count + nvl(this.GetItemNumber(ll_row, 'ds_140'), 0)
					if ll_count > 0 then 
						MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!","$$HEX36$$1c043e04360435044204200031044b0442044c04200032044b043104400430043d04200042043e043b044c043a043e0420003e04340438043d042000420438043f04200014042104$$ENDHEX$$710-$$HEX1$$1f04$$ENDHEX$$.", StopSign!)
						return 2	//1 Reject the data value and do not allow focus to change 
					end if
					/*
					ll_find = nvl(this.GetItemNumber(ll_row, 'ds_137', Primary!, True), 0)		//$$HEX39$$2d044204300420004804420443043a04300420003c043e0436043504420420003f0440043e04470438044204300442044c0420003e0440043804330438043d0430043b044c043d043e0435042000$$ENDHEX$$($$HEX9$$3d043004470430043b044c043d043e043504$$ENDHEX$$) $$HEX13$$37043d043004470435043d043804350420003f043e043b044f04$$ENDHEX$$
					//ll_find = nvl(this.GetItemNumber(ll_row, 'ds_137', Primary!, False), 0)		//$$HEX56$$2d044204300420004804420443043a043004200037043404350441044c0420003d04350420003c043e0436043504420420003f0440043e04470438044204300442044c042000420435043a044304490435043504200037043d043004470435043d043804350420003f043e043b044f04$$ENDHEX$$
					//ll_count = this.object.ds_137[ll_row]		//$$HEX18$$2d0442043004200042043e043604350420003d0435042000470438044204300435044204$$ENDHEX$$.
					//ls_find = this.GetText()		//$$HEX28$$220430043a04200037043d043004470435043d043804350420003f0440043e04470438044204300442044c0420003c043e0436043d043e04$$ENDHEX$$, $$HEX20$$3d043e04200041043c044b0441043b0430042000320420004d0442043e043c0420003d0435044204$$ENDHEX$$, $$HEX26$$3e043d043e04200043043604350420003504410442044c042000320420003f043504400435043c0435043d043d043e0439042000$$ENDHEX$$data ($$HEX23$$42043e043b044c043a043e0420004d0442043e0420003204410435043304340430042000420435043a0441044204$$ENDHEX$$, $$HEX44$$350433043e0420003d04300434043e04200041043a043e043d043204350440044204380440043e043204300442044c042000320420003d04430436043d044b0439042000420438043f042000340430043d043d044b044504$$ENDHEX$$).
					
					//$$HEX55$$1d0430042000320441044f043a0438043904200041043b04430447043004390420004104470438044204300435043c04200041043a043e043b044c043a043e04200034043e0433043e0432043e0440043e043204200043043604350420003e0442043c043504470435043d043e04$$ENDHEX$$.
					ll_count = nvl(this.GetItemNumber(ll_row, 'ag_49'), 0)  + nvl(this.GetItemNumber(ll_row, 'ag_51'), 0) + nvl(this.GetItemNumber(ll_row, 'ag_53'), 0) + nvl(this.GetItemNumber(ll_row, 'ag_110'), 0)
					//ll_count = this.object.ag_49[ll_row]  + this.object.ag_51[ll_row] + this.object.ag_53[ll_row] + this.object.ag_110[ll_row]
					if ll_count <> 1 then 
						MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!","$$HEX22$$1f04400435043604340435042000470435043c04200032044b0431044004300442044c042000140421042000$$ENDHEX$$710-$$HEX62$$1f0420003d04300434043e0420003e0431044f0437043004420435043b044c043d043e04200043043a0430043704300442044c04200042043e043b044c043a043e0420003e04340438043d042000420438043f04200034043e0433043e0432043e044004300420003f043e0441044004350434043d0438043a043004$$ENDHEX$$.", StopSign!)
						return 2	//2 Reject the data value but allow the focus to change	
						//1 Reject the data value and do not allow focus to change - $$HEX38$$32044104350433043404300420003f043e043a04300437044b043204300435044204200041043e043e043104490435043d043804350420003e04310420003e044804380431043a0435042000$$ENDHEX$$- Validation test error.
					end if
					*/
				end if
			
			case 'ag_49', 'ag_51', 'ag_53', 'ag_110'
				ll_row = long(row)
				//numeric dwcontrol.GetItemNumber ( long row, string column {, DWBuffer dwbuffer, boolean originalvalue } )
				//Primary!  //originalvalue (optional) 
				//A boolean indicating whether you want the original or current values for row and column: 
				//True $$HEX2$$13202000$$ENDHEX$$Return the original values (the values initially retrieved from the database).
				//False $$HEX2$$13202000$$ENDHEX$$(Default) Return the current values.
				//If you specify dwbuffer, you must also specify originalvalue.
				if data = "1" then		//$$HEX43$$150441043b04380420003f044204380447043a043004200041044204300432043804420441044f0420003d04300420003b044e0431043e043c0420003804370420004d0442043804450420003f043e043b0435043904$$ENDHEX$$, $$HEX14$$3d04300434043e0420003f0440043e04320435044004380442044c04$$ENDHEX$$, $$HEX44$$470442043e0420003f043e043b04430447043804420441044f04200042043e043b044c043a043e0420001e04140418041d0420003e0442043c043504470435043d043d044b043904200034043e0433043e0432043e044004$$ENDHEX$$. 
					ll_count = 0
					if ls_dbo_name <> 'ag_49' then ll_count = ll_count + nvl(this.GetItemNumber(ll_row, 'ag_49'), 0)
					if ls_dbo_name <> 'ag_51' then ll_count = ll_count + nvl(this.GetItemNumber(ll_row, 'ag_51'), 0)
					if ls_dbo_name <> 'ag_53' then ll_count = ll_count + nvl(this.GetItemNumber(ll_row, 'ag_53'), 0)
					if ls_dbo_name <> 'ag_110' then ll_count = ll_count + nvl(this.GetItemNumber(ll_row, 'ag_110'), 0)
					if ll_count > 0 then 
						MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!","$$HEX61$$1c043e04360435044204200031044b0442044c0420003e0431044f0437043004420435043b044c043d043e04200032044b043104400430043d0420003e04340438043d0420003804200042043e043b044c043a043e0420003e04340438043d042000420438043f04200034043e0433043e0432043e0440043004$$ENDHEX$$.", StopSign!)
						return 2	//1 Reject the data value and do not allow focus to change 
					end if
				end if
			
		end choose
	// SYBASE-12524 $$HEX8$$25043e0445043b043e04320420001004$$ENDHEX$$. 27.07.2023
	case 'd_ref_ais_entity_e_service_free'	
		If dwo.name = 'ag_id' Then
			if this.GetChild('ag_id' , ldw_ag) = 1 then
				ll_find = ldw_ag.find('ag_id='+data, 1 , ldw_ag.rowcount())
				if ll_find > 0 then
					this.object.number[row] =ldw_ag.getitemstring( ll_find, 'number') 
					this.object.basis_type_id[row] =ldw_ag.getitemdecimal( ll_find, 'basis_type_id') 
				end if	
			end if
		end if
	// SYBASE-12549 $$HEX8$$25043e0445043b043e04320420001004$$ENDHEX$$. 09.08.2023
	case 'd_ref_ais_entity_e_service_nt_free'	
		If dwo.name = 'ag_id' Then
			if this.GetChild('ag_id' , ldw_ag) = 1 then
				ll_find = ldw_ag.find('ag_id='+data, 1 , ldw_ag.rowcount())
				if ll_find > 0 then
					this.object.number[row] =ldw_ag.getitemstring( ll_find, 'number') 
					this.object.basis_type_id[row] =ldw_ag.getitemdecimal( ll_find, 'basis_type_id') 
				end if	
			end if
		end if
	//SUPRT-7857 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX31$$1f0440043804200040043504340430043a044204380440043e04320430043d0438043804200041043f044004300432043e0447043d0438043a0430042000$$ENDHEX$$"$$HEX18$$210442044004300445043e0432044b04350420003f0440043e04340443043a0442044b04$$ENDHEX$$" $$HEX20$$3f043e04320442043e04400438043b04300441044c04200041043804420443043004460438044f04$$ENDHEX$$:
	//$$HEX23$$1f044004380420004304340430043b0435043d043804380420003f043004400430043c0435044204400430042000$$ENDHEX$$guid $$HEX31$$3804200041043e044504400430043d0435043d0438043804200041043f044004300432043e0447043d0438043a0430042000320420003f043e043b043504$$ENDHEX$$, $$HEX45$$330434043504200031044b043b042000330443043804340420003f043e043f043004340430043504420420003d04350432043804340438043c044b0439042000410438043c0432043e043b0420003f0440043e04310435043b04$$ENDHEX$$, $$HEX14$$3004200034043e043b04360435043d04200031044b0442044c042000$$ENDHEX$$NULL.
	//GUID - Globally Unique Identifier $$HEX6$$24043e0440043c0430044204$$ENDHEX$$: 8$$HEX8$$410438043c0432043e043b043e043204$$ENDHEX$$-4$$HEX7$$410438043c0432043e043b043004$$ENDHEX$$-4$$HEX7$$410438043c0432043e043b043004$$ENDHEX$$-4$$HEX7$$410438043c0432043e043b043004$$ENDHEX$$-12$$HEX8$$410438043c0432043e043b043e043204$$ENDHEX$$
	case 'd_ais_cat_product_card'	
		choose case dwo.name
			case 'guid_b2b'
				//$$HEX5$$1f043e043b0435042000$$ENDHEX$$'guid_b2b' $$HEX17$$34043e043b0436043d043e04200041043e043404350440043604300442044c042000$$ENDHEX$$36 $$HEX8$$410438043c0432043e043b043e043204$$ENDHEX$$. $$HEX11$$150441043b04380420003c0435043d044c0448043504$$ENDHEX$$, $$HEX17$$42043e04200038043d044404300420003e04310420003e044804380431043a043504$$ENDHEX$$, $$HEX19$$350441043b043804200042043e043b044c043a043e0420003f0440043e04310435043b044b04$$ENDHEX$$, $$HEX25$$42043e04200037043d043004470435043d0438043504200034043e043b0436043d043e04200041044204300442044c042000$$ENDHEX$$NULL
				if len (data) = 0 then
					setnull (data)
				end if
				if len (data) > 0 and len (data) <> 36 then
					MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!","$$HEX5$$1f043e043b0435042000$$ENDHEX$$GUID $$HEX45$$14043e043b0436043d043e04200031044b0442044c0420003f044304410442044b043c04200038043b04380420003e0431044f0437043004420435043b044c043d043e04200041043e043404350440043604300442044c042000$$ENDHEX$$36 $$HEX8$$410438043c0432043e043b043e043204$$ENDHEX$$.", StopSign!)
					return 2	//1 Reject the data value and do not allow focus to change 
				end if
			
			case else
				/*statementblock*/
		end choose

	// SYBASE-14991  $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 14.10.2024 $$HEX18$$3a043e043d04420440043e043b044c04200037043d043004470435043d04380439042000$$ENDHEX$$GUID $$HEX41$$380420003404400443043304380445042000400435043a04320438043704380442043e04320420003204200041043f044004300432043e0447043d0438043a0430044504200014043804300434043e043a04$$ENDHEX$$
	case 'd_ais_diadoc_setup_card', 'd_ais_diadoc_agent_card'
		If lower(dwo.name) = 'box_id' Then
			if len (trim(data)) = 0 then
				MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!","$$HEX5$$1f043e043b0435042000$$ENDHEX$$BOX_ID $$HEX26$$3e0431044f0437043004420435043b044c043d043e04200034043b044f042000370430043f043e043b043d0435043d0438044f04$$ENDHEX$$", StopSign!)
				return 1	// Reject the data value and do not allow focus to change 
			elseif len (trim(data)) > 0 and len (trim(data)) <> 32 then
				MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!","$$HEX5$$1f043e043b0435042000$$ENDHEX$$BOX_ID $$HEX29$$34043e043b0436043d043e0420003e0431044f0437043004420435043b044c043d043e04200041043e043404350440043604300442044c042000$$ENDHEX$$32 $$HEX7$$410438043c0432043e043b043004$$ENDHEX$$", StopSign!)
				return 1	// Reject the data value and do not allow focus to change 
			end if
			
		ElseIf lower(dwo.name) = 'dep_id' Then
			if len (trim(data)) = 0 then
				if MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!","$$HEX5$$1f043e043b0435042000$$ENDHEX$$DEP_ID $$HEX12$$3d0435042000370430043f043e043b043d0435043d043e04$$ENDHEX$$" &
					+"~r~n~r~n$$HEX44$$1f0440043e0434043e043b043604380442044c042000370430043f043e043b043d0435043d043804350420003e04410442043004320448043804450441044f042000400435043a04320438043704380442043e0432042000$$ENDHEX$$?", Exclamation!,YesNo!, 2) = 2 then &
						return 1	// Reject the data value and do not allow focus to change 
			elseif len (trim(data)) > 0 and len (trim(data)) <> 32 then
				MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!","$$HEX5$$1f043e043b0435042000$$ENDHEX$$DEP_ID $$HEX29$$34043e043b0436043d043e0420003e0431044f0437043004420435043b044c043d043e04200041043e043404350440043604300442044c042000$$ENDHEX$$32 $$HEX7$$410438043c0432043e043b043004$$ENDHEX$$", StopSign!)
				return 1	// Reject the data value and do not allow focus to change 
			end if
			
		ElseIf lower(dwo.name) = 'box_name' Then
			if len (trim(data)) = 0 then
				MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!","$$HEX5$$1f043e043b0435042000$$ENDHEX$$BOX_NAME $$HEX26$$3e0431044f0437043004420435043b044c043d043e04200034043b044f042000370430043f043e043b043d0435043d0438044f04$$ENDHEX$$", StopSign!)
				return 1	// Reject the data value and do not allow focus to change 
			end if
			
		ElseIf lower(dwo.name) = 'entity_name' Then
			if len (trim(data)) = 0 then
				MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!",'$$HEX5$$1f043e043b0435042000$$ENDHEX$$"$$HEX12$$1d04300438043c0435043d043e04320430043d0438043504$$ENDHEX$$" $$HEX26$$3e0431044f0437043004420435043b044c043d043e04200034043b044f042000370430043f043e043b043d0435043d0438044f04$$ENDHEX$$', StopSign!)
				return 1	// Reject the data value and do not allow focus to change 
			end if
			
		ElseIf lower(dwo.name) = 'inn' Then
			if len (trim(data)) = 0 then
				if MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!","$$HEX21$$1f043e043b043504200018041d041d0420003d0435042000370430043f043e043b043d0435043d043e04$$ENDHEX$$" &
					+"~r~n~r~n$$HEX44$$1f0440043e0434043e043b043604380442044c042000370430043f043e043b043d0435043d043804350420003e04410442043004320448043804450441044f042000400435043a04320438043704380442043e0432042000$$ENDHEX$$?", Exclamation!,YesNo!, 2) = 2 then &
						return 1	// Reject the data value and do not allow focus to change 
			elseif len (data) > 0 and len (data) <> 10 and len (data) <> 12 then
				MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!","$$HEX38$$1f043e043b043504200018041d041d04200034043e043b0436043d043e0420003e0431044f0437043004420435043b044c043d043e04200041043e043404350440043604300442044c042000$$ENDHEX$$10 $$HEX4$$38043b0438042000$$ENDHEX$$12 $$HEX7$$410438043c0432043e043b043004$$ENDHEX$$", StopSign!)
				return 1	// Reject the data value and do not allow focus to change 
			end if
			
		ElseIf lower(dwo.name) = 'status' Then
			iF Long(trim(data)) = 0 tHEN // $$HEX15$$1d04350410043a044204380432043d044b04390420004f04490438043a04$$ENDHEX$$
				if this.object.active[this.getrow()] <>0 then &
					this.object.active[this.getrow()] = 0	// $$HEX14$$41043d0438043c04300435043c0420003c04350442043a0443042000$$ENDHEX$$"$$HEX7$$420435043a044304490438043904$$ENDHEX$$"
			eND iF
			
		ElseIf lower(dwo.name) = 'subj_id' Then
decimal ld_subj
string ls_name, ls_inn

			ll_count = 0 

			if IsNumber(data) then 
				ld_subj = Dec(data)
				
				SELECT COUNT(*), b.entity_name, COALESCE(b.entity_inn,'') INTO :ll_count, :ls_name, :ls_inn 
				FROM dbo.ais_entity a 
				JOIN dbo.ais_entity_data b on b.entity_id = a.entity_id and b.date_to is null 
				WHERE a.subj_id = :ld_subj 
				GROUP BY b.entity_name, b.entity_inn 
				USING SQLCA;

				if SQLCA.SQLCode = 100 then
					if MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!","$$HEX21$$1d04350420003d0430043904340435043d0420003a043e043d04420440043004330435043d0442042000$$ENDHEX$$CB_ID " + data &
						+ '~r~n~r~n$$HEX15$$1f043e04320442043e044004380442044c042000320432043e0434042000$$ENDHEX$$CB_ID', Exclamation!, YesNo!, 1 ) = 1 then &
							return 1	// Reject the data value and do not allow focus to change 
						
				elseif SQLCA.SQLCode <>0 then
					MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!","$$HEX21$$1d04350420003d0430043904340435043d0420003a043e043d04420440043004330435043d0442042000$$ENDHEX$$CB_ID " + data &
						+ '~r~n~r~n' + SQLCA.SQLErrText, StopSign!)
					return 1	// Reject the data value and do not allow focus to change 

				elseif	SQLCA.SQLCode = 0 then
					This.Object.entity_name[row] = ls_name
					This.Object.inn[row] = ls_inn
					
					//lo_sts = this.GetITemStatus(row,0,Primary!)
					//if lo_sts = New! or lo_sts = NewModified! then // $$HEX12$$3d043e04320430044f042000370430043f04380441044c04$$ENDHEX$$, $$HEX37$$3c043e0436043d043e0420003f0440043e04320435044004380442044c042000420435043a044304490438043904200030043a044204380432043d044b04390420004f04490438043a04$$ENDHEX$$
						SELECT count(*) as cnt INTO :ll_cnt
						FROM dbo.ais_diadoc_agent ct2  
						WHERE ct2.subj_id = :ld_subj and ct2.active = 1 and ct2.status = 1
						GROUP BY ct2.subj_id
						USING SQLCA;
						
						if SQLCA.SQLCode = 0 then
							if ll_cnt > 0 and this.Object.active[row] = 1 then 
								if MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!","$$HEX48$$10043a044204380432043d044b0439042000420435043a04430449043804390420004f04490438043a042000430436043504200043043a043004370430043d04200034043b044f0420003a043e043d04420440043004330435043d0442043004$$ENDHEX$$." &
									+"~r~n~r~n$$HEX30$$170430043c0435043d04380442044c042000420435043a044304490438043904200030043a044204380432043d044b04390420004f04490438043a04$$ENDHEX$$~r~n$$HEX23$$3d04300420003d043e0432044b0439042000400435043304380441044204400438044004430435043c044b043904$$ENDHEX$$", Question!, YesNo!, 2) = 2 then &
										this.Object.active[row] = 0
							end if	// ll_cnt > 0 and ...
						end if	// SQLCA.SQLCode = 0 
					//end if	// lo_sts = New! or lo_sts = NewModified! 
				end if
				
				This.Object.count_entity[row] = NVL(ll_count,0)

			elseif Len(trim(data)) = 0 then
				MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!","$$HEX5$$1f043e043b0435042000$$ENDHEX$$CB_ID $$HEX26$$3e0431044f0437043004420435043b044c043d043e04200034043b044f042000370430043f043e043b043d0435043d0438044f04$$ENDHEX$$", StopSign!)
				return 1	// Reject the data value and do not allow focus to change 

			else 
				MessageBox ("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$!","$$HEX22$$1d04350434043e043f0443044104420438043c043e043504200037043d043004470435043d04380435042000$$ENDHEX$$CB_ID " + data, StopSign!)
				return 1	// Reject the data value and do not allow focus to change 
			end if
		End If

	case 'd_reception_area_commission_ref_edit'
		If lower(dwo.name) = 'recep_id' Then
			if Len(trim(data)) <> 0 then
				if this.GetChild('recep_id' , ldw_ag) = 1 then
					ll_find = ldw_ag.find('recep_id='+data, 1 , ldw_ag.rowcount())
					if ll_find > 0 then
						this.object.recep_name[ row ] = ldw_ag.getitemstring( ll_find, 'recep_name') 
						this.setitemstatus( row,  'recep_name',Primary!, NotModified!)
					end if	
				end if
			End if
			
		End if
	
	case else
	
end choose

	return 0

end event

event rowfocuschanged;call super::rowfocuschanged;decimal{0} 	ldec_entity_id, ldec_our_subj_id
long			ll_basis_type_id
int 			li_res
boolean lb_autocommit
DataWindowChild ldwc, ldwc_addr, ldwc_bank, ldw_ag

if currentrow < 1 then return

choose case lower(this.dataobject)
	case 'd_ag_report_sign_free'
		ldec_entity_id = nvl(this.object.entity_id[currentrow],-1)
		ll_basis_type_id = nvl(this.object.basis_type_id[currentrow],-1)
			this.getchild( 'id_dover', ldwc)
			ldwc.settransobject( sqlca)
			ldwc.retrieve(ldec_entity_id, ll_basis_type_id )
	// SYBASE-12524 $$HEX8$$25043e0445043b043e04320420001004$$ENDHEX$$. 27.07.2023
	case 'd_ref_ais_entity_e_service_free'
			if dw_card.GEtChild("ag_id", ldw_ag) = 1 then
				ldec_entity_id = nvl(this.object.entity_id[currentrow],-1)
				ldw_ag.SetTransObject(sqlca)
				ldw_ag.Retrieve(ldec_entity_id)
				ldw_ag.setfilter( "macrotype > 0 and basis_type_id in (49, 51, 98, 110, 149, 151)")
				ldw_ag.filter( )
			end if			
	// SYBASE-12549 $$HEX8$$25043e0445043b043e04320420001004$$ENDHEX$$. 09.08.2023
	case 'd_ref_ais_entity_e_service_nt_free'
			if dw_card.GEtChild("ag_id", ldw_ag) = 1 then
				ldec_entity_id = nvl(this.object.entity_id[currentrow],-1)
				ldw_ag.SetTransObject(sqlca)
				ldw_ag.Retrieve(ldec_entity_id)
				ldw_ag.setfilter( "macrotype > 0 and basis_type_id in (49, 51, 98, 110, 149, 151)")
				ldw_ag.filter( )
			end if			
	// SYBASE-3330 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$, 18.04.2016 	 "$$HEX73$$21043f044004300432043e0447043d0438043a042000370430043a0440044b0442044b04450420003f043504400438043e0434043e043204200034043b044f04200031043b043e043a04380440043e0432043a043804200032044b043f043b043004420420001a04120420003f043e042000380441043a043e0432043e04390420003404300432043d043e04410442043804$$ENDHEX$$"
	case 'd_ref_ais_cat_closed_period_card'
		IF this.GEtChild("our_subj_id", ldwc) = 1 THEN
			this.object.t_filial_info.text = uf_get_company_list(this.object.our_subj_list[currentrow], ldwc)
			IF this.object.our_subj_id[currentrow] = -2 THEN
				li_res = ldwc.SetFilter("")
			ELSE
				li_res = ldwc.SetFilter("subj_id <> -2")
			END IF
			li_res = ldwc.Filter()
		END IF
		
	case  'd_ref_our_company_name_free'		
		ldec_our_subj_id = nvl(this.object.subj_id[currentrow],-1)
		this.getchild( 'bank_id',ldwc_bank)
		this.getchild( 'addr_id',ldwc_addr)
		ldwc_bank.reset( )
		ldwc_addr.reset( )
		if ldec_our_subj_id > 0 then
			lb_autocommit = sqlca.autocommit
			 sqlca.autocommit = true
			ldwc_bank.settransobject( sqlca)
			ldwc_bank.retrieve(ldec_our_subj_id)
			ldwc_addr.settransobject( sqlca)
			ldwc_addr.retrieve(ldec_our_subj_id)
			 sqlca.autocommit = lb_autocommit
		end if	
case else
		
end choose	


end event

event getfocus;call super::getfocus;DatawindowChild	ldwc
string					ls_find
string					ls_item
long						ll_row

choose case lower(this.dataobject)
	//SYBASE-5333 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 14.02.2019 	$$HEX17$$21043f044004300432043e0447043d0438043a0420001a041f0420001e0421042104$$ENDHEX$$.
	//$$HEX76$$150441043b04380420003c044b0420003f0435044004350445043e04340438043c0420003204200040043504360438043c04200040043504340430043a044204380440043e04320430043d0438044f0420003804200044043e043a0443044104200043044104420430043d04300432043b043804320430043504420441044f0420003d04300420003a043004400442043e0447043a044304$$ENDHEX$$, 
	//$$HEX65$$42043e04200034043b044f04200021043f044004300432043e0447043d0438043a04300420001a041f0420001e042104210420003f043504400435044704380442044b043204300435043c04200041043f04380441043e043a04200032043e0437043c043e0436043d044b044504200037043d043004470435043d04380439042000$$ENDHEX$$recep_id $$HEX29$$38043704200041043f044004300432043e0447043d0438043a04300420001a0430043d0430043b043e04320420003f0440043e04340430043604$$ENDHEX$$.
	//$$HEX16$$2d0442043e0420003104430434044304420420004104420440043e043a043804$$ENDHEX$$, $$HEX46$$3d04300438043c0435043d043e04320430043d043804350420001a041f042000320420003a043e0442043e0440044b044504200041043e0432043f04300434043004350442042000410420003f043504400432044b043c0438042000$$ENDHEX$$8 $$HEX29$$410438043c0432043e043b0430043c04380420003d04300438043c0435043d043e04320430043d0438044f0420001a041f0420001e0421042104$$ENDHEX$$.
	case 'd_reception_area_oss_list_ref_free'
		ls_item = plb_ref.selecteditem( ) + ". $$HEX8$$1a043004400442043e0447043a043004$$ENDHEX$$. $$HEX14$$20043504340430043a044204380440043e04320430043d0438043504$$ENDHEX$$..."
		if st_hor.text = ls_item then
			this.GetChild('recep_id' , ldwc)
			ldwc.settransobject( sqlca)
			ll_row = this.getrow( )
			ls_find = this.getitemstring( ll_row, 'reception_area_name')
			ldwc.retrieve( ls_find )
		end if
	case else
		
end choose

end event

event clicked;call super::clicked;// SYBASE-11481  $$HEX8$$25043e0445043b043e04320420001004$$ENDHEX$$. 16.02.2023	
// SYBASE-11457  $$HEX8$$25043e0445043b043e04320420001004$$ENDHEX$$. 16.02.2023	
string			ls_button_name, ls_enabled
 
if row <= 0 then return 0

ls_button_name = lower(dwo.name)
if left(ls_button_name,2)<>'b_' then return 0

ls_enabled = dwo.Enabled 
IF UPPER(ls_enabled) = 'NO' or UPPER(ls_enabled)  = '0'  THEN RETURN 0

//ls_com_type =  this.GetItemString(row, "com_type")

choose case ls_button_name

CASE "b_cat_prod_cb"
	IF is_multi_select <> ls_button_name THEN
		is_multi_select = ls_button_name
		uf_multiselect(this, row, this.object.code_cb,  dwo, "code_cb", "PROD_CB_REF", 0, 1)
	ELSE 
		is_multi_select = ""
		ib_need_save = true		//$$HEX6$$3d043004360430043b042000$$ENDHEX$$- $$HEX6$$3e044204360430043b042000$$ENDHEX$$- $$HEX14$$37043d0430044704380442042000380437043c0435043d0438043b04$$ENDHEX$$
	END IF
	
CASE ELSE
	is_multi_select = ''
	
end choose


end event

event itemerror;call super::itemerror;//
// SYBASE-14991  $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 14.10.2024 $$HEX18$$3a043e043d04420440043e043b044c04200037043d043004470435043d04380439042000$$ENDHEX$$GUID $$HEX21$$3204200041043f044004300432043e0447043d0438043a0430044504200014043804300434043e043a04$$ENDHEX$$
//
choose case lower(this.dataobject)
	case 'd_ais_diadoc_setup_card', 'd_ais_diadoc_agent_card'
		choose case lower(dwo.name) 
			case 'box_id','dep_id', 'box_name', 'entity_name', 'inn', 'subj_id' 
				return 1 	// 1 Reject the data value with no message box
		end choose
end choose

	return 0
	
end event

