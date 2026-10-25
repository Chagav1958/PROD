HA$PBExportHeader$w_import_report.srw
forward
global type w_import_report from w_response_resize
end type
type cbx_ignore_date from checkbox within w_import_report
end type
type cbx_ignore from checkbox within w_import_report
end type
type st_process from statictext within w_import_report
end type
type st_info from statictext within w_import_report
end type
type pb_find_com from u_pb within w_import_report
end type
type cb_ok from u_cb_cancel within w_import_report
end type
type cb_cancel from u_cb_cancel within w_import_report
end type
type cb_unselect from u_cb within w_import_report
end type
type cb_select from u_cb within w_import_report
end type
type pb_xls from u_pb within w_import_report
end type
type dw_list from u_dw within w_import_report
end type
type st_file from statictext within w_import_report
end type
type st_2 from statictext within w_import_report
end type
type pb_open from u_pb within w_import_report
end type
type pb_editfile from u_pb within w_import_report
end type
type dw_filter from u_dw within w_import_report
end type
type cb_select_all from u_cb within w_import_report
end type
type cb_unselect_all from u_cb within w_import_report
end type
type cb_state from u_cb within w_import_report
end type
type st_state from statictext within w_import_report
end type
type ddlb_state from dropdownlistbox within w_import_report
end type
type ln_1 from line within w_import_report
end type
type ln_2 from line within w_import_report
end type
type ln_3 from line within w_import_report
end type
type ln_4 from line within w_import_report
end type
type uo_proc from uo_async_process within w_import_report
end type
type st_bar from statictext within w_import_report
end type
type st_1 from statictext within w_import_report
end type
type cbx_ignore_original from checkbox within w_import_report
end type
type cbx_all_base from checkbox within w_import_report
end type
end forward

global type w_import_report from w_response_resize
integer x = 215
integer y = 220
integer width = 4119
integer height = 2220
string title = "$$HEX14$$1704300433044004430437043a043004200030043a0442043e043204$$ENDHEX$$-$$HEX16$$3e0442044704350442043e04320420003804370420004404300439043b043004$$ENDHEX$$"
boolean ib_disableclosequery = true
event type long ue_find_ag_id_one ( long al_row,  integer ai_update,  boolean ab_wo_ag_only,  ref string as_msg )
cbx_ignore_date cbx_ignore_date
cbx_ignore cbx_ignore
st_process st_process
st_info st_info
pb_find_com pb_find_com
cb_ok cb_ok
cb_cancel cb_cancel
cb_unselect cb_unselect
cb_select cb_select
pb_xls pb_xls
dw_list dw_list
st_file st_file
st_2 st_2
pb_open pb_open
pb_editfile pb_editfile
dw_filter dw_filter
cb_select_all cb_select_all
cb_unselect_all cb_unselect_all
cb_state cb_state
st_state st_state
ddlb_state ddlb_state
ln_1 ln_1
ln_2 ln_2
ln_3 ln_3
ln_4 ln_4
uo_proc uo_proc
st_bar st_bar
st_1 st_1
cbx_ignore_original cbx_ignore_original
cbx_all_base cbx_all_base
end type
global w_import_report w_import_report

type variables
decimal		id_jour_id, id_company_id
datastore 	ids_com
string 		is_path, is_file
oleobject		inv_oleobject

datetime id_date_from, id_date_to
string is_com_type
long il_flag_official,  il_entity_id

OLEObject ole_object
string ole_error
boolean isConnected=false
string ProgID='Excel.Application'


boolean 		ib_stop_shared
boolean		ib_run_shared = FALSE
 


end variables

forward prototypes
public function integer open_ole ()
public function integer runandwait (string as_action)
public function integer destroy_ole ()
public function boolean checkconnect (string version)
public function integer open_doc (string docname)
public function boolean close_doc (string filename)
public function string get_col_type (long al_col)
public function string get_workbook (string docname)
public function integer get_last_position (string docname, string sheetname)
public function integer uf_set_marked (boolean ab_marked)
public function integer uf_get_stop (ref boolean ab_stop)
public function integer uf_returnstatus (integer ai_process_state, string as_process_code, string as_info)
public function integer uf_set_enabled (boolean ab_enabled)
public function integer uf_generate_report ()
public function string uf_set_update_foundation (string as_old, string as_new, boolean ab_new_first)
end prototypes

event type long ue_find_ag_id_one(long al_row, integer ai_update, boolean ab_wo_ag_only, ref string as_msg);// SYBASE-19995  ABogachenkov 07.10.2026  $$HEX25$$180441043f044004300432043b0435043d043804350420003a043e043c043804410441043804390420003104350437042000$$ENDHEX$$AG_ID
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
	ls_info = "$$HEX7$$1e044804380431043a0430042000$$ENDHEX$$usp_refind_ag_id_commission: "+ sqlca.sqlerrtext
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
				//dw_list.SetItemStatus (al_row, "update_foundation", Primary!, NotModified!)
			end if
		end if
	end if
end if

as_msg = trim (ls_info)
return ll_rc


end event

public function integer open_ole ();int rc
ole_object = CREATE OLEObject
rc=ole_object.ConnectToNewObject(ProgID)
isConnected = (rc = 0)
ole_error=''
sleep(4)
return rc
end function

public function integer runandwait (string as_action);//$$HEX17$$210438043d04450440043e043d043d044b0439042000370430043f04430441043a04$$ENDHEX$$
OleObject wsh
integer  li_rc

CONSTANT integer MAXIMIZED = 3
CONSTANT integer MINIMIZED = 2
CONSTANT integer NORMAL = 1
CONSTANT boolean WAIT = TRUE
CONSTANT boolean NOWAIT = FALSE

wsh = CREATE OleObject
li_rc = wsh.ConnectToNewObject( "WScript.Shell" )

li_rc = wsh.Run(as_action , NORMAL, WAIT)
//messagebox("hello", "world")
destroy wsh
return 0
end function

public function integer destroy_ole ();if isValid(ole_object) then
destroy ole_object
end if
return 0
end function

public function boolean checkconnect (string version);int rc

if trim(nvl(version,'')) = '' then version=ProgID
rc=ole_object.ConnectToObject('', version)
ole_error=''
CHOOSE CASE rc
	CASE 0
		return true
	CASE -1
		ole_error='Invalid call: the argument is the Object property of a control'
	CASE -2
		ole_error='Class name "'+version+'" not found'
	CASE -3
		ole_error='Object could not be created'
	CASE -4
		ole_error='Could not connect to object'
	CASE -5
		ole_error="Can't connect to the currently active object"
	CASE -6
		ole_error='Filename is not valid'
	CASE -7
		ole_error="File not found or file couldn't be opened"
	CASE -8
		ole_error='Load from file not supported by server'
	CASE ELSE
		ole_error='Other error'
END CHOOSE
return false

end function

public function integer open_doc (string docname);long dcnt=0
int rc
try
	
ole_error=''
IF not CheckConnect('') THEN
	rc=ole_object.ConnectToNewObject(ProgID)
	//if ole_object.isAlive() then
	isConnected = (rc = 0)
	CHOOSE CASE rc
		CASE -1
			ole_error='Invalid call: the argument is the Object property of a control'
		CASE -2
			ole_error='Class name "'+ProgID+'" not found'
		CASE -3
			ole_error='Object could not be created'
		CASE -4
			ole_error='Could not connect to object'
		CASE -9
			ole_error='Other error'
		CASE ELSE
	END CHOOSE
	if not isConnected then return -1
END IF
if trim(nvl(docname,'')) = '' then
	//$$HEX17$$41043e0437043404300442044c0420003d043e0432044b043904200034043e043a04$$ENDHEX$$-$$HEX1$$4204$$ENDHEX$$
	ole_object.Workbooks.Add()
	if ole_object.Workbooks.Count > dcnt Then 
		return 1
	else
		ole_error='$$HEX28$$1d04350420004304340430043b043e0441044c04200041043e0437043404300442044c04200034043e043a0443043c0435043d0442042000$$ENDHEX$$!'
		return -1
	end if
else
	//$$HEX9$$3e0442043a0440044b043204300435043c04$$ENDHEX$$
	if not FileExists(docname) then
		if messageBox('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$','$$HEX5$$2404300439043b042000$$ENDHEX$$"'+docname+'" $$HEX9$$3d04350420003d0430043904340435043d04$$ENDHEX$$!~n$$HEX11$$1f0440043e0434043e043b043604300442044c042000$$ENDHEX$$?',Question!,YesNo!,1) <> 1 then
			ole_error='$$HEX5$$2404300439043b042000$$ENDHEX$$"'+docname+'" $$HEX9$$3d04350420003d0430043904340435043d04$$ENDHEX$$!'
			return -1
		else
			ole_object.Workbooks.Add()
		end if
	else
ole_object.Application.DisplayAlerts = FALSE
			ole_object.Application.Workbooks.Open(docname)
		//ole_object.visible = true
	
		//insertsheet()
			end if
	if ole_object.Workbooks.Count > dcnt Then 
		return 1
	else
		ole_error='$$HEX28$$1d04350420004304340430043b043e0441044c0420003e0442043a0440044b0442044c04200034043e043a0443043c0435043d0442042000$$ENDHEX$$"'+docname+'"!'
		return -1
	end if
end if
catch(RuntimeError le_cought)
	//MessageBox('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$', '$$HEX28$$1d04350420004304340430043b043e0441044c0420003e0442043a0440044b0442044c04200034043e043a0443043c0435043d0442042000$$ENDHEX$$"'+docname+'"!')
	return -1
end try
return 1
end function

public function boolean close_doc (string filename);int rc
if isConnected then
	//$$HEX9$$1f0440043e043204350440044f0435043c04$$ENDHEX$$, $$HEX10$$3e0442043a0440044b04420420003b0438042000$$ENDHEX$$Excel
	if CheckConnect('') then
		//$$HEX8$$170430043a0440044b0442044c042000$$ENDHEX$$Excel, $$HEX14$$41043e044504400430043d043804320420003e044204470435044204$$ENDHEX$$
	if trim(filename) <> '' then
    	//	ole_object.SaveAs( filename )
//			filename=env.app_start_dir + '\res'+string(now(),'hhmmss')+'.xls'
//			messageBox('$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$','$$HEX32$$1e044204470435044204200031044304340435044204200041043e044504400430043d0435043d0420003f043e043404200038043c0435043d0435043c042000$$ENDHEX$$'+filename)
		end if
ole_object.Application.DisplayAlerts = False
//ole_object.ActiveWorkbook.SaveAs( filename, -4143, "", "", False, False )
		ole_object.ActiveWorkbook.Close()
		ole_object.Quit()
	end if
	if ole_object.DisconnectObject() <> 0 then
		ole_error='error ole_object.DisconnectObject()'
		return false
	else
		ole_error=''
	end if
end if
return true
end function

public function string get_col_type (long al_col);int colNum, numCols
string colName[],fColType
//numCols = Integer(dw_load.Describe("Datawindow.Column.Count"))
//FOR colNum = 1 TO numCols
 // Get Column Name with describe
 fColType = upper(dw_list.Describe("#" + String(al_col) + ".coltype"))
if Left(fColType,4) = 'CHAR' then fColType = 'CHAR'
//if Left(fColType,7) = 'DECIMAL' then fColType = 'DECIMAL'


//NEXT


return fColType
end function

public function string get_workbook (string docname);string target_doc
long i,ll_found
ll_found=0
do while true
i=pos(docname,"\",i+1)
if ll_found<i then ll_found=i
if i=0 then exit
loop
ll_found++
target_doc=mid(docname,ll_found)
return target_doc
end function

public function integer get_last_position (string docname, string sheetname);long ll_last_row, ll_last_column

//$$HEX31$$1e044004380435043d044204380440043e0432043e0447043d043e0420003f043e0441043b04350434043d044f044f0420004104420440043e043a043004$$ENDHEX$$
//ll_last_row = ole_object.Workbooks.Count
//ole_object
if sheetname <> '' then
ll_last_row = ole_object.workbooks(get_workbook(docname)).worksheets(sheetname).Cells.SpecialCells(11).row
//$$HEX32$$1e044004380435043d044204380440043e0432043e0447043d043e0420003f043e0441043b04350434043d044f044f0420003a043e043b043e043d043a043004$$ENDHEX$$
ll_last_column = ole_object.workbooks(get_workbook(docname)).worksheets(sheetname).Cells.SpecialCells(11).column
else
ll_last_row = ole_object.workbooks(get_workbook(docname)).worksheets(1).Cells.SpecialCells(11).row
//$$HEX32$$1e044004380435043d044204380440043e0432043e0447043d043e0420003f043e0441043b04350434043d044f044f0420003a043e043b043e043d043a043004$$ENDHEX$$
ll_last_column = ole_object.workbooks(get_workbook(docname)).worksheets(1).Cells.SpecialCells(11).column
end if	
	
return ll_last_row
end function

public function integer uf_set_marked (boolean ab_marked);long 		ll_row, ll_count
string		ls_flag_correct, ls_info
ulong		lu_timing, lu_sec

ll_row = dw_list.GetSelectedRow(0)
if ll_row <= 0 then ll_row = dw_list.getrow()
if ll_row <= 0 then return 0

IF ab_marked THEN 
	ls_info = "$$HEX43$$12044b0420003404350439044104420432043804420435043b044c043d043e04200045043e04420438044204350420003e0442043c0435044204380442044c04200032044b04340435043b0435043d043d044b043504$$ENDHEX$$~r$$HEX28$$4104420440043e043a043804200034043b044f04200032043d043504410435043d0438044f0420003804450420003204200030043a044204$$ENDHEX$$-$$HEX5$$3e044204470435044204$$ENDHEX$$?"
ELSE
	ls_info = "$$HEX54$$12044b0420003404350439044104420432043804420435043b044c043d043e04200045043e04420438044204350420003e0442043c0435043d04380442044c04200032044b0431043e044004200043043a043004370430043d043d044b04450420004104420440043e043a04$$ENDHEX$$?"
END IF
if MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", ls_info, Question!, YEsNo!) <> 1 then
	return 0
end if

lu_timing = CPU()
ll_count = 0

dw_list.SetRedraw(FALSE)

SetPointer(HourGlass!)
//$$HEX38$$1f043e043c0435044704300435043c0420004104420440043e043a043804200034043b044f04200032043a043b044e04470435043d0438044f042000320420003e0442044704350442044b04$$ENDHEX$$
IF ab_marked THEN 
	DO WHILE (ll_row) > 0
		// $$HEX28$$350441043b0438042000320420004104420440043e043a04350420003504410442044c04200037043d043004470435043d04380435042000$$ENDHEX$$com_id: nvl(dw_list.object.com_id[ll_row], 0)  > 0 ($$HEX45$$4304200034043e0433043e0432043e04400430042000410442044004300445043e04320430043d0438044f0420003c043e0436043504420420003d043504200031044b0442044c0420003a043e043c0438044104410438043904$$ENDHEX$$!),
		// $$HEX29$$350441043b04380420004104420440043e043a04300420003d04350420003f043e043c043504470435043d0430042000400430043d0435043504$$ENDHEX$$: dw_list.object.marked[ll_row] <> 1,
		// $$HEX26$$350441043b04380420003a043e043c04380438044104410438044f0420003d0435042000320420003e0442044704350442043504$$ENDHEX$$:  IsNull(dw_list.object.rep_id[ll_row]).
		IF  nvl(dw_list.object.com_id[ll_row], 0)  > 0  & 
				and dw_list.object.marked[ll_row] <> 1 & 
				AND IsNull(dw_list.object.rep_id[ll_row]) THEN dw_list.SetItem(ll_row, "marked", 1)
//		dw_list.SetItem(ll_row, "marked", 1)
		ll_count = ll_count +1
		ll_row = dw_list.GetSelectedRow(ll_row)
	LOOP
ELSE
	DO WHILE (ll_row) > 0
		IF  dw_list.object.marked[ll_row] = 1 THEN 	dw_list.SetItem(ll_row, "marked", 0)
		ll_count = ll_count +1
		ll_row = dw_list.GetSelectedRow(ll_row)
	LOOP
END IF

dw_list.ResetUpdate()
dw_list.SetRedraw(TRUE)
dw_list.SelectRow(0, FALSE)


lu_timing = CPU() - lu_timing

IF lu_timing > 3600000 THEN 
	ls_info = string( (lu_timing - MOD(lu_timing, 3600000)) / 3600000, "00") + ':'
	lu_timing  = MOD(lu_timing, 3600000) 
ELSE
	ls_info = "00:"
END IF

IF lu_timing > 60000 THEN
	ls_info = ls_info + string( (lu_timing - MOD(lu_timing, 60000)) / 60000, "00") + ':'
	lu_timing  = MOD(lu_timing, 60000) 
ELSE
	ls_info = ls_info +  "00:"
END IF

ls_info = ls_info + string( (lu_timing - MOD(lu_timing, 1000)) / 1000, "00") + '.' + string(MOD(lu_timing, 1000), "000")


st_process.Text = '$$HEX18$$1e0431044004300431043e04420430043d043e042000370430043f043804410435043904$$ENDHEX$$:' + string(ll_count) +'. $$HEX16$$1204400435043c044f04200032044b043f043e043b043d0435043d0438044f04$$ENDHEX$$: ' + ls_info

return 0
end function

public function integer uf_get_stop (ref boolean ab_stop);ab_stop =  ib_stop_shared
return 1
end function

public function integer uf_returnstatus (integer ai_process_state, string as_process_code, string as_info);//---------------------------------------------------------------------------------------------------------
//---------------------------------------------------------------------------------------------------------
//	$$HEX34$$240443043d043a04460438044f04200032043e0437043204400430044904300435044204200041044204300442044304410420003f0440043e0446043504410441043004$$ENDHEX$$.
//	$$HEX38$$12044b0437043e0432042000440443043d043a0446043804380420003e0441044304490435044104420432043b044f043504420441044f0420003e0431044a0435043a0442043e043c042000$$ENDHEX$$uo_callback
//	
//	ai_process_status	-- $$HEX15$$41044204300442044304410420003f0440043e0446043504410441043004$$ENDHEX$$: 1 - $$HEX11$$32044b043f043e043b043d044f043504420441044f04$$ENDHEX$$, -1 - $$HEX18$$37043004320435044004480435043d042000410420003e044804380431043a043e043904$$ENDHEX$$, 2 - $$HEX21$$3d043e0440043c0430043b044c043d043e043504200037043004320435044004480435043d0438043504$$ENDHEX$$
//	as_process_code	-- $$HEX12$$3a043e04340420003f0440043e0446043504410441043004$$ENDHEX$$
//	as_info				-- $$HEX16$$3e043f043804410430043d043804350420004104420430044204430441043004$$ENDHEX$$
//---------------------------------------------------------------------------------------------------------
//---------------------------------------------------------------------------------------------------------
blob lblb_data

IF ai_process_state <> 1 then 
	ib_stop_shared = TRUE
	ib_run_shared = FALSE
	uf_set_enabled(TRUE)
END IF

IF ai_process_state <> 1 and UpperBound(uo_proc.inv_callback.ia_output) >= 2 THEN
	IF uo_proc.inv_callback.ia_output[1]  > 0 THEN
		
		lblb_data =  uo_proc.inv_callback.ia_output[2] 
		dw_list.SetFullState(lblb_data)
		dw_list.resetupdate()
		
		dw_list.ScrollToRow(dw_list.rowcount())
	END IF
ELSE
	st_process.Text =   as_info
END IF

return 1

end function

public function integer uf_set_enabled (boolean ab_enabled);cb_select.enabled = ab_enabled
cb_select_all.enabled = ab_enabled
cb_unselect.enabled = ab_enabled
cb_unselect_all.enabled = ab_enabled
cb_state.enabled = ab_enabled
cb_ok.enabled = ab_enabled
pb_open.enabled = ab_enabled
pb_find_com.enabled = ab_enabled
 
return 0
end function

public function integer uf_generate_report ();//$$HEX19$$1a043e043f0438044f0420003a043e04340430042000440443043d043a044604380438042000$$ENDHEX$$uf_generate_report $$HEX9$$34043b044f0420003e043d043a0430042000$$ENDHEX$$"$$HEX26$$12043e0437043d0430043304400430043604340435043d043804350420003f043e0441044004350434043d0438043a043e043204$$ENDHEX$$" (w_middleman_commission_b2b)
long			ll_row,  ll_r, ll_rowcount, ll_rc
any			la_value, la_group, la_cover_name_list
decimal		ld_company_id, ld_rep_id, ld_entity_id, ld_entity_id_prev
string			ls_user_rep_number, ls_error, ls_cover_name_list, ls_info
integer		li_group, li_res
datastore	lds_com, lds_result
window  		lwnd_result
boolean  		lb_autocommit
// SYBASE-3330
integer		li_ignore_closed_period 
string			ls_closed_period_info, ls_num_agreement 	 
long			ll_closed_count		
decimal		ld_com_sum,ld_com_id,ld_prior_rep_id,ld_bill_id
datetime		ld_paym_date
boolean		lb_check_work_date
int				li_flag_external
any			la_flag_external
string			ls_agent_type

string			ls_filter
long			ll_result
long			ll_spid		//$$HEX22$$14043b044f0420004504400430043d0435043d0438044f04200037043d043004470435043d0438044f042000$$ENDHEX$$@@SPID
int				li_debug

//SYBASE-5707
long	ll_in_original
long 	ll_count_original
//SYBASE-7595
long		ll_com_id
string		ls_com_type
string		ls_update_foundation, ls_update_foundation_new
long 		ll_row_for_original_check
boolean	lb_update
long		ll_rowcount_selected
DEC		ldc_all_filials
integer		li_check_group_6		//$$HEX57$$1f0440043e043204350440043a043004200040043004370440043504480435043d0438044f0420003d04300420004004300431043e04420443042000410420003304400443043f043f04420440043e0432043a043e04390420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$
integer		li_check_group_6_sum
date       ld_today  // $$HEX12$$420435043a044304490430044f0420003404300442043004$$ENDHEX$$
string     ls_cover_name_list_by_entity   // $$HEX12$$3f043e043a0440044b044204380435042000380437042000$$ENDHEX$$ais_cover_type_subj_id.cover_name $$HEX3$$3f043e042000$$ENDHEX$$entity_id 


SetPointer(HourGlass!)

//SYBASE-5543 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2019-07-11. $$HEX25$$23043f0440043e044104420438043c0420003a043e04340420004d0442043e0439042000440443043d043a04460438043804$$ENDHEX$$.
//$$HEX26$$21043e044504400430043d044f0435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit $$HEX19$$3804200032044b0441044204300432043b044f0435043c042000350433043e04200032042000$$ENDHEX$$TRUE, $$HEX20$$470442043e0431044b0420003d04350420003f0430044004380442044c0441044f04200041042000$$ENDHEX$$sqlca.of_rollback() $$HEX2$$38042000$$ENDHEX$$sqlca.of_commit()
lb_autocommit = sqlca.AutoCommit
sqlca.AutoCommit = TRUE

ls_error = ""
//$$HEX11$$14043e0431043004320438043c0420003a043e043504$$ENDHEX$$-$$HEX26$$470442043e04200038043704200033043b043e04310430043b044c043d043e0439042000440443043d043a044604380438042000$$ENDHEX$$uf_generate_report
if MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX60$$12044b0420003404350439044104420432043804420435043b044c043d043e04200045043e044204380442043504200032043a043b044e044704380442044c04200032044104350420003e0442043c043504470435043d043d044b04350420004104420440043e043a04380420003204200030043a044204$$ENDHEX$$-$$HEX5$$3e044204470435044204$$ENDHEX$$?", Question!, YEsNo!) <> 1 then
	return 0
end if

//$$HEX8$$1f0440043e043204350440043a043004$$ENDHEX$$, $$HEX58$$470442043e0420003504410442044c0420003f043e043c043504470435043d043d044b04350420004104420440043e043a043804200034043b044f04200032043a043b044e04470435043d0438044f042000320420003e0442044704350442044b0420003804370420003a043e04340430042000$$ENDHEX$$clicked for cb_ok ($$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$)
ls_filter = dw_list.Describe("Dataobject.Table.Filter")
dw_list.SetFilter("If(IsNull(marked),0, marked) = 1")
dw_list.Filter()
ll_result = 0

IF dw_list.rowcount() <= 0 THEN
	//MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX22$$1d043504420420003e0442043c043504470435043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$")
	ls_filter = ""		//$$HEX17$$150441043b04380420003d04350420003e0431043d0443043b04380442044c042000$$ENDHEX$$ls_filter, $$HEX14$$3e043d04300420003e044104420430043d043504420441044f042000$$ENDHEX$$ls_filter = "!" $$HEX2$$38042000$$ENDHEX$$SetFilter $$HEX11$$340430044104420420003e044804380431043a044304$$ENDHEX$$.
	dw_list.SetFilter(ls_filter)
	dw_list.Filter()
	ls_error =  "$$HEX22$$1d043504420420003e0442043c043504470435043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$!"
	GOTO ERROR_EXIT
ELSE
	//$$HEX27$$220438043f04300420003504410442044c0420003e0442043c043504470435043d043d044b04350420004104420440043e043a043804$$ENDHEX$$. $$HEX25$$22043e043304340430042000370430043f043e043c043d0438043c04200041043a043e043b044c043a043e04200038044504$$ENDHEX$$.
	//ll_row = dw_list.rowcount()
	//$$HEX46$$1f043e043c0435044704300435043c04200032044104350420003c04300440043a04380440043e04320430043d043d044b04350420004104420440043e043a0438042000470435044004350437042000440438043b044c0442044004$$ENDHEX$$
	dw_list.selectrow( 0, TRUE)
	ll_row = dw_list.GetSelectedRow(0)
END IF

//SYBASE-7595 $$HEX20$$21044204300440044b04390420003a043e0434042000370430043a0440044b043204300435043c04$$ENDHEX$$.
//ll_count_original=0
////$$HEX19$$1f0440043e043204350440043a04300420001e0440043804330438043d0430043b043e043204$$ENDHEX$$
//DO WHILE (ll_row > 0)
//	ll_in_original =  NVL(dw_list.object.in_original[ll_row],0) 
//	
//	if ll_in_original=2 then
//		ll_count_original++
//	end if
//	
//	ll_row = dw_list.GetSelectedRow(ll_row)
//LOOP
//
//IF 	ll_count_original>0 then
//	ls_error =  "$$HEX56$$12044b043104400430043d043d044b0435042000370430043f04380441043804200041043e0434043504400436043004420420003d0435044104340430043d043d044b04350420003e0440043804330438043d0430043b044b04200034043e043a0443043c0435043d0442043e043204$$ENDHEX$$. "
//	GOTO ERROR_EXIT
//end if
//
//IF dw_list.rowcount() <= 0 THEN
//	//MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX22$$1d043504420420003e0442043c043504470435043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$")
//	dw_list.SetFilter(ls_filter)
//	dw_list.Filter()
//	ls_error =  "$$HEX22$$1d043504420420003e0442043c043504470435043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$!"
//	GOTO ERROR_EXIT
//ELSE
//	//$$HEX27$$220438043f04300420003504410442044c0420003e0442043c043504470435043d043d044b04350420004104420440043e043a043804$$ENDHEX$$. $$HEX25$$22043e043304340430042000370430043f043e043c043d0438043c04200041043a043e043b044c043a043e04200038044504$$ENDHEX$$.
//	ll_row = dw_list.rowcount()
//END IF
//SYBASE-7595 $$HEX17$$1a043e043d043504460420003a043e043c043c0435043d0442043004400438044f04$$ENDHEX$$.

ll_row_for_original_check = ll_row
ll_count_original=0
ll_rowcount = 0
//SYBASE-5707 $$HEX19$$1f0440043e043204350440043a04300420001e0440043804330438043d0430043b043e043204$$ENDHEX$$
//SYBASE-5707 $$HEX19$$1f0440043e043204350440043a04300420001e0440043804330438043d0430043b043e043204$$ENDHEX$$
//DO WHILE (ll_row > 0)
DO WHILE (ll_row_for_original_check > 0)		//$$HEX52$$180441043f043e043b044c043704430435043c042000340440044304330443044e0420003f043504400435043c0435043d043d0443044e04200034043b044f0420003f0440043e043204350440043a04380420003e0440043804330438043d0430043b043e043204$$ENDHEX$$.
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
	lb_update = False

	// SYBASE-19995  ABogachenkov 07.10.2026  $$HEX21$$1f043e04380441043a04200010041404200034043b044f0420003a043e043c0438044104410438043904$$ENDHEX$$, $$HEX17$$350441043b04380420003e0442044104430442044104420432044304350442042000$$ENDHEX$$-->>
	// $$HEX57$$1f04350440043504340420003f0440043e043204350440043a043e04390420003e0440043804330438043d0430043b043e04320420003f0440043e0432043504400438043c0420003d0430043b043804470438043504200010041404200038042000350441043b04380420003d0435044204$$ENDHEX$$, $$HEX22$$42043e0420003f043e043f0440043e043104430435043c042000350433043e0420003d043004390442043804$$ENDHEX$$
	//if isNull (dw_list.object.rep_id[ll_row_for_original_check]) then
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
		
		if ll_rc = 1 and dw_list.object.state[ll_row_for_original_check] = 'N' then
			// $$HEX24$$150441043b04380420001004140420003d0430043904340435043d042000380420004104420430044204430441042000$$ENDHEX$$'N', $$HEX17$$3c043e0433043b043e0420003e0431043d0443043b04380442044c0441044f042000$$ENDHEX$$update_foundation. $$HEX10$$1f04350440043504470438044204300435043c04$$ENDHEX$$
			ls_update_foundation = trim (nvl (dw_list.object.update_foundation[ll_row_for_original_check],''))
			
		elseif ll_rc = -3 then
			ls_error = "$$HEX10$$1e044804380431043a0430042000110414042000$$ENDHEX$$(com_id = "+ string (ll_com_id) +"): "+ ls_info
			GOTO ERROR_EXIT
		end if
	end if
	//   <<--

	// SYBASE-14327 $$HEX45$$14043e044004300431043e0442043a04300420003f0440043e043204350440043a04380420003e0420004104340430043d043d044b04450420003e0440043804330438043d0430043b0430044504200014042104200020002000$$ENDHEX$$03.07.2024   ABogachenkov   -->>
	// $$HEX4$$31044b043b043e04$$ENDHEX$$:
	//$$HEX89$$42043e04200034043b044f0420003a043e043c043804410441043804390420001004330435043d0442043004200038042000110440043e043a04350440043004200032043a043b044e044704300435043c0420003f0440043e043204350440043a04430420003e0440043804330438043d0430043b043004200034043e0433043e0432043e044004300420003f043e0441044004350434043d0438043a043004200038042000350433043e04200014042104$$ENDHEX$$.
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

	if sqlca.sqlcode <> 0 then
		MessageBox ("$$HEX26$$1e044804380431043a04300420003f0440043e043204350440043a04380420003e0440043804330438043d0430043b043e043204$$ENDHEX$$", "$$HEX36$$1e044804380431043a04300420003f043e043b044304470435043d0438044f042000340430043d043d044b04450420003f043e0420003a043e043c04380441044104380438042000$$ENDHEX$$com_id = " + string (ll_com_id) + &
						": ~nfn_ais_check_original_ag4comm ~n" + sqlca.sqlerrtext)	
		GOTO ERROR_EXIT
	end if
	// <<--
		
	if ls_update_foundation_new = "<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>" or ls_update_foundation_new = "<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>" then
		ll_count_original = ll_count_original + 1
		if pos(ls_update_foundation, "$$HEX18$$40043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>", 1) > 1 or pos(ls_update_foundation, "$$HEX18$$40043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>", 1) > 1 then
			//$$HEX12$$150441043b0438042000320420003f043e043b0435042000$$ENDHEX$$"update_foundation" $$HEX24$$43043604350420003504410442044c042000420430043a0430044f0420003f043e0434044104420440043e043a043004$$ENDHEX$$, $$HEX19$$42043e0420003d0438044704350433043e0420003d0435042000340435043b04300435043c04$$ENDHEX$$.
		else
			//$$HEX14$$150441043b0438042000420430043a043e04390420003d0435044204$$ENDHEX$$, $$HEX7$$34043e0431043004320438043c04$$ENDHEX$$.
			dw_list.SetItem(ll_row_for_original_check, "update_foundation", ls_update_foundation + " " + ls_update_foundation_new)
			//dw_list.SetItem(ll_row_for_original_check, "update_user", sqlca.logid)
			lb_update = True	//$$HEX28$$3d043e0432044b04390420003a043e043c043c0435043d04420420003d04300434043e04200041043e044504400430043d04380442044c04$$ENDHEX$$.
		end if
	end if
	if lb_update then 
		ls_update_foundation_new = ls_update_foundation + " " + ls_update_foundation_new
		update ais_commission set update_user = suser_name(), update_foundation = :ls_update_foundation_new		//:ls_update_foundation
		WHERE com_id = :ll_com_id			//ld_com_id		//$$HEX8$$12043e044204200031043b0438043d04$$ENDHEX$$, $$HEX2$$38043704$$ENDHEX$$-$$HEX67$$3704300420004d0442043e04390420003d04350442043e0447043d043e0441044204380420003204350441044c04200041044b044004200031043e044004200031044b043b042000410420003d043504380437043c0435043d0435043d04380435043c042000410442043004420443044104300420003a043e04410438044104410438043904$$ENDHEX$$.
		USING sqlca;
		IF sqlca.sqlcode <> 0 THEN
			ls_error = NVL(sqlca.sqlerrtext, "")
			ls_error =  "$$HEX46$$2d044204300420001a041204200041043e0434043504400436043804420420003d0435044104340430043d043d044b04350420003e0440043804330438043d0430043b044b04200034043e043a0443043c0435043d0442043e043204$$ENDHEX$$. ~r~n$$HEX42$$1e044804380431043a04300420003e0431043d043e0432043b0435043d0438044f0420003f043e043b044f0420001e0441043d043e04320430043d04380435042000380437043c0435043d0435043d0438043904$$ENDHEX$$.~r~n" + ls_error	
			sqlca.of_rollback()			//$$HEX6$$17043004470435043c042000$$ENDHEX$$rollback $$HEX38$$34043b044f042000370430043f0440043e044104300420003d0430042000380437043c0435043d0435043d043804350420003e0434043d043e04390420004204300431043b04380446044b04$$ENDHEX$$? $$HEX21$$1e043d043004200038042000420430043a0420003d04350420003c0435043d044f043b04300441044c04$$ENDHEX$$, $$HEX16$$350441043b043804200031044b043b04300420003e044804380431043a043004$$ENDHEX$$.
			MessageBox("$$HEX26$$1e044804380431043a04300420003f0440043e043204350440043a04380420003e0440043804330438043d0430043b043e043204$$ENDHEX$$.", ls_error)
			GOTO ERROR_EXIT
		ELSE
			sqlca.of_commit()		//$$HEX10$$100420004d0442043e0420003d04300434043e04$$ENDHEX$$, $$HEX11$$3f043e0442043e043c04430420003a0430043a042000$$ENDHEX$$sqlca.AutoCommit = False
		END IF
	end if
	
	//ll_row = dw_list.GetSelectedRow(ll_row)
	ll_row_for_original_check = dw_list.GetSelectedRow(ll_row_for_original_check)
	
LOOP
//SYBASE-5707
// $$HEX16$$150441043b04380420003504410442044c042000370430043f04380441043804$$ENDHEX$$, $$HEX56$$430420003a043e0442043e0440044b04370420001e0440043804330438043d0430043b0420003d04350420004104340430043d042000380420003e04310420004d0442043e043c0420003d04350420003d0430043f043804410430043d043e042000320420003f043e043b0435042000$$ENDHEX$$"update_foundation", $$HEX22$$41043e044504400430043d0438043c0420003d043e0432044b04390420003a043e043c043c0435043d044204$$ENDHEX$$. 
ll_rowcount_selected = ll_rowcount

//SYBASE-5707
IF 	ll_count_original > 0 then
	ls_error =  "$$HEX17$$12044b043104400430043d043d044b0435042000370430043f043804410438042000$$ENDHEX$$($$HEX5$$32044104350433043e04$$ENDHEX$$: " + string(ll_rowcount_selected) + ") $$HEX40$$41043e0434043504400436043004420420003d0435044104340430043d043d044b04350420003e0440043804330438043d0430043b044b04200034043e043a0443043c0435043d0442043e0432042000$$ENDHEX$$(" + string(ll_count_original) + ")."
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

//$$HEX27$$1d04300434043e04200032043e0441044104420430043d043e043204380442044c04200037043d043004470435043d04380435042000$$ENDHEX$$ll_row, $$HEX45$$3e043d043e04200021043d043e043204300420003f0440043e043204350440044f0435043c0420003d0430043b043804470438043504200032044b043104400430043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$
//$$HEX19$$220435043f04350440044c0420004d0442043e0420003d04350420003d04430436043d043e04$$ENDHEX$$, ll_row $$HEX13$$3c044b0420003d0435042000420440043e043304300435043c04$$ENDHEX$$!!
//ll_row = dw_list.GetSelectedRow(0)
//if ll_row <= 0 then ll_row = dw_list.getrow()
//if ll_row <= 0 then 
//	//return 0
//	ls_error =  "$$HEX21$$1d0435044204200032044b043104400430043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$!"
//	GOTO ERROR_EXIT
//end if


//$$HEX21$$140430043b04350435042000380437042000440443043d043a0446043804380420003e043a043d043004$$ENDHEX$$
// $$HEX38$$1f0440043e043204350440044f0435043c04200034043e044104420443043f0420003d043004200044043e0440043c04380440043e04320430043d0438043504200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$
//choose case dw_list.dataobject 
//	case 'd_agent_commission_list'		//$$HEX17$$17043404350441044c0420003d04350442042000420430043a043e0433043e042000$$ENDHEX$$dw, $$HEX27$$3d043e0420003f044004300432043004200032044104510420004004300432043d043e0420003f0440043e0432043504400438043c04$$ENDHEX$$.
		if NOT ( gnv_app.ib_admin_role or gnv_app.ib_form_report ) then
			//MessageBox('$$HEX3$$100418042104$$ENDHEX$$2','$$HEX42$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d0430042000330435043d04350440043004460438044e04200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$')
			//return -1
			ls_error =  "$$HEX42$$2304200012043004410420003d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d0430042000330435043d04350440043004460438044e04200030043a0442043e043204$$ENDHEX$$-$$HEX7$$3e0442044704350442043e043204$$ENDHEX$$!"
			GOTO ERROR_EXIT
		end if	
//	case else
		// 
//end choose

//$$HEX16$$2d0442043e0420003d0435042000420440043504310443043504420441044f04$$ENDHEX$$, $$HEX23$$340430043d043d044b04350420003d043504200040043504340430043a0442043804400443044e04420441044f04$$ENDHEX$$, dw $$HEX4$$3104350437042000$$ENDHEX$$Update
//// $$HEX24$$1f0440043e043204350440043a043004200047043804410442043e0442044b042000340430043d043d044b0445042000$$ENDHEX$$
//if dw_list.ModifiedCount() > 0  or dw_list.DeletedCount() > 0 then
//	//MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$", "$$HEX20$$140430043d043d044b043504200031044b043b0438042000380437043c0435043d0435043d044b04$$ENDHEX$$.~r$$HEX27$$1d0435043e04310445043e04340438043c043e04200041043e044504400430043d04380442044c042000340430043d043d044b043504$$ENDHEX$$!")
//	//return 0
//	ls_error =  "$$HEX20$$140430043d043d044b043504200031044b043b0438042000380437043c0435043d0435043d044b04$$ENDHEX$$.~r$$HEX27$$1d0435043e04310445043e04340438043c043e04200041043e044504400430043d04380442044c042000340430043d043d044b043504$$ENDHEX$$!"
//	GOTO ERROR_EXIT
//end if

//$$HEX16$$2d0442043e0420003d0435042000420440043504310443043504420441044f04$$ENDHEX$$, $$HEX20$$340430043d043d044b04350420003d043504200032044b0431043804400430044e0441044f042000$$ENDHEX$$($$HEX17$$32044b04340435043b044f044e04420441044f04200046043204350442043e043c04$$ENDHEX$$), $$HEX13$$300420003c04300440043a043804400443044e04420441044f04$$ENDHEX$$
//// $$HEX35$$1f0440043e043204350440044f0435043c0420003d0430043b043804470438043504200032044b043104400430043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$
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
	IF nvl(ld_company_id, 0)  = 0 then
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
sqlca.AutoCommit = TRUE
if dw_list.inv_parmlinkage.of_getparmvalue("flag_external", la_flag_external) <> 1 then return 0
li_flag_external = nvl(Long(la_flag_external), -1)

// $$HEX21$$12043e0437043204400430044904300435043c044b04390420003f043004400430043c04350442044004$$ENDHEX$$: $$HEX19$$41043f043e0441043e043104200044043e0440043c04380440043e04320430043d0438044f04$$ENDHEX$$
if dw_list.inv_parmlinkage.of_getparmvalue("rep_group", la_value) <> 1 then return 0
li_group = nvl(Long(la_value), -1)

// $$HEX17$$21043f043e0441043e04310420003d043504200032044b043104400430043d042000$$ENDHEX$$- $$HEX5$$32044b0445043e043404$$ENDHEX$$
if li_group < 0 then 
	//return 0
	ls_error =  "$$HEX36$$1d043504200032044b043104400430043d04200041043f043e0441043e043104200044043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043004$$ENDHEX$$."
	GOTO ERROR_EXIT
end if
ls_user_rep_number = ""

if li_group = 0 then	// $$HEX31$$34043e043104300432043b0435043d0438043504200032042000410443044904350441044204320443044e0449043804390420003e044204470435044204$$ENDHEX$$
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
	
elseif li_group = 3 then  // $$HEX22$$340430043d043d044b043504200031043504370420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$, $$HEX18$$37043004340430043d0420003d043e043c043504400420003e0442044704350442043004$$ENDHEX$$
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
//$$HEX30$$2d0442043e044204200044044004300433043c0435043d044204200034043e04310438043b04200021043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2024-07-02 
// $$HEX21$$12043e0437043204400430044904300435043c044b04390420003f043004400430043c04350442044004$$ENDHEX$$: $$HEX15$$41043f04380441043e043a0420003f043e043a0440044b04420438043904$$ENDHEX$$
IF li_group = 6 then
	IF dw_list.inv_parmlinkage.of_getparmvalue("cover_name_list", la_cover_name_list) <> 1 then 
		//return 0
		ls_error =  "$$HEX33$$1e044804380431043a04300420003f0440043804200032044b0431043e0440043504200041043f04380441043a04300420003f043e043a0440044b04420438043904$$ENDHEX$$."
		GOTO ERROR_EXIT
	END IF
	
	ls_cover_name_list = nvl(String(la_cover_name_list), '$$HEX3$$120441043504$$ENDHEX$$')
	
	if Mid(ls_cover_name_list, 1, 4) = '$$HEX3$$120441043504$$ENDHEX$$;' then
		ls_cover_name_list = '$$HEX3$$120441043504$$ENDHEX$$'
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

// $$HEX42$$1a043e043f0438044004430435043c0420003e0442043e043104400430043d043d044b0435042000380420003f043e043c043504470435043d043d044b0435042000370430043f04380441043804200032042000$$ENDHEX$$datastore

ll_row = dw_list.GetSelectedRow(0)
//$$HEX46$$1f043e043c0435044704300435043c04200032044104350420003c04300440043a04380440043e04320430043d043d044b04350420004104420440043e043a0438042000470435044004350437042000440438043b044c0442044004$$ENDHEX$$
dw_list.SetFilter("If(IsNull(marked),0, marked) = 1")
dw_list.Filter()
dw_list.selectrow( 0, TRUE)
ll_row = dw_list.GetSelectedRow(0)
//$$HEX16$$34043b044f0420003304400443043f043f04380440043e0432043a0438042000$$ENDHEX$$6 ($$HEX12$$3f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$) $$HEX41$$41043e044504400430043d044f0435043c0420003f043e043a0440044b044204380435042000380420003a043e043d04420440043004330435043d0442043004200014043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 20.08.2024 SYBASE-14771
select @@SPID INTO :ll_spid from (select 'One' as 'X') T using sqlca;

datetime ldt_report_start_dt //= datetime (today (), now ())
select GetDate() INTO :ldt_report_start_dt from (select 'One' as 'X') T using sqlca;

ld_today = Date(ldt_report_start_dt)

ld_entity_id_prev = 0
li_check_group_6_sum = 0
SetNull(ls_cover_name_list_by_entity)

DO WHILE (ll_row > 0)
	//SYBASE-14599 $$HEX63$$1e043304400430043d043804470435043d043804350420003d043004200044043e0440043c04380440043e04320430043d043804350420003e0442044704350442043e0432042000410420003304400443043f043f04380440043e0432043a043e04390420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$. 2024-07-23 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$.
	//$$HEX54$$400430043704400435044804380442044c04200044043e0440043c04380440043e04320430043d043804350420003e0442044704350442043e043204200042043e043b044c043a043e04200034043b044f0420003f043e0441044004350434043d0438043a043e0432042000$$ENDHEX$$
	//$$HEX3$$10041e042000$$ENDHEX$$"$$HEX16$$1004120422041e042000240418041d0410041d0421042000110410041d041a04$$ENDHEX$$" (CB_id 2448119)  entity_id = 58173
	//$$HEX21$$10043a04460438043e043d04350440043d043e04350420003e043104490435044104420432043e042000$$ENDHEX$$"$$HEX5$$20041e041b042c042404$$ENDHEX$$" (CB_id 135335567)	entity_id = 6284
	//ld_entity_id =  dw_list.object.entity_id[ll_row]
	if li_group = 6 then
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
			dw_list.SetItem (ll_row, "info", '$$HEX19$$120420003e04420447045104420420003d043504200032043a043b044e044704300435043c04$$ENDHEX$$. $$HEX29$$1f043e0441044004350434043d0438043a04300420003d043504420420003204200041043f044004300432043e0447043d0438043a0435042000$$ENDHEX$$"$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$"!')
			GOTO NEXT_ROW
			
		elseif IsNull(ls_cover_name_list_by_entity) then
			dw_list.SetItem (ll_row, "info", '$$HEX19$$120420003e04420447045104420420003d043504200032043a043b044e044704300435043c04$$ENDHEX$$. $$HEX29$$1f043e0441044004350434043d0438043a0420003504410442044c0420003204200041043f044004300432043e0447043d0438043a0435042000$$ENDHEX$$"$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$", $$HEX50$$3d043e0420003d0435044204200034043504390441044204320443044e044904380445042000430441043b043e0432043804390420003d04300420003404300442044304200041043e043704340430043d0438044f0420003e0442044704350442043004$$ENDHEX$$!')
			GOTO NEXT_ROW
		else 
			dw_list.SetItem (ll_row, "info", '$$HEX29$$12043a043b044e044704300435043c042000320420003e04420447045104420420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$. $$HEX29$$1f043e0441044004350434043d0438043a0420003504410442044c0420003204200041043f044004300432043e0447043d0438043a0435042000$$ENDHEX$$"$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$".')
		end if
	end if
	
	// $$HEX35$$1e042204310438044004300435043c04200042043e043b044c043a043e042000430442043204350440043604340435043d043d044b0435042000370430043f04380441043804$$ENDHEX$$, $$HEX20$$3d043504200032043a043b044e04470435043d043d044b04350420003204200030043a0442044b04$$ENDHEX$$-$$HEX6$$3e0442044704350442044b04$$ENDHEX$$
	// SYBASE-11823 $$HEX57$$12043e0437043d0430043304400430043604340435043d043804350420003f043e0441044004350434043d0438043a043e04320420003f043e04370438044604380438042000210422041e0420041d041e04200034043b044f0420001a0412042000310440043e043a04350440043e043204$$ENDHEX$$.
	// $$HEX12$$11043e04330430043a043e04320441043a04380439042000$$ENDHEX$$11.03.2024 $$HEX16$$34043e0431043004320438043b042000430441043b043e043204380435042000$$ENDHEX$$state_reversat <> 2 - $$HEX12$$1d04150420001e042204110418042004100422042c042000$$ENDHEX$$($$HEX19$$3d043504200032043a043b044e044704300442044c042000320420003e044204470451044204$$ENDHEX$$) $$HEX8$$3a043e043c0438044104410438043804$$ENDHEX$$, $$HEX35$$38043c0435044e044904380435042000320420003604430440043d0430043b0435042000380437043c0435043d0435043d043804390420004104420430044204430441042000$$ENDHEX$$"$$HEX8$$1e0442043b043e04360435043d043e04$$ENDHEX$$".
	IF (dw_list.object.state[ll_row] = 'A' or  dw_list.object.state[ll_row] = 'D') and   NVL(dw_list.object.rep_id[ll_row], -1) <= 0 and NVL(dw_list.object.state_reversat[ll_row], 0) <> 2  THEN 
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
			//ls_num_agreement =  dw_list.object.policy_number[ll_row] 	//$$HEX22$$220430043a04200031044b043b043e0420003204200034044004430433043e043c0420003e043a043d043504$$ENDHEX$$
			ld_com_sum =  dw_list.object.upd_com_sum[ll_row] 
			ld_paym_date =  dw_list.object.payment_date[ll_row] 
			//ld_paym_date =  dw_list.object.paym_date[ll_row] 	//$$HEX22$$220430043a04200031044b043b043e0420003204200034044004430433043e043c0420003e043a043d043504$$ENDHEX$$
			IF li_ignore_closed_period =0  THEN
				IF MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", ls_error + '~r'  +ls_num_agreement +', $$HEX3$$1a0412042000$$ENDHEX$$' + & 
												   string(ld_com_sum, '#,##0.00') + '$$HEX3$$400443043104$$ENDHEX$$. $$HEX3$$3e0442042000$$ENDHEX$$' + & 
												   string(ld_paym_date, 'dd.mm.yyyy') +  & 
													"~r~r$$HEX34$$12043a043b044e044704300442044c0420003f043e0434043e0431043d044b04350420003a043e043c04380441044104380438042000320420003e044204470435044204$$ENDHEX$$?", Question!, YesNo!)  = 1 THEN 
					li_ignore_closed_period = 1
					//$$HEX9$$1e0431043d0443043b044f0435043c042000$$ENDHEX$$ls_error, $$HEX81$$420430043a0420003a0430043a0420003f043e043b044c0437043e0432043004420435043b044c04200040043504480438043b0420003f0440043e0434043e043b043604300442044c0420004004300431043e044204430420003804200032043a043b044e044704300442044c0420003f043e0434043e0431043d044b04350420003a043e043c04380441044104380438042000320420003e044204470435044204$$ENDHEX$$.
					ls_error = ""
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
		//mol Sy-15074
		//SUPRT-13419 AIS - $$HEX32$$320420003e04420447043504420420003d043504200034043e043104300432043b044f044e04420441044f0420003a043e043c04380441044104380438042000$$ENDHEX$$3881546  2025-06-19 $$HEX10$$21044304400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX22$$180441043f044004300432043b0435043d0420003a043e0434042000370430043f0440043e04410430042000$$ENDHEX$$($$HEX13$$43043104400430043b0420003a04300432044b0447043a043804$$ENDHEX$$), $$HEX18$$34043e043104300432043b0435043d0420003a043e043d04420440043e043b044c042000$$ENDHEX$$SQLCode
		ld_com_id = dw_list.object.com_id[ll_row]
		  SELECT ais_commission.prior_rep_id,   
					ais_commission.bill_id  
			 INTO :ld_prior_rep_id,   
					:ld_bill_id  
			 FROM ais_commission  
			WHERE ais_commission.com_id = :ld_com_id  using sqlca;
			if sqlca.SQLCode < 0 then 
				dw_list.SetItem (ll_row, "info", '$$HEX98$$1e044804380431043a043004200032044b043f043e043b043d0435043d0438044f042000370430043f0440043e044104300420001f04400438043d04300434043b04350436043804420420003b04380420003a043e043c0438044104410438044f0420003f044004350434043204300440043804420435043b044c043d043e043c044304200030043a0442044304200038043b0438042000410447043504420443042000420438043f043004200032043704300438043c043e0437043004470451044204$$ENDHEX$$!')
				GOTO NEXT_ROW
			end if
			if nvl(ld_prior_rep_id,0) <>0 or nvl(ld_bill_id,0) <>0 then
				dw_list.SetItem (ll_row, "info", '$$HEX19$$120420003e04420447045104420420003d043504200032043a043b044e044704300435043c04$$ENDHEX$$. $$HEX60$$1f04400438043d04300434043b04350436043804420420003f044004350434043204300440043804420435043b044c043d043e043c044304200030043a0442044304200038043b0438042000410447043504420443042000420438043f043004200032043704300438043c043e0437043004470451044204$$ENDHEX$$!')
				GOTO NEXT_ROW
			end if
		//----------------------------------------------------------------------------------------------------------------		
			
		
		IF li_res = 1 or li_ignore_closed_period   = 1 THEN  // SYBASE-3330 $$HEX63$$1d0435044204200031043b043e043a04380440043e0432043a04380420003d043004200032044b043f043b0430044204430420001a041204200038043b04380420003504410442044c04200040043004370440043504480435043d04380435042000300434043c0438043d043804410442044004300442043e0440043004$$ENDHEX$$
			//SYBASE-7595 2021-01-07 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. $$HEX3$$100418042104$$ENDHEX$$. $$HEX23$$1f0440043e043204350440043a043004200037043d043004470435043d0438044f0420003f043e043b044f042000$$ENDHEX$$"$$HEX8$$1e0440043804330438043d0430043b04$$ENDHEX$$" $$HEX4$$3204200010041404$$ENDHEX$$/$$HEX24$$1404210420003f04400438042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$
			//$$HEX34$$170430043d043e0432043e0420003f043504400435044704380442044b043204300435043c04200037043d043004470435043d043804350420003f043e043b044f042000$$ENDHEX$$
			ls_update_foundation = dw_list.GetItemString(ll_row, "update_foundation")
			if pos(ls_update_foundation, "$$HEX18$$40043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>", 1) > 1 or pos(ls_update_foundation, "$$HEX18$$40043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>", 1) > 1 then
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
				ls_error = "$$HEX48$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$"
				GOTO ERROR_EXIT
			end if
			
			lds_com.SetItem(ll_r, "com_id", dw_list.object.com_id[ll_row])
			lds_com.SetItem(ll_r, "com_type", dw_list.object.com_type[ll_row])
			lds_com.SetItem(ll_r, "recep_name", dw_list.object.recep_name[ll_row])
			//$$HEX67$$170430043f043e043b043d0438043c042000400435043a04320438043704380442044b04200034043b044f0420003f0440043e043204350440043a04380420003404300442044b042000430432043e043b044c043d0435043d0438044f04200048044204300442043d044b044504200041043e0442044004430434043d0438043a043e043204$$ENDHEX$$
			if	dw_list.object.com_type[ll_row] ='S' or dw_list.object.com_type[ll_row] ='E' then
				//$$HEX15$$1d0435044204200037043404350441044c0420003f043e043b044f042000$$ENDHEX$$"sale_name", $$HEX5$$3504410442044c042000$$ENDHEX$$"mid_name"
				//lds_com.SetItem(ll_r, "entity_name", dw_list.object.sale_name[ll_row])
				lds_com.SetItem(ll_r, "entity_name", dw_list.object.mid_name[ll_row])
				//lds_com.SetItem(ll_r, "entity_id", dw_list.object.entity_id[ll_row])
				lds_com.SetItem(ll_r, "work_date_to", dw_list.object.work_date_to[ll_row])
			end if
			//$$HEX14$$1d04350442044304200042044304420420003f043e043b044f042000$$ENDHEX$$b2b_policy, $$HEX7$$410442043004320438043c042000$$ENDHEX$$0
			IF  dw_list.object.com_type[ll_row] = 'A' THEN
				//IF NVL(dw_list.object.b2b_policy[ll_row], "NO") = "YES" THEN
				//	lds_com.SetItem(ll_r, "b2b", 1)
				//ELSE
				//	lds_com.SetItem(ll_r, "b2b", 0)
				//END IF	
				lds_com.SetItem(ll_r, "b2b", 0)
			ELSE
				lds_com.SetItem(ll_r, "b2b", 0)
			END IF
//$$HEX16$$34043b044f0420003304400443043f043f04380440043e0432043a0438042000$$ENDHEX$$6 ($$HEX12$$3f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$) $$HEX41$$41043e044504400430043d044f0435043c0420003f043e043a0440044b044204380435042000380420003a043e043d04420440043004330435043d0442043004200014043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 20.08.2024 SYBASE-14771
			if li_group = 6 then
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

//$$HEX25$$3f0440043e043204350440043a043804200034043b044f0420003304400443043f043f04380440043e0432043a0438042000$$ENDHEX$$6 ($$HEX12$$3f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$) $$HEX8$$14043e043b0433043e04320420001004$$ENDHEX$$.$$HEX1$$1804$$ENDHEX$$. 29.08.2024 SYBASE-14771
if li_group = 6 and ll_rowcount = 0 then
	if li_check_group_6_sum = 0 then
		ls_error =  '$$HEX47$$1d043504200032044b043104400430043d043e0420003d04380420003e0434043d043e0433043e0420003f043e0441044004350434043d0438043a043004200038043704200041043f044004300432043e0447043d0438043a0430042000$$ENDHEX$$"$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$"!'
	else
		ls_error =  '$$HEX26$$1f043e0441044004350434043d0438043a043804200038043704200041043f044004300432043e0447043d0438043a0430042000$$ENDHEX$$"$$HEX39$$1f043e0441044004350434043d0438043a043804200041042000400430043704340435043b044c043d044b043c0420001a04120420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$" $$HEX43$$3d043504200038043c0435044e044204200034043504390441044204320443044904350433043e042000430441043b043e04320438044f0420003d0430042000340430044204430420003e0442044704350442043004$$ENDHEX$$!'
	end if
	//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
	GOTO ERROR_EXIT
end if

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

//if lb_check_work_date then
//	li_res = uf_check_work_date(ref lds_com)
//	if li_res < 0 then
//		ls_error = "$$HEX31$$1e044804380431043a04300420003f0440043e043204350440043a04380420003404300442044b042000430432043e043b044c043d0435043d0438044f04$$ENDHEX$$."
//		GOTO ERROR_EXIT
//	end if	
//end if
//$$HEX17$$12044b0445043e043404200034043b044f0420003e0442043b04300434043a043804$$ENDHEX$$
//If Handle(GetApplication()) = 0 then return 0

//----------------------------------------------------------------------------------------------------------------
// $$HEX13$$1f0440043e043204350440044f0435043c0420003a043e043b04$$ENDHEX$$-$$HEX21$$32043e0420003e0442043e043104400430043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$
ll_rowcount = lds_com.rowcount() 
if ll_rowcount<= 0 then
	//ls_error = "$$HEX43$$1e04420441044304420441044204320443044e0442042000340430043d043d044b043504200034043b044f04200044043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043e043204$$ENDHEX$$."
	if li_group = 6 then
		ls_error = "$$HEX56$$1e04420441044304420441044204320443044e0442042000340430043d043d044b043504200034043b044f04200044043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043e04320420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$.~r~n" + & 
		"$$HEX86$$1e0442044704350442044b0420003f043e0420003f043e043a0440044b04420438044f043c04200032043e0437043c043e0436043d043e042000410444043e0440043c04380440043e043204300442044c04200042043e043b044c043a043e04200034043b044f0420003f043e0441044004350434043d0438043a043e043204200038043704200041043f04380441043a043004200040043004370440043504480435043d043d044b044504$$ENDHEX$$."
	else
		ls_error = "$$HEX43$$1e04420441044304420441044204320443044e0442042000340430043d043d044b043504200034043b044f04200044043e0440043c04380440043e04320430043d0438044f0420003e0442044704350442043e043204$$ENDHEX$$."
	end if
	GOTO ERROR_EXIT
end if

//sqlca.usp_get_trancount( ld_trancount)

select @@SPID INTO :ll_spid from (select 'One' as 'X') T using sqlca;

// $$HEX24$$270438044104420438043c0420003204400435043c0435043d043d0443044e0420004204300431043b04380446044304$$ENDHEX$$
//DELETE FROM user_commission_for_report WHERE spid = @@SPID using sqlca;
DELETE FROM user_commission_for_report WHERE spid = :ll_spid using sqlca;
IF sqlca.sqlcode <> 0 THEN
	ls_error =  "$$HEX48$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$~r" + sqlca.sqlerrtext
	//sqlca.of_rollback()	-- ROLLBACK $$HEX70$$37043404350441044c0420003104350441043f043e043b043504370435043d042000420430043a0420003a0430043a04200032044b043f043e043b043d044f043b04300441044c0420003f0440043e044104420430044f0420003e043f04350440043004460438044f042000410420003e0434043d043e04390420004204300431043b043804460435043904$$ENDHEX$$. 
	//$$HEX20$$1e043d04300420003b04380431043e04200032044b043f043e043b043d0438043b04300441044c04$$ENDHEX$$, $$HEX8$$3b04380431043e0420003d0435044204$$ENDHEX$$. $$HEX21$$150441043b04380420003f0440043e04380437043e0448043b04300420003e044804380431043a043004$$ENDHEX$$, $$HEX45$$42043e0420003d0438044704350433043e0420004104340435043b0430043d043e0420003d043504200031044b043b043e042000380420003e0442043a04300442044b043204300442044c0420003d0435044704350433043e04$$ENDHEX$$.
	//$$HEX74$$2204400430043d04370430043a04460438044f04200034043b044f04200041043e0432043c043504410442043d043e0433043e04200032044b0432043e043b043d0435043d0438044f04200041043b043504340443044e0449043504390420003e043f043504400430044604380438042000420443044204200042043e043604350420003d04350420003d04430436043d043004$$ENDHEX$$. $$HEX38$$2d044204380420003e043f0435044004300446043804380420003d0435042000370430043204380441044f04420420003e0434043d04300420003e044204200034044004430433043e043904$$ENDHEX$$.
	GOTO ERROR_EXIT
END IF

//sqlca.usp_get_trancount( ld_trancount)

// $$HEX38$$21043e044504400430043d044f0435043c0420003e0442043e043104400430043d043d044b0435042000340430043d043d044b04350420003d04300420004104350440043204350440042000$$ENDHEX$$($$HEX7$$32043e0420003204400435043c04$$ENDHEX$$. $$HEX8$$4204300431043b043804460443042000$$ENDHEX$$user_commission_for_report)
IF lds_com.update(TRUE, TRUE) <> 1 THEN
	ls_error =  "$$HEX48$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$~r" + sqlca.sqlerrtext
	//sqlca.of_rollback()	-- ROLLBACK $$HEX70$$37043404350441044c0420003104350441043f043e043b043504370435043d042000420430043a0420003a0430043a04200032044b043f043e043b043d044f043b04300441044c0420003f0440043e044104420430044f0420003e043f04350440043004460438044f042000410420003e0434043d043e04390420004204300431043b043804460435043904$$ENDHEX$$. 
	//$$HEX20$$1e043d04300420003b04380431043e04200032044b043f043e043b043d0438043b04300441044c04$$ENDHEX$$, $$HEX8$$3b04380431043e0420003d0435044204$$ENDHEX$$. $$HEX21$$150441043b04380420003f0440043e04380437043e0448043b04300420003e044804380431043a043004$$ENDHEX$$, $$HEX45$$42043e0420003d0438044704350433043e0420004104340435043b0430043d043e0420003d043504200031044b043b043e042000380420003e0442043a04300442044b043204300442044c0420003d0435044704350433043e04$$ENDHEX$$.
	GOTO ERROR_EXIT
END IF
// $$HEX21$$170430043a0440044b043204300435043c0420004204400430043d04370430043a04460438044e040900$$ENDHEX$$//$$HEX32$$150441043b0438042000320420003d043004470430043b0435042000440443043d043a0446043804380420003f043e044104420430043204380442044c042000$$ENDHEX$$sqlca.AutoCommit = TRUE, $$HEX23$$42043e0420004104420440043e043a04300420003d0438043604350420003d04350420003d04430436043d043004$$ENDHEX$$.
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
lds_result = CREATE datastore
lds_result.DataObject =  'd_ds_generate_report_result_9490' //$$HEX46$$170430043f04430441043a0430043504420420003f0440043e044604350434044304400443042000410420003304400443043f04380440043e0432043a043e04390420003f043b042000440438043b04380430043b0430043c042000$$ENDHEX$$SYBASE-9491 $$HEX5$$13044304400438043d04$$ENDHEX$$
lds_result.SetTransObject(sqlca)

// $$HEX26$$21043e044504400430043d044f0435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit	//$$HEX39$$2d0442043e04200031044b043b043e0420004104340435043b0430043d043e04200032042000410430043c043e043c0420003d043004470430043b0435042000440443043d043a04460438043804$$ENDHEX$$.
//lb_autocommit = sqlca.AutoCommit
//sqlca.AutoCommit = TRUE

//sqlca.usp_get_trancount( ld_trancount)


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

IF li_group > 0 AND ldc_all_filials = 0 THEN		
	ld_company_id = 0
ELSE
	IF ldc_all_filials = 1 THEN
		IF dw_list.inv_parmlinkage.of_getparmvalue("company_id", la_value) = 1 THEN
			ld_company_id = Dec(la_value)
		END IF
	END IF
END IF

// $$HEX26$$21043e04310441044204320435043d043d043e042000330435043d04350440043004460438044f04200030043a0442043e043204$$ENDHEX$$-$$HEX8$$3e0442044704350442043e0432042000$$ENDHEX$$($$HEX24$$32044b043f043e043b043d044f043504420441044f042000320420003f0440043e044604350434044304400435042000$$ENDHEX$$usp_generate_report_2013 $$HEX4$$34043b044f042000$$ENDHEX$$lds_result (d_ds_generate_report_result)
// $$HEX57$$2204400430043d04370430043a04460438044f0420003e0442043a0440044b04320430043504420441044f04200038042000370430043a0440044b04320430043504420441044f042000320420004504400430043d0438043c043e04390420003f0440043e04460435043404430440043504$$ENDHEX$$.
li_debug = 0
//$$HEX4$$1f04400438042000$$ENDHEX$$li_debug = 0 @spid = 20 $$HEX51$$3f0435044004350434043004510442042000320420003f0440043e0446043504340443044004430420003f044004380437043d0430043a042000370430043f04430441043a04300420003804370420004d0442043e0433043e0420003e043a043d0430042000$$ENDHEX$$"$$HEX14$$1704300433044004430437043a043004200030043a0442043e043204$$ENDHEX$$-$$HEX16$$3e0442044704510442043e04320420003804370420004404300439043b043004$$ENDHEX$$"
//SYBASE-14212 $$HEX10$$2004300437044004300431043e0442043a043004$$ENDHEX$$. $$HEX3$$100418042104$$ENDHEX$$. $$HEX31$$24043e0440043c04380440043e04320430043d0438043504200030043a0442043e04320420003f043e0420003f043e043a0440044b04420438044f043c04$$ENDHEX$$. $$HEX24$$14043e044004300431043e0442043a0430042000110414042000380420003f0440043e04460435043404430440044b04$$ENDHEX$$
//2024-07-02 $$HEX9$$1204200032044b0437043e04320435042000$$ENDHEX$$lds_result.Retrieve $$HEX23$$3d043504200031044b043b04200043043a043004370430043d0420003f043004400430043c043504420440042000$$ENDHEX$$ls_cover_name_list
//ll_rowcount = lds_result.Retrieve(ld_company_id,  li_group, ld_rep_id, ls_user_rep_number, 1, li_flag_external, li_debug, 20)
ll_rowcount = lds_result.Retrieve(ld_company_id,  li_group, ld_rep_id, ls_user_rep_number, 1, li_flag_external, li_debug, 20, ls_cover_name_list)

//execute dbo.usp_generate_report_2013
//@our_subj_id, 			numeric(10, 0)				ld_company_id				-- ID $$HEX21$$3a043e043c043f0430043d043804380420003f043e04200043043c043e043b04470430043d0438044e04$$ENDHEX$$
//@grouping, 				int = 0,                     	li_group						-- $$HEX15$$220438043f0420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$:
//@rep_id, 					numeric(10, 0) = NULL	ld_rep_id						-- ID  $$HEX20$$410443044904350441044204320443044e044904350433043e0420003e0442044704350442043004$$ENDHEX$$, $$HEX30$$320420003a043e0442043e0440044b043904200031044304340443044204200034043e043104300432043b0435043d044b0420001a04120420002000$$ENDHEX$$($$HEX12$$42043e043b044c043a043e04200034043b044f0420002000$$ENDHEX$$@grouping = 0)
//@user_rep_number		varchar(32) = NULL		ls_user_rep_number		-- $$HEX12$$1d043e043c043504400420003e0442044704350442043004$$ENDHEX$$, $$HEX23$$37043004340430043d043d044b04390420003f043e043b044c0437043e0432043004420435043b0435043c042000$$ENDHEX$$($$HEX12$$42043e043b044c043a043e04200034043b044f0420002000$$ENDHEX$$@grouping = 3)
//@include_storno			int = 1						1                 				-- $$HEX43$$3f044004380437043d0430043a042000200032043a043b044e04470435043d0438044f0420003204200030043a0442044b042000410442043e0440043d04380440043e04320430043d043d044b04450420001a041204$$ENDHEX$$
//@flag_external			int = 0                   		li_flag_external				-- $$HEX37$$3f044004380437043d0430043a042000370430043f043e043b043d0435043d0438044f0420003d043e043c043504400430042000380420003404300442044b04200030043a0442043004$$ENDHEX$$. SYBASE-7122 2020-09-29 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 
//@debug 					int = NULL                     0								-- $$HEX5$$20043504360438043c04$$ENDHEX$$: $$HEX8$$3e0442043b04300434043a0438042000$$ENDHEX$$@debug = 1; NULL $$HEX4$$38043b0438042000$$ENDHEX$$0 - $$HEX13$$4004300431043e04470438043904200040043504360438043c04$$ENDHEX$$; 55 - $$HEX32$$3004320442043e043c043004420438044704350441043a0430044f042000330435043d04350440043004460438044f0420003e0442044704510442043e043204$$ENDHEX$$.
//@spid 						int = NULL                     Null							-- $$HEX25$$22043e043b044c043a043e04200034043b044f04200040043504360438043c04300420003e0442043b04300434043a043804$$ENDHEX$$, $$HEX9$$37043d043004470435043d04380435042000$$ENDHEX$$@spid $$HEX37$$3c043e0436043d043e0420003f043504400435043404300442044c042000470435044004350437042000320445043e0434043d043e04390420003f043004400430043c04350442044004$$ENDHEX$$, $$HEX12$$38043d04300447043504200031043504400451043c042000$$ENDHEX$$@@SPID

// -- $$HEX15$$220438043f0420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$:
// --      0  - $$HEX11$$3e044204410443044204410442043204430435044204$$ENDHEX$$, $$HEX30$$32043a043b044e04470435043d0438043504200032042000410443044904350441044204320443044e0449043804390420003e044204470435044204$$ENDHEX$$
// --      1  - $$HEX23$$3304400443043f043f04380440043e0432043a04300420003f043e0420003a043e043c043f0430043d0438043804$$ENDHEX$$, $$HEX10$$3f043e0441044004350434043d0438043a044304$$ENDHEX$$, $$HEX7$$410438044104420435043c043504$$ENDHEX$$, $$HEX16$$32043804340443042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$, $$HEX6$$320430043b044e0442043504$$ENDHEX$$, $$HEX7$$420438043f04430420001a041204$$ENDHEX$$, $$HEX2$$30043304$$ENDHEX$$.$$HEX8$$34043e0433043e0432043e0440044304$$ENDHEX$$
// --      2  - $$HEX23$$3304400443043f043f04380440043e0432043a04300420003f043e0420003a043e043c043f0430043d0438043804$$ENDHEX$$, $$HEX10$$3f043e0441044004350434043d0438043a044304$$ENDHEX$$, $$HEX6$$320430043b044e0442043504$$ENDHEX$$, $$HEX7$$420438043f04430420001a041204$$ENDHEX$$
// --      3  - $$HEX23$$3304400443043f043f04380440043e0432043a04300420003f043e0420003a043e043c043f0430043d0438043804$$ENDHEX$$, $$HEX6$$320430043b044e0442043504$$ENDHEX$$, $$HEX7$$420438043f04430420001a041204$$ENDHEX$$

//"	this.SetValue(""rep_group"", 1, ""$$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$,$$HEX25$$410438044104420435043c0430043c042000380420003a0430043d0430043b0430043c0420003f0440043e04340430043604$$ENDHEX$$~t4"")"
//"	this.SetValue(""rep_group"", 2, ""$$HEX28$$3f043e0420003f043e0441044004350434043d0438043a0430043c042000380420003f043e042000410438044104420435043c0430043c04$$ENDHEX$$~t1"")"
//"	this.SetValue(""rep_group"", 3, ""$$HEX14$$3f043e0420003f043e0441044004350434043d0438043a0430043c04$$ENDHEX$$~t2"")"
//"	///this.SetValue(""rep_group"", 4, ""$$HEX15$$31043504370420003304400443043f043f04380440043e0432043a043804$$ENDHEX$$~t3"") 	// SYBASE-2796 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 20.04.2015 "
//

//@include_storno int = 1                 -- $$HEX43$$3f044004380437043d0430043a042000200032043a043b044e04470435043d0438044f0420003204200030043a0442044b042000410442043e0440043d04380440043e04320430043d043d044b04450420001a041204$$ENDHEX$$

IF sqlca.sqlcode <> 0 THEN
	ls_error =  "$$HEX48$$1e044804380431043a043004200044043e0440043c04380440043e04320430043d0438044f042000340430043d043d044b044504200034043b044f042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$~r" + sqlca.sqlerrtext
	//sqlca.of_rollback()
	//sqlca.AutoCommit = lb_autocommit // $$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
	GOTO ERROR_EXIT
END IF

//$$HEX25$$1f043e04470435043c04430420004d0442043e042000340435043b0430043504420441044f04200037043404350441044c04$$ENDHEX$$, $$HEX25$$300420003d0435042000320420004504400430043d0438043c043e04390420003f0440043e04460435043404430440043504$$ENDHEX$$?
//$$HEX27$$1f0440043e044104420430043204380442044c04200037043d043004470435043d0438044f042000320420003f043e043b044f042000$$ENDHEX$$external_number	= rep_number, external_date = CONVERT(date, create_date) $$HEX8$$4204300431043b04380446044b042000$$ENDHEX$$ais_report
//$$HEX21$$350441043b04380420003204370432043504340435043d04300420003f044204380447043a0430042000$$ENDHEX$$"$$HEX27$$170430043f043e043b043d04380442044c0420003d043e043c04350440042000380420003404300442044304200030043a0442043004$$ENDHEX$$" $$HEX36$$320420003e043a043d043504200032044b0431043e044004300420003304400443043f043f04380440043e0432043a043804200034043b044f0420003e0442044704350442043004$$ENDHEX$$.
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
//DELETE FROM user_commission_for_report WHERE spid = @@SPID using sqlca;
DELETE FROM user_commission_for_report WHERE spid = :ll_spid using sqlca;
sqlca.of_commit()

//$$HEX22$$1f043e043a04300420004d0442043e0420003e04410442043004320438043c04200037043404350441044c04$$ENDHEX$$, $$HEX23$$470442043e0431044b04200040043e0431043e04420420003d043504200041043b043e043c0430043b0441044f04$$ENDHEX$$. $$HEX22$$1f043e0442043e043c0420003f043504400435043d043504410435043c0420003f043e0441043b0435042000$$ENDHEX$$MessageBox
//----------------------------------------------------------------------------------------------------------------------------
// $$HEX23$$1e0442043e04310440043004360435043d0438043504200040043504370443043b044c044204300442043e043204$$ENDHEX$$
//----------------------------------------------------------------------------------------------------------------------------
OpenWithParm ( lwnd_result, lds_result, "w_generate_report_result" )
// Retrieve $$HEX68$$41043f04380441043a04300420001a041204200032044b043f043e043b043d044f043504420441044f04200042043e043b044c043a043e04200034043b044f04200041043b044304470430044f04200041043e043704340430043d0438044f04200045043e0442044f04200031044b0420003e0434043d043e0433043e04200030043a0442043004$$ENDHEX$$-$$HEX6$$3e0442044704350442043004$$ENDHEX$$
// $$HEX10$$17043404350441044c0420003d04350442042000$$ENDHEX$$Retrieve $$HEX9$$41043f04380441043a04300420001a041204$$ENDHEX$$, $$HEX30$$3f0440043e04410442043e0420003f0440043e0441044204300432043b044f044e04420441044f04200037043d043004470435043d0438044f042000$$ENDHEX$$"rep_id" $$HEX2$$38042000$$ENDHEX$$"report_name" $$HEX16$$32042000420435043a044304490438043904200041043f04380441043e043a04$$ENDHEX$$
if ll_rowcount > 0 then 
	//IF lds_result.Find("NOT IsNull(rep_id) ", 1, ll_rowcount) > 0 THEN	cb_filter.post event clicked()
	//----------------------------------------------------------------------------------------------------------------
	//ll_result = uf_generate_report(dw_list,  id_date_from, id_date_to, FALSE)
	long  ll_rep_id
	string ls_report_name
	IF ll_rowcount > 0 THEN
		FOR ll_row = 1 TO dw_list.rowcount()
			ld_com_id = dw_list.GetItemDecimal(ll_row, "com_id")
			SELECT report_name = case when c.rep_id is null then ''
												 else r.rep_number + ' $$HEX3$$3e0442042000$$ENDHEX$$' + convert(varchar(10), r.create_date, 104) +   ' (' + IsNull(rs.rep_state_name, r.rep_state) + ')'
											 end,
					 c.rep_id into :ls_report_name, :ll_rep_id
			FROM ais_commission c left outer join ais_report r ON (c.rep_id = r.rep_id)
					left outer join ais_cat_report_state rs ON (r.rep_state = rs.rep_state_code) /* SYBASE-3333 $$HEX14$$13043e043b043e043204300447043504320430042000150412042000$$ENDHEX$$22.04.2016 */
			WHERE c.com_id = :ld_com_id USING sqlca;
	
			dw_list.SetItem(ll_row, "rep_id", ll_rep_id)
			dw_list.SetItem(ll_row, "report_name", ls_report_name)
			IF nvl(ll_rep_id, 0) > 0 THEN dw_list.SetItem(ll_row, "state", 'R')
		NEXT
		dw_list.ResetUpdate()
	END IF
	
	dw_list.SelectRow(0, FALSE)
	dw_list.SetFilter("")
	dw_list.Filter()
	//return 0
end if

ERROR_EXIT:
// $$HEX16$$150441043b04380420003e044804380431043a043004200031044b043b043004$$ENDHEX$$, $$HEX3$$42043e042000$$ENDHEX$$ls_error $$HEX8$$3d0435043f044304410442043e043504$$ENDHEX$$, $$HEX25$$32044b0432043e04340438043c04200041043e043e043104490435043d043804350420003e04310420004d0442043e043c04$$ENDHEX$$.
//if ls_error <> "" and left(ls_error, len('$$HEX26$$1204400435043c044f04200044043e0440043c04380440043e04320430043d0438044f0420003e04420447043504420430042000$$ENDHEX$$($$HEX3$$410435043a04$$ENDHEX$$.):')) <> '$$HEX26$$1204400435043c044f04200044043e0440043c04380440043e04320430043d0438044f0420003e04420447043504420430042000$$ENDHEX$$($$HEX3$$410435043a04$$ENDHEX$$.):' then MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$",  "$$HEX6$$1e042804180411041a041004$$ENDHEX$$~r" + ls_error)
if ls_error <> "" then 
	MessageBox("$$HEX17$$130435043d04350440043004460438044f0420003e0442044704350442043e043204$$ENDHEX$$",  "$$HEX6$$1e042804180411041a041004$$ENDHEX$$!~r" + ls_error)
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

//$$HEX32$$12043e0441044104420430043d04300432043b0438043204300435043c04200041044204300440043e043504200037043d043004470435043d04380435042000$$ENDHEX$$AutoCommit
sqlca.AutoCommit = lb_autocommit
//sqlca.usp_get_trancount( ld_trancount)

if IsValid(lds_com) then destroy lds_com
if IsValid(lds_result) then destroy lds_result
return 0												
end function

public function string uf_set_update_foundation (string as_old, string as_new, boolean ab_new_first);// SYBASE-18766 $$HEX38$$1a043e044004400435043a044204380440043e0432043a04300420003e0441043d043e04320430043d0438044f04200034043b044f042000380437043c0435043d0435043d04380439042000$$ENDHEX$$ABogachenkov 17.02.2026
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

on w_import_report.create
int iCurrent
call super::create
this.cbx_ignore_date=create cbx_ignore_date
this.cbx_ignore=create cbx_ignore
this.st_process=create st_process
this.st_info=create st_info
this.pb_find_com=create pb_find_com
this.cb_ok=create cb_ok
this.cb_cancel=create cb_cancel
this.cb_unselect=create cb_unselect
this.cb_select=create cb_select
this.pb_xls=create pb_xls
this.dw_list=create dw_list
this.st_file=create st_file
this.st_2=create st_2
this.pb_open=create pb_open
this.pb_editfile=create pb_editfile
this.dw_filter=create dw_filter
this.cb_select_all=create cb_select_all
this.cb_unselect_all=create cb_unselect_all
this.cb_state=create cb_state
this.st_state=create st_state
this.ddlb_state=create ddlb_state
this.ln_1=create ln_1
this.ln_2=create ln_2
this.ln_3=create ln_3
this.ln_4=create ln_4
this.uo_proc=create uo_proc
this.st_bar=create st_bar
this.st_1=create st_1
this.cbx_ignore_original=create cbx_ignore_original
this.cbx_all_base=create cbx_all_base
iCurrent=UpperBound(this.Control)
this.Control[iCurrent+1]=this.cbx_ignore_date
this.Control[iCurrent+2]=this.cbx_ignore
this.Control[iCurrent+3]=this.st_process
this.Control[iCurrent+4]=this.st_info
this.Control[iCurrent+5]=this.pb_find_com
this.Control[iCurrent+6]=this.cb_ok
this.Control[iCurrent+7]=this.cb_cancel
this.Control[iCurrent+8]=this.cb_unselect
this.Control[iCurrent+9]=this.cb_select
this.Control[iCurrent+10]=this.pb_xls
this.Control[iCurrent+11]=this.dw_list
this.Control[iCurrent+12]=this.st_file
this.Control[iCurrent+13]=this.st_2
this.Control[iCurrent+14]=this.pb_open
this.Control[iCurrent+15]=this.pb_editfile
this.Control[iCurrent+16]=this.dw_filter
this.Control[iCurrent+17]=this.cb_select_all
this.Control[iCurrent+18]=this.cb_unselect_all
this.Control[iCurrent+19]=this.cb_state
this.Control[iCurrent+20]=this.st_state
this.Control[iCurrent+21]=this.ddlb_state
this.Control[iCurrent+22]=this.ln_1
this.Control[iCurrent+23]=this.ln_2
this.Control[iCurrent+24]=this.ln_3
this.Control[iCurrent+25]=this.ln_4
this.Control[iCurrent+26]=this.uo_proc
this.Control[iCurrent+27]=this.st_bar
this.Control[iCurrent+28]=this.st_1
this.Control[iCurrent+29]=this.cbx_ignore_original
this.Control[iCurrent+30]=this.cbx_all_base
end on

on w_import_report.destroy
call super::destroy
destroy(this.cbx_ignore_date)
destroy(this.cbx_ignore)
destroy(this.st_process)
destroy(this.st_info)
destroy(this.pb_find_com)
destroy(this.cb_ok)
destroy(this.cb_cancel)
destroy(this.cb_unselect)
destroy(this.cb_select)
destroy(this.pb_xls)
destroy(this.dw_list)
destroy(this.st_file)
destroy(this.st_2)
destroy(this.pb_open)
destroy(this.pb_editfile)
destroy(this.dw_filter)
destroy(this.cb_select_all)
destroy(this.cb_unselect_all)
destroy(this.cb_state)
destroy(this.st_state)
destroy(this.ddlb_state)
destroy(this.ln_1)
destroy(this.ln_2)
destroy(this.ln_3)
destroy(this.ln_4)
destroy(this.uo_proc)
destroy(this.st_bar)
destroy(this.st_1)
destroy(this.cbx_ignore_original)
destroy(this.cbx_all_base)
end on

event mousemove;call super::mousemove;w_frame_ag.SetMicroHelp("")
return 0
end event

event open;call super::open;// Enable the resize service
integer li_right_ignore

//$$HEX8$$14043b044f0420004704350433043e04$$ENDHEX$$, $$HEX11$$3f043e043a04300420003d0435044f0441043d043e04$$ENDHEX$$.
any la_jour_id, la_return_data, la_company_id

//$$HEX26$$14043b044f04200038043d0438044604380430043b043804370430044604380438042000440438043b044c044204400430042000$$ENDHEX$$(dw_filter)
any 	la_value
long 	ll_intermediary_id
string ls_entity_name, ls_info, ls_system
string ls_agent_type	// SYBASE-5543 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2019-06-05  $$HEX10$$1504340438043d044b043904200030043a044204$$ENDHEX$$-$$HEX12$$3e044204470435044204200034043b044f04200024041b04$$ENDHEX$$

ib_show_szgrip = FALSE
sizegrip.Visible = FALSE

of_SetResize (true)

// Specify how the window will be resized
inv_resize.of_Register( dw_list, "ScaletoRight&Bottom" )
inv_resize.of_Register( st_1, "FixedtoRight" )
inv_resize.of_Register( st_process, "FixedtoBottom" )
inv_resize.of_Register( pb_xls, "FixedtoBottom" )
inv_resize.of_Register( cb_select_all, "FixedtoBottom" )
inv_resize.of_Register( cb_unselect_all, "FixedtoBottom" )
inv_resize.of_Register( cb_select, "FixedtoBottom" )
inv_resize.of_Register( cb_unselect, "FixedtoBottom" )
inv_resize.of_Register( st_state, "FixedtoBottom" )			// SYBASE-3020 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 22.07.2016
inv_resize.of_Register( ddlb_state, "FixedtoBottom" )			// SYBASE-3020 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 22.07.2016
inv_resize.of_Register( cb_state, "FixedtoBottom" )			// SYBASE-3020 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 22.07.2016
//inv_resize.of_Register( st_1,  "FixedtoRight&Bottom" )
inv_resize.of_Register( cb_cancel, "FixedtoRight&Bottom" )
inv_resize.of_Register( cb_ok, "FixedtoRight&Bottom" )
inv_resize.of_Register( cbx_ignore, "FixedtoRight" )
inv_resize.of_Register( cbx_ignore_date, "FixedtoRight" )
inv_resize.of_Register( ln_1, "ScaletoRight" )
inv_resize.of_Register( ln_2, "ScaletoRight" )
inv_resize.of_Register( ln_3, "ScaletoRight" )							// SYBASE-3020 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 22.07.2016
inv_resize.of_Register( ln_4, "ScaletoRight" )							// SYBASE-3020 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 22.07.2016
inv_resize.of_Register( pb_open, "FixedtoRight" )	
inv_resize.of_Register( pb_find_com, "FixedtoRight" )
inv_resize.of_Register( pb_editfile, "FixedtoRight" )
inv_resize.of_Register( st_file, "ScaletoRight" )
inv_resize.of_Register( uo_proc,"ScaletoRight" )				// SYBASE-3020 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 22.07.2016
inv_resize.of_Register( st_bar,"ScaletoRight" )				   // SYBASE-3020 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 22.07.2016
inv_resize.of_Register (cbx_ignore_original, "FixedtoRight")
inv_resize.of_Register (cbx_all_base, "FixedtoRight")			// SYBASE-19108  ABogachenkov 10.04.2026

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

SetNull(id_jour_id)
if this.inv_parmlinkage.inv_masterlinkage.of_getparmvalue("jour_id", la_jour_id) =  1 then
	id_jour_id = Dec(la_jour_id)
end if

if this.inv_parmlinkage.inv_masterlinkage.of_getparmvalue("company_id", la_company_id) =  1 then
	id_company_id = Dec(la_company_id)
else
	id_company_id = gd_our_subj_id
end if

IF this.inv_parmlinkage.of_getparmvalue("rep_ds",la_return_data) = 1 THEN
	ids_com = la_return_data
end if
dw_list.inv_parmlinkage.of_setmasterlinkage()
dw_list.post event pfc_Retrieve()

//$$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2019-08-21
	//$$HEX15$$17043004470435043c0420004d0442043e04200037043404350441044c04$$ENDHEX$$? $$HEX30$$180441043f043e043b044c04370443043504420441044f04200042043e043b044c043a043e0420003f043e0420003a043d043e043f043a0435042000$$ENDHEX$$"$$HEX9$$1f0440043e0441043c043e04420440042000$$ENDHEX$$Excel-$$HEX5$$4404300439043b043004$$ENDHEX$$" (pb_editfile), $$HEX22$$3c043e043604350442042000420430043c04200038042000340435043b04300442044c0420004d0442043e04$$ENDHEX$$? 
	// $$HEX10$$1a043e043d043d0435043a04420420003a042000$$ENDHEX$$Excel
	//integer li_rc
	//inv_oleobject = CREATE OLEObject
	//li_rc = inv_oleobject.ConnectToNewObject ( "Excel.Application" )
	//IF li_rc  <>  0 THEN
	//	MessageBox("$$HEX6$$1e044804380431043a043004$$ENDHEX$$", "Error on Connect to Excel application: " + string(li_rc))
	//	DESTROY(inv_oleobject)
	//	this.post event pfc_close()
	//	return -1
	//END IF
//$$HEX15$$1a043e043d04350446042000380437043c0435043d0435043d0438044f04$$ENDHEX$$. 

//ddlb_state.SelectItem(1)
//ddlb_select.SelectItem(1)

is_path = 'c:\*.xls'
is_file = ''
pb_open.post event clicked()

//set initial focus on the datawindow control
//dw_filter.post event ue_display()

//$$HEX27$$1e043f0440043504340435043b0438043c0420003f043004400430043c043504420440044b042000440438043b044c04420440043004$$ENDHEX$$,  
//$$HEX27$$3f04350440043504340430043d043d044b0435042000380437042000440438043b044c0442044004300420003e043a043d0430042000$$ENDHEX$$"$$HEX26$$12043e0437043d0430043304400430043604340435043d043804350420003f043e0441044004350434043d0438043a043e043204$$ENDHEX$$" 
//$$HEX10$$3f043e0420003a043d043e043f043a0435042000$$ENDHEX$$"$$HEX18$$170430043304400443043704380442044c0420003804370420004404300439043b043004$$ENDHEX$$" (cb_import_act)

//$$HEX24$$2d0442043e0420003b043e043a0430043b044c043d044b04350420003f043504400435043c0435043d043d044b043504$$ENDHEX$$
//long 	ll_intermediary_id
//string ls_entity_name, ls_info, ls_system

//$$HEX6$$100420004d04420438042000$$ENDHEX$$Instance $$HEX10$$3f043504400435043c0435043d043d044b043504$$ENDHEX$$
//decimal		id_jour_id, id_company_id
//datastore 	ids_com
//string 		is_path, is_file
//oleobject		inv_oleobject
//datetime id_date_from, id_date_to
//string is_com_type
//long il_flag_official,  il_entity_id

dw_filter.Retrieve()

IF IsVAlid(this.inv_parmlinkage) THEN
	IF this.inv_parmlinkage.of_getparmvalue("com_type", la_value) = 1 THEN is_com_type = string(la_value)
	IF this.inv_parmlinkage.of_getparmvalue("flag_official", la_value) = 1 THEN il_flag_official = Long(la_value)
	IF this.inv_parmlinkage.of_getparmvalue("date_from", la_value) = 1 THEN id_date_from= DateTime(Date(la_value))
	IF this.inv_parmlinkage.of_getparmvalue("date_to", la_value) = 1 THEN id_date_to = DateTime(Date(la_value))
	IF this.inv_parmlinkage.of_getparmvalue("system", la_value) = 1 THEN ls_system =  string(la_value)
	// SYBASE-5543 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2019-06-05  $$HEX10$$1504340438043d044b043904200030043a044204$$ENDHEX$$-$$HEX12$$3e044204470435044204200034043b044f04200024041b04$$ENDHEX$$, $$HEX17$$34043e0431043004320438043b0420003f043004400430043c043504420440042000$$ENDHEX$$"agent_type"
	IF this.inv_parmlinkage.of_getparmvalue("agent_type", la_value) = 1 THEN ls_agent_type =  string(la_value)

	ls_info = '$$HEX9$$1f043504400438043e043404200041042000$$ENDHEX$$' + string(id_date_from, 'dd.mm.yyyy') + ' $$HEX3$$3f043e042000$$ENDHEX$$' + string(id_date_to, 'dd.mm.yyyy') + ', ' 
	
	IF is_com_type = 'A' THEN
		IF this.inv_parmlinkage.of_getparmvalue("agent_id", la_value) = 1 THEN ll_intermediary_id = Long(la_value)
		ls_info = ls_info + '$$HEX5$$1004330435043d044204$$ENDHEX$$'
	ELSEIF is_com_type = 'B' THEN
		IF this.inv_parmlinkage.of_getparmvalue("broker_id", la_value) = 1 THEN ll_intermediary_id = Long(la_value)
		ls_info = ls_info + '$$HEX6$$110440043e043a0435044004$$ENDHEX$$'
	ELSEIF is_com_type = 'S'  or is_com_type = 'E'   THEN
		is_com_type = 'S'
		IF this.inv_parmlinkage.of_getparmvalue("sale_id", la_value) = 1 THEN ll_intermediary_id = Long(la_value)
		ls_info = ls_info + '$$HEX8$$1f0440043e0434043004320435044604$$ENDHEX$$'
	ELSE
		ll_intermediary_id = -1
	END IF
	
	IF is_com_type <> 'S' THEN 
		IF nvl(il_flag_official, 0) = 1 then ls_info = ls_info + ' $$HEX13$$3d0435043e04440438044604380430043b044c043d044b043904$$ENDHEX$$'
		IF nvl(il_flag_official, 0) = 3 then ls_info = ls_info + '-$$HEX11$$3a043e043d04410443043b044c04420430043d044204$$ENDHEX$$'
	END IF
	
	IF nvl(ll_intermediary_id, 0) > 0 THEN
		SELECT max(ed.entity_name), max(e.entity_id) into :ls_entity_name, :il_entity_id
		from ais_entity_external ee, ais_entity e, ais_entity_data ed
		where ee.external_id = :ll_intermediary_id  and e.entity_id = ee.entity_id and ed.entity_id = e.entity_id and ed.date_to is null
		  and (ee.external_type = :is_com_type or (ee.external_type in ('S', 'E') and :is_com_type in ('S', 'E')))
		  and ((ee.ext_system_id = 3 and :is_com_type in ('S', 'E')) or (ee.ext_system_id = 4 and :is_com_type in ('A', 'B')) )
		using sqlca;
		IF nvl(il_entity_id, -1) > 0 THEN
			ls_info = ls_info + ': ' + ls_entity_name + ', entity_id = ' + string(il_entity_id)
		END IF
	END IF
		
	st_info.Text = ls_info
		
	dw_filter.object.date_from[1] = id_date_from
	dw_filter.object.date_to[1] = id_date_to
	dw_filter.object.com_type[1] = is_com_type
	dw_filter.object.flag_official[1] = il_flag_official
	dw_filter.object.system[1] = ls_system
	// SYBASE-5543 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2019-06-05  $$HEX10$$1504340438043d044b043904200030043a044204$$ENDHEX$$-$$HEX12$$3e044204470435044204200034043b044f04200024041b04$$ENDHEX$$
	dw_filter.object.agent_type[1] = ls_agent_type

	//$$HEX34$$370430043404300451043c04200041043f04380441043e043a0420003f043e043404420438043f043e04320420003f043e0441044004350434043d0438043a0430042000$$ENDHEX$$
	dw_filter.ClearValues("agent_type")
		
	if string(nvl(is_com_type, '')) = 'B' then
		dw_filter.SetValue("agent_type", 1, "$$HEX3$$320441043504$$ENDHEX$$~t")
		dw_filter.SetValue("agent_type", 2, "$$HEX2$$2e041b04$$ENDHEX$$~t$$HEX2$$2e041b04$$ENDHEX$$")
		dw_filter.SetValue("agent_type", 3, "$$HEX5$$1f0411041e042e041b04$$ENDHEX$$~t$$HEX5$$1f0411041e042e041b04$$ENDHEX$$")
		dw_filter.SetValue("agent_type", 4, "$$HEX7$$4404380437043b04380446043e04$$ENDHEX$$~t$$HEX7$$4404380437043b04380446043e04$$ENDHEX$$")
	else
		dw_filter.SetValue("agent_type", 1, "$$HEX3$$320441043504$$ENDHEX$$~t")
		dw_filter.SetValue("agent_type", 2, "$$HEX5$$1f0411041e042e041b04$$ENDHEX$$~t$$HEX5$$1f0411041e042e041b04$$ENDHEX$$")
		dw_filter.SetValue("agent_type", 3, "$$HEX7$$4404380437043b04380446043e04$$ENDHEX$$~t$$HEX7$$4404380437043b04380446043e04$$ENDHEX$$")
	end if 

	dw_filter.ResetUpdate()
	
	if gnv_app.ib_cb_audit then
		dw_filter.object.com_type[1] ='A'
		dw_filter.object.flag_official[1] =0
		cb_ok.visible = false
		dw_filter.Modify('com_type.Values="$$HEX6$$3004330435043d0442040900$$ENDHEX$$A/$$HEX7$$310440043e043a04350440040900$$ENDHEX$$B/"')
		dw_filter.Modify('flag_official.Values="$$HEX22$$3e04440438044604380430043b044c043d044b04390420003f043e0441044004350434043d0438043a040900$$ENDHEX$$0/"')
		ddlb_state.visible = false
		st_state.visible = false
		cb_state.visible = false
	end if	

END IF

end event

event closequery;call super::closequery;IF ib_run_shared THEN
	MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX24$$1d04350432043e0437043c043e0436043d043e042000370430043a0440044b0442044c0420003e043a043d043e042000$$ENDHEX$$- $$HEX32$$3804340435044204200032044b043f043e043b043d0435043d0438043504200044043e043d043e0432043e04390420003e043f04350440043004460438043804$$ENDHEX$$")
	RETURN 1
ELSE
	RETURN 0
END IF
	
end event

type sizegrip from w_response_resize`sizegrip within w_import_report
end type

type cbx_ignore_date from checkbox within w_import_report
integer x = 3218
integer y = 232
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

type cbx_ignore from checkbox within w_import_report
integer x = 3218
integer y = 152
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

type st_process from statictext within w_import_report
boolean visible = false
integer x = 2318
integer y = 872
integer width = 1792
integer height = 64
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

type st_info from statictext within w_import_report
integer x = 46
integer y = 424
integer width = 3141
integer height = 136
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 8388608
long backcolor = 67108864
boolean focusrectangle = false
end type

type pb_find_com from u_pb within w_import_report
string tag = "$$HEX35$$1f043e043b0443044704380442044c0420003a043e043c043804410441043804380420003f043e04200041043f04380441043a04430420003f043e043b04380441043e043204$$ENDHEX$$"
integer x = 3845
integer y = 20
integer width = 101
integer height = 88
integer taborder = 20
string text = ""
string picturename = "Custom079!"
string powertiptext = "$$HEX35$$1f043e043b0443044704380442044c0420003a043e043c043804410441043804380420003f043e04200041043f04380441043a04430420003f043e043b04380441043e043204$$ENDHEX$$"
end type

event clicked;call super::clicked;window	lw_parent
blob		lblb_data
string		ls_error

SetPointer(HourGlass!)

 this.of_GetPArentWindow (lw_parent)

IF  uo_proc.event OpenShared(uo_proc.is_shared_name, "GENERATION_REPORT_FIND_COM", lw_parent, ls_error) < 0 THEN 
	MEssageBox("$$HEX6$$1e044804380431043a043004$$ENDHEX$$", ls_error)
	uo_proc.post event CloseShared()
	return 0
END IF

uo_proc.event SetConnectionParm( sqlca.ServerName, sqlca.Database, sqlca)


 lblb_data = BLOB("")
 dw_list.ResetUpdate()
 dw_list.GetFullState(lblb_data)			//$$HEX24$$270438044204300435043c0420003f043e043b043d044b0435042000340430043d043d044b0435042000380437042000$$ENDHEX$$dw_list $$HEX2$$32042000$$ENDHEX$$blob.
 
// $$HEX30$$1f043004400430043c043504420440044b04200034043b044f0420003f043e04380441043a04300420003a043e043c04380441044104380439042000$$ENDHEX$$- $$HEX31$$3f043e043b0443044704300435043c042000380437042000440438043b044c0442044004300420004d0442043e0433043e0420003e043a043d0430042000$$ENDHEX$$($$HEX15$$3804450420003c043e0436043d043e0420003c0435043d044f0442044c04$$ENDHEX$$!)
dw_filter.AcceptText()

uo_proc.inv_callback.ia_param[1] = dw_filter.object.system[1]
uo_proc.inv_callback.ia_param[2] = dw_filter.object.date_from[1]
uo_proc.inv_callback.ia_param[3] = dw_filter.object.date_to[1]
uo_proc.inv_callback.ia_param[4] = dw_filter.object.com_type[1]
uo_proc.inv_callback.ia_param[5] = dw_filter.object.com_payment_type_id[1]
uo_proc.inv_callback.ia_param[6] = dw_filter.object.all_flag[1]
IF dw_filter.object.com_type[1] = 'S' or dw_filter.object.com_type[1] = 'P' THEN
	uo_proc.inv_callback.ia_param[7] = -1
ELSE
	uo_proc.inv_callback.ia_param[7] = dw_filter.object.flag_official[1]
END IF
uo_proc.inv_callback.ia_param[8] = il_entity_id
  
uo_proc.inv_callback.ia_param[9] = dw_list.DataObject		//d_import_report_com_from_file
uo_proc.inv_callback.ia_param[10] = lblb_data
// SYBASE-5543 $$HEX10$$21043504400434044e043a043e04320420001004$$ENDHEX$$. $$HEX1$$1804$$ENDHEX$$. 2019-06-05  $$HEX10$$1504340438043d044b043904200030043a044204$$ENDHEX$$-$$HEX12$$3e044204470435044204200034043b044f04200024041b04$$ENDHEX$$, $$HEX17$$34043e0431043004320438043b0420003f043004400430043c043504420440042000$$ENDHEX$$"agent_type"
//$$HEX21$$14043e043104300432043b0435043d043d044b04390420003f043004400430043c043504420440042000$$ENDHEX$$"agent_type" $$HEX32$$3d043504200043044704300441044204320443043504420420003f044004380420003f043e04380441043a04350420003a043e043c0438044104410438043904$$ENDHEX$$, $$HEX36$$3e043d0420003104430434043504420420003d044304360435043d0420003f04400438042000330435043d0435044004300446043804380420003e0442044704350442043e043204$$ENDHEX$$! 
ib_run_shared = TRUE
uf_set_enabled(FALSE)
   
uo_proc.event Start()


return 0



//-------------------------------------------------------------------------------------------------------------------
//		SYBASE-3020 $$HEX11$$120441043504200041044204300440043e0439042000$$ENDHEX$$- $$HEX14$$370430043a043e043c043c0435043d0442043004400435043d043e04$$ENDHEX$$
//-------------------------------------------------------------------------------------------------------------------
//
//long ll_row, ll_res, ll_rowcount, ll_r, ll_com_id, ll_entity_id, ll_flag_official, ll_count, ll_com_pay_type_id
//string ls_sql, ls_com_type, ls_policy_number, ls_info, ls_begin_date, ls_system, ls_sys_name
//datastore lds_com, lds_com_policy, lds_com_info
//datetime ld_date_from, ld_date_to
//ulong lu_timing
//int ll_all_com
//
//ll_rowcount = dw_list.rowcount()
//SetPointer(HourGlass!)
//	
//	
//dw_filter.AcceptText()
//ll_all_com = dw_filter.object.all_flag[1]
//ls_system = dw_filter.object.system[1]
//ld_date_from = dw_filter.object.date_from[1]
//ld_date_to = dw_filter.object.date_to[1]
//ls_com_type = dw_filter.object.com_type[1]
//ll_com_pay_type_id  = dw_filter.object.com_pay_type_id[1]   // SYBASE-3020 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 22.07.2016
//IF ls_com_type = 'S' or ls_com_type = 'P' THEN
//	ll_flag_official = -1
//ELSE
//	ll_flag_official = dw_filter.object.flag_official[1]
//END IF
//
//lu_timing = CPU()
//
//// $$HEX36$$200430043d043504350420003e0442043e043104400430043d043d044b0435042000370430043f04380441043804200041043e044504400430043d044f0435043c04200032042000$$ENDHEX$$datastore lds_com
//lds_com = CREATE datastore
//lds_com.DataObject = dw_list.DataObject
//
//lds_com_info = CREATE datastore
//lds_com_info.DataObject = "d_ds_com_info"
//lds_com_info.SetTransObject(sqlca)
//
//lds_com_policy = CREATE datastore
//lds_com_policy.DataObject = "d_ds_com_by_policy_sp"
//lds_com_policy.SetTransObject(sqlca)
//
//dw_list.SetFilter("marked = 1")
//dw_list.Filter()
//
//dw_list.RowsCopy(1, dw_list.rowcount(), Primary!, lds_com, 1, Primary!)
//
//dw_list.SetFilter("")
//dw_list.Filter()
//ll_count = 0
//
//
//sqlca.Autocommit = TRUE
//
//dw_list.SetRedraw(FALSE)
//st_process.SetRedraw(TRUE)
//
//FOR ll_row = 1 TO dw_list.rowcount()
//	
//	IF nvl(dw_list.GEtItemDecimal(ll_row, "marked"), 0) = 1 THEN CONTINUE
//	
//	ll_com_id = dw_list.GEtItemDecimal(ll_row, "com_id")
//	ls_policy_number = dw_list.GetItemString(ll_row, "num_agreement")
//	ls_sys_name = NVL(dw_list.GetItemString(ll_row, "system"), '?')
//	IF ls_sys_name <> 'AVT' and ls_sys_name <> 'GIS' and ls_sys_name <> 'LIS' and ls_sys_name <> 'MIS' and ls_sys_name <> 'TIM' THEN ls_sys_name = ls_system
//	
//	
//	ll_count = ll_count + 1
//	st_process.Text = string(ll_count) +'. ' + ls_policy_number + ', com_id= ' + string(nvl(ll_com_id, -1) )
//	
//	// $$HEX32$$21043d043004470430043b04300420003f043e042000410443044904350441044204320443044e0449043504390420003a043e043c0438044104410438043804$$ENDHEX$$
//	IF nvl(ll_com_id, -1) > 0 then
//		ll_rowcount = lds_com_info.Retrieve(ll_com_id)
//		IF ll_rowcount >= 1 then
//			IF lds_com_info.RowsCopy(1, ll_rowcount, Primary!, dw_list, ll_row, Primary!) = 1 THEN
//				ll_row = ll_row + ll_rowcount -1
//				dw_list.DeleteRow(ll_row +1) 
//			END IF
//		else
//			ll_r = dw_list.InsertRow(ll_row)
//			IF ll_r > 0 THEN
//				dw_list.SetItem(ll_row, "num_agreement", ls_policy_number)
//				dw_list.SetItem(ll_row, "system", '?')
//				dw_list.DeleteRow(ll_row + 1)
//			END IF
//		end if
//		
//	// $$HEX22$$220435043f04350440044c0420003804490435043c0420003f043e0420003f043e043b043804410443040900$$ENDHEX$$
//	ELSE
//		ll_rowcount = lds_com_policy.Retrieve(ls_policy_number, ls_sys_name, -1, ld_date_from, ld_date_to, ls_com_type, ll_flag_official, ll_all_com, ll_com_pay_type_id) // SYBASE-3020 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 22.07.2016. $$HEX12$$14043e043104300432043b0435043d0420003f0430044004$$ENDHEX$$.ll_com_pay_type_id
// 		
//		
//		IF ll_rowcount >= 1 then
//			// $$HEX16$$1f0440043e043204350440043a0430042000340430043d043d044b0445042000$$ENDHEX$$($$HEX9$$3f043e0441044004350434043d0438043a04$$ENDHEX$$, $$HEX2$$30043304$$ENDHEX$$.$$HEX7$$34043e0433043e0432043e044004$$ENDHEX$$, $$HEX16$$34043004420430042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$)
//			FOR ll_r = 1 to  ll_rowcount  
//				ls_info = nvl(lds_com_policy.getItemString(ll_r, "info"), "")
//				IF nvl(lds_com_policy.GetItemDecimal(ll_r, "entity_id"), -1) <> nvl(il_entity_id, 0) THEN
//					IF nvl(lds_com_policy.GetItemDecimal(ll_r, "entity_id"), -1)  <= 0 THEN
//						ls_info = TRIM(ls_info + " $$HEX28$$1f043e0441044004350434043d0438043a0420003d0435042000410438043d04450440043e043d0438043704380440043e04320430043d04$$ENDHEX$$. ")
//					ELSEIF nvl(il_entity_id, 0) > 0 THEN
//						ls_info = TRIM(ls_info + " $$HEX16$$14044004430433043e04390420003f043e0441044004350434043d0438043a04$$ENDHEX$$. ")
//					END IF
//				END IF
//				IF nvl(lds_com_policy.GetItemDecimal(ll_r, "ag_id"), -1)  <= 0 THEN
//					ls_info = TRIM(ls_info + " $$HEX6$$1d0435044204200030043304$$ENDHEX$$.$$HEX8$$34043e0433043e0432043e0440043004$$ENDHEX$$. ")
//				END IF
//				ls_begin_date =  nvl(lds_com_policy.GetItemString(ll_r, "begin_date"), "1900-01-01") 
//				IF Date(MID(ls_begin_date, 7) + '-' + MID(ls_begin_date, 4, 2) + '-' + MID(ls_begin_date, 1, 2)) > Today() THEN
//					ls_info = TRIM(ls_info + " $$HEX28$$14043e0433043e0432043e04400420003d04350420003d043004470430043b0420003404350439044104420432043e043204300442044c04$$ENDHEX$$. ")
//				END IF
//				lds_com_policy.SetItem(ll_r, "info", ls_info) 
//			NEXT
//			lds_com_policy.AcceptText()
//			// $$HEX14$$1a043e043f04380440043e04320430043d0438043504200032042000$$ENDHEX$$dw_list
//			IF lds_com_policy.RowsCopy(1, ll_rowcount, Primary!, dw_list, ll_row, Primary!) = 1 THEN
//				ll_row = ll_row + ll_rowcount -1
//				dw_list.DeleteRow(ll_row +1) 
//			END IF
//		END IF
//
//	END IF
//NEXT
//
//
//sqlca.Autocommit = FALSE
//
//dw_list.SetRedraw(TRUE)
//
//st_process.Text = '$$HEX18$$1e0431044004300431043e04420430043d043e042000370430043f043804410435043904$$ENDHEX$$:' + string(ll_count) +'. $$HEX16$$1204400435043c044f04200032044b043f043e043b043d0435043d0438044f04$$ENDHEX$$: ' + string(CPU() - lu_timing) 
//
////MEssageBox("Timing", string(CPU() - lu_timing))
//
//
//dw_list.ResetUpdate()
//
//
end event

type cb_ok from u_cb_cancel within w_import_report
string tag = "$$HEX49$$12043a043b044e044704380442044c042000370430043f043804410438042000320420003604430440043d0430043b042000380437043c0435043d0435043d0438043904200038042000370430043a0440044b0442044c0420003e043a043d043e04$$ENDHEX$$"
integer x = 3182
integer y = 1972
integer width = 571
integer height = 96
integer taborder = 40
string text = "$$HEX16$$130435043d04350440043004460438044f0420003e0442044704350442043004$$ENDHEX$$"
end type

event clicked;return uf_generate_report()

//$$HEX21$$12044104510420003d04380436043d043504350420003e0442043a043b044e044704300435043c042000$$ENDHEX$$
/*
long 		ll_row, ll_r, ll_marked, ll_result, ll_rep_id, ll_rowcount
decimal	ld_com_id
string		ls_error, ls_com_type, ls_flag_correct, ls_role_expression, ls_state, ls_report_name
long i 
decimal 	ld_os_policy_id, ld_ais_policy_id, ld_premium_id, ld_coll_id,  ld_rep_id
string		ls_system, ls_num_agreement,  ls_rep_number, ls_num_agr, ls_filter, ls_begin_date
datetime ld_create_date
boolean	lb_ok
boolean lb_check_work_date


if MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX60$$12044b0420003404350439044104420432043804420435043b044c043d043e04200045043e044204380442043504200032043a043b044e044704380442044c04200032044104350420003e0442043c043504470435043d043d044b04350420004104420440043e043a04380420003204200030043a044204$$ENDHEX$$-$$HEX5$$3e044204470435044204$$ENDHEX$$?", Question!, YEsNo!) <> 1 then
	return 0
end if

ls_filter = dw_list.Describe("Dataobject.Table.Filter")
dw_list.SetFilter("If(IsNull(marked),0, marked) = 1")
dw_list.Filter()
ll_result = 0

IF dw_list.rowcount() <= 0 THEN
	MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX22$$1d043504420420003e0442043c043504470435043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$")
	
	dw_list.SetFilter(ls_filter)
	dw_list.Filter()
	return 0
END IF

FOR ll_row = 1 TO dw_list.rowcount()
	ld_com_id = dw_list.GetItemDecimal(ll_row, "com_id")
	ls_state = nvl(dw_list.GEtItemString(ll_row, "state"), "N")
	if dw_list.GEtItemString(ll_row, "com_type") = 'S' or  dw_list.GEtItemString(ll_row, "com_type") = 'E' then lb_check_work_date = true
		
	IF nvl(dw_list.GetItemDecimal(ll_row, "rep_id"), 0) > 0 THEN CONTINUE
	IF ls_state <> 'A' THEN
		// $$HEX25$$1f0440043e043204350440043a04300420003d043004200031043b043e043a04380440043e0432043a04430420001a041204$$ENDHEX$$
		IF nvl(dw_list.GEtItemString(ll_row, "com_blocked"), "N") = 'Y' THEN 
			IF MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX32$$12043a043b044e04470435043d043804350420001a0412042000320420003e04420447043504420420003d04350432043e0437043c043e0436043d043e042000$$ENDHEX$$- $$HEX27$$3d043504200041043d044f04420430042000330430043b043a043004200030043d043404350440044004300439044204350440043004$$ENDHEX$$.~r~r$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?", Question!, YesNo!) <> 1 THEN
				return 0
			END IF
			CONTINUE
		END IF
		// $$HEX34$$1f0440043e043204350440043a04300420003d04300420003e043f0440043504340435043b0435043d043804350420003f043e0441044004350434043d0438043a043004$$ENDHEX$$
		IF nvl(dw_list.GEtItemDecimal(ll_row, "intermediary_id"), -1) <= 0 THEN 
			IF MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX32$$12043a043b044e04470435043d043804350420001a0412042000320420003e04420447043504420420003d04350432043e0437043c043e0436043d043e042000$$ENDHEX$$- $$HEX28$$3f043e0441044004350434043d0438043a0420003d0435042000410438043d04450440043e043d0438043704380440043e04320430043d04$$ENDHEX$$.~r~r$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?", Question!, YesNo!) <> 1 THEN
				return 0
			END IF
			CONTINUE
		END IF
		// $$HEX25$$1f0440043e043204350440043a04300420003d04300420003d0430043b04380447043804350420003004330435043d044204$$ENDHEX$$.$$HEX8$$34043e0433043e0432043e0440043004$$ENDHEX$$
		IF dw_list.GEtItemString(ll_row, "com_type") <> 'S' and nvl(dw_list.GEtItemDecimal(ll_row, "ag_id"), 0) <= 0 and not cbx_ignore.checked THEN 
			IF MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX32$$12043a043b044e04470435043d043804350420001a0412042000320420003e04420447043504420420003d04350432043e0437043c043e0436043d043e042000$$ENDHEX$$- $$HEX36$$3d0435044204200034043504390441044204320443044e044904350433043e0420003004330435043d04420441043a043e0433043e04200034043e0433043e0432043e0440043004$$ENDHEX$$.~r~r$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?", Question!, YesNo!) <> 1 THEN
				return 0
			END IF
			CONTINUE
		END IF
		
		// $$HEX23$$1f0440043e043204350440043a04300420003d0430042000340430044204430420003d043004470430043b043004$$ENDHEX$$
		ls_begin_date = nvl(dw_list.GEtItemString(ll_row, "begin_date"), '01-01-2300')
		ls_begin_date = MID(ls_begin_date, 7, 4) + '-' + MID(ls_begin_date, 4, 2) + '-' + MID(ls_begin_date, 1, 2) 
		
		IF ISDate(ls_begin_date) and not cbx_ignore_date.checked THEN
		
			IF Date(ls_begin_date) > Today() THEN 
				IF MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX32$$12043a043b044e04470435043d043804350420001a0412042000320420003e04420447043504420420003d04350432043e0437043c043e0436043d043e042000$$ENDHEX$$- $$HEX29$$3d04350420003d0430044104420443043f0438043b043004200034043004420430042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$.~r~r$$HEX21$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d0438043504$$ENDHEX$$?", Question!, YesNo!) <> 1 THEN
					return 0
				END IF
				CONTINUE
			END IF
		END IF
		
		// $$HEX15$$21043c0435043d0430042000410442043004420443044104300420002000$$ENDHEX$$// SYBASE-3020 $$HEX9$$14043e043104300432043b0435043d042000$$ENDHEX$$update_user
		UPDATE ais_commission set state = 'A', update_user = suser_name() where com_id = :ld_com_id and rep_id is null USING sqlca;
		IF sqlca.sqlcode <> 0 THEN
			sqlca.of_rollback()
			MEssageBox("", "$$HEX20$$1e044804380431043a043004200041043c0435043d044b0420004104420430044204430441043004$$ENDHEX$$")
			return -1
		END IF
		sqlca.of_commit()
		dw_list.SetItem(ll_row, "State", "A")
	END IF
	
	dw_list.SelectRow(ll_row, TRUE)
	
NEXT
dw_list.AcceptText()
dw_list.ResetUpdate()
//----------------------------------------------------------------------------------------------------------------
// SYBASE-4860 $$HEX56$$14043e043104300432043b0435043d043804350420003c043504450430043d04380437043c043004200032044b0432043e043404300420003e044804380431043e043a0420003f04400438042000330435043d0435044004300446043804380420003e04420447043504420430042000$$ENDHEX$$($$HEX26$$34043004420430042000430432043e043b044c043d0435043d0438044f04200041043e0442044004430434043d0438043a043004$$ENDHEX$$) $$HEX10$$110443043b04330430043a043e04320420001204$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 24.05.2018 $$HEX1$$3304$$ENDHEX$$.
//$$HEX52$$1f0440043e043204350440044f0435043c0420003d0430043b0438044704380435042000430432043e043b0435043d043d044b044504200041043e0442044004430434043d0438043a043e0432042000380420003f0440043e0434043004320446043e0432040900$$ENDHEX$$
//$$HEX26$$1f043e04200040043504370443043b044c0442043004420430043c0420004304340430043b044f0435043c042000380437042000$$ENDHEX$$ds $$HEX21$$34043b044f04200041043e043704340430043d0438044f0420003a043e043c0438044104410438043904$$ENDHEX$$
//----------------------------------------------------------------------------------------------------------------

if lb_check_work_date then
	ll_result = uf_check_work_date(ref dw_list)
	if ll_result < 0 then
		MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX31$$1e044804380431043a04300420003f0440043e043204350440043a04380420003404300442044b042000430432043e043b044c043d0435043d0438044f04$$ENDHEX$$")
		
		return 0
	end if	
end if



ls_filter = dw_list.Describe("Dataobject.Table.Filter")
dw_list.SetFilter("If(IsNull(marked),0, marked) = 1")
dw_list.Filter()
ll_result = 0

IF dw_list.rowcount() <= 0 THEN
	MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX22$$1d043504420420003e0442043c043504470435043d043d044b0445042000370430043f043804410435043904$$ENDHEX$$")
	
	dw_list.SetFilter('')
	dw_list.Filter()
	return 0
END IF
	dw_list.SetFilter('')
	dw_list.Filter()
ll_rowcount  = dw_list.rowcount()
dw_list.SelectRow(0, false)
for i = 1 to ll_rowcount
 	if nvl(dw_list.object.marked[i],0) = 1 then dw_list.SelectRow(i, TRUE)
next
dw_list.AcceptText()
dw_list.ResetUpdate()
//$$HEX17$$12044b0445043e043404200034043b044f0420003e0442043b04300434043a043804$$ENDHEX$$
//If Handle(GetApplication()) = 0 then return 0
//----------------------------------------------------------------------------------------------------------------
//ll_result = uf_generate_report(dw_list,  id_date_from, id_date_to, FALSE)

IF ll_result > 0 THEN
	FOR ll_row = 1 TO dw_list.rowcount()
		ld_com_id = dw_list.GetItemDecimal(ll_row, "com_id")
		SELECT report_name = case when c.rep_id is null then ''
											 else r.rep_number + ' $$HEX3$$3e0442042000$$ENDHEX$$' + convert(varchar(10), r.create_date, 104) +   ' (' + IsNull(rs.rep_state_name, r.rep_state) + ')'
										 end,
				 c.rep_id into :ls_report_name, :ll_rep_id
		FROM ais_commission c left outer join ais_report r ON (c.rep_id = r.rep_id)
				left outer join ais_cat_report_state rs ON (r.rep_state = rs.rep_state_code) /* SYBASE-3333 $$HEX14$$13043e043b043e043204300447043504320430042000150412042000$$ENDHEX$$22.04.2016 */
		WHERE c.com_id = :ld_com_id USING sqlca;

		dw_list.SetItem(ll_row, "rep_id", ll_rep_id)
		dw_list.SetItem(ll_row, "report_name", ls_report_name)
		IF nvl(ll_rep_id, 0) > 0 THEN dw_list.SetItem(ll_row, "state", 'R')
	NEXT
	dw_list.ResetUpdate()
END IF

dw_list.SelectRow(0, FALSE)


dw_list.SetFilter("")
dw_list.Filter()

return 0
*/
end event

type cb_cancel from u_cb_cancel within w_import_report
string tag = "$$HEX35$$170430043a0440044b0442044c0420003e043a043d043e042000310435043704200032043d043504410435043d0438044f042000380437043c0435043d0435043d0438043904$$ENDHEX$$"
integer x = 3776
integer y = 1972
integer width = 302
integer height = 96
integer taborder = 50
end type

type cb_unselect from u_cb within w_import_report
string tag = "$$HEX23$$21043d044f0442044c0420003e0442043c04350442043a043804200041042000370430043f043804410435043904$$ENDHEX$$"
integer x = 878
integer y = 1972
integer width = 494
integer height = 96
integer taborder = 40
string text = "$$HEX14$$1e0442043c0435043d04380442044c04200032044b0431043e044004$$ENDHEX$$"
end type

event clicked;call super::clicked;RETURN uf_set_marked(FALSE)
end event

type cb_select from u_cb within w_import_report
string tag = "$$HEX37$$1e0442043c0435044204380442044c042000370430043f04380441043804200034043b044f04200032043a043b044e04470435043d0438044f042000320420003e044204470435044204$$ENDHEX$$"
integer x = 114
integer y = 1972
integer width = 302
integer height = 96
integer taborder = 30
string text = "$$HEX7$$12044b0431044004300442044c04$$ENDHEX$$"
end type

event clicked;call super::clicked;RETURN uf_set_marked(TRUE)
end event

type pb_xls from u_pb within w_import_report
string tag = "$$HEX28$$21043e044504400430043d04380442044c04200041043f04380441043e043a0420003a043e043c0438044104410438043904200032042000$$ENDHEX$$Excel-$$HEX4$$4404300439043b04$$ENDHEX$$"
integer x = 9
integer y = 1972
integer width = 105
integer height = 96
integer taborder = 30
string text = ""
string picturename = "xls.bmp"
boolean map3dcolors = true
end type

event clicked;call super::clicked;dw_list.event ue_saveas_excel()
end event

type dw_list from u_dw within w_import_report
event ue_rmb_action ( integer ai_rmb_action )
integer y = 692
integer width = 4023
integer height = 1216
integer taborder = 20
string dataobject = "d_import_report_com_from_file"
boolean hscrollbar = true
boolean livescroll = false
boolean ib_save_layout = true
end type

event ue_rmb_action(integer ai_rmb_action);long	ll_row, ll_com_id, ll_period_id, ll_current_period_id
string	ls_com_type, ls_error, ls_data_type, ls_insurer, ls_num_agreement, ls_mid_name, ls_filter, ls_state, ls_rep_number
any 	la_any
n_cst_string	lnv_string
datastore	lds_copy


//if ai_rmb_action = 1 then // $$HEX6$$240438043b044c0442044004$$ENDHEX$$
//
//	this.visible = FALSE
//	pb_open.Enabled = FALSE
//	pb_com.Enabled = FALSE
//	cb_select.Enabled = FALSE
//	cb_unselect.Enabled = FALSE
//	cb_ok.Enabled = FALSE
//	
//	dw_filter.Visible = TRUE
//	cb_undo.Visible = TRUE
//	cb_filter.Visible = TRUE
//	st_state.Visible = TRUE
//	ddlb_state.Visible = TRUE
//	st_select.Visible = TRUE
//	ddlb_select.Visible = TRUE
//
//	dw_filter.SetFocus()
//	
//	elseif ai_rmb_action = 2 then // "$$HEX15$$1e0442043c0435043d04380442044c042000440438043b044c0442044004$$ENDHEX$$"
//	dw_list.SetFilter("")
//	dw_list.Filter()
//
//end if
//


end event

event constructor;call super::constructor;of_setparmlinkage( true )
of_setrowmanager( true )
inv_parmlinkage.of_setlinkagetype( "list" )
this.of_SetSort(TRUE)
inv_sort.of_SetColumnHeader(TRUE)

this.of_SetRowSelect(TRUE)
inv_rowselect.of_SetStyle(2)

// Retrieve arguments

this.inv_parmlinkage.of_setparm("company_id",gd_our_subj_id, "retrieve")
this.inv_parmlinkage.of_setparm("system","%","retrieve")
this.inv_parmlinkage.of_setparm("date_from",DateTime(Today()),"retrieve")
this.inv_parmlinkage.of_setparm("date_to",DateTime(Today()),"retrieve")
this.inv_parmlinkage.of_setparm("num_agreement","%","retrieve")
this.inv_parmlinkage.of_setparm("insurant","%","retrieve")
this.inv_parmlinkage.of_setparm("middle_name","%","retrieve")
this.inv_parmlinkage.of_setparm("entity_id",-1,"retrieve")
this.inv_parmlinkage.of_setparm("com_type","%","retrieve")
this.inv_parmlinkage.of_setparm("rep_number","%","retrieve")
this.inv_parmlinkage.of_setparm("com_id", -1,"dw")
this.inv_parmlinkage.of_setparm("jour_id", -1,"set")

this.inv_parmlinkage.of_setlinkage("jour_id","jour_id","set")
//
//this.inv_parmlinkage.of_setdetailwindow("w_entity_card","s")
this.inv_parmlinkage.of_setretrieveforreselect(TRUE)

end event

event doubleclicked;call super::doubleclicked;/*long ll_marked
string ls_flag_correct

IF row > 0 THEN
	IF not IsNull(this.GetItemDecimal(row, "com_id")) THEN
		
		ls_flag_correct = nvl(dw_list.GEtItemString(row, "flag_correct"), 'U')
		ll_marked = nvl(this.GetItemDecimal(row, "marked"), 0)
		
		IF  ls_flag_correct  = 'U' or ls_flag_correct = '' THEN 	 
			this.SetItem(row, "marked", 1 - ll_marked)
			this.ResetUpdate()
		END IF	
	END IF
END IF*/
end event

event retrieveend;call super::retrieveend;sqlca.AutoCommit = FALSE
end event

event retrievestart;call super::retrievestart;sqlca.AutoCommit = TRUE
end event

event pfc_prermbmenu;call super::pfc_prermbmenu;am_dw.m_table.m_selectall.enabled = TRUE
am_dw.m_table.m_addrow.enabled = false
am_dw.m_table.m_delete.enabled = false

am_dw.m_table.m_useraction1.Text = "$$HEX6$$240438043b044c0442044004$$ENDHEX$$"
am_dw.m_table.m_useraction1.visible = TRUE
am_dw.m_table.m_useraction1.enabled = TRUE

am_dw.m_table.m_useraction2.Text = "$$HEX15$$1e0442043c0435043d04380442044c042000440438043b044c0442044004$$ENDHEX$$"
am_dw.m_table.m_useraction2.visible = TRUE
am_dw.m_table.m_useraction2.enabled = TRUE

end event

event pfc_retrieve;call super::pfc_retrieve;datawindowchild ldw_company

IF this.GEtChild("company_id", ldw_company) = 1 THEN
	ldw_company.SetTransObject(sqlca)
	ldw_company.Retrieve()
END IF


return AncestorReturnValue
end event

type st_file from statictext within w_import_report
integer x = 471
integer y = 20
integer width = 3241
integer height = 80
integer textsize = -8
integer weight = 700
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 8388608
boolean border = true
borderstyle borderstyle = stylelowered!
boolean focusrectangle = false
end type

type st_2 from statictext within w_import_report
integer x = 247
integer y = 28
integer width = 197
integer height = 52
integer textsize = -8
integer weight = 700
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long backcolor = 67108864
string text = "$$HEX4$$2404300439043b04$$ENDHEX$$"
alignment alignment = right!
boolean focusrectangle = false
end type

type pb_open from u_pb within w_import_report
string tag = "$$HEX31$$2104470438044204300442044c04200041043f04380441043e043a0420003f043e043b04380441043e04320420003804370420004404300439043b043004$$ENDHEX$$"
integer x = 3730
integer y = 20
integer width = 101
integer height = 88
integer taborder = 10
string text = ""
string picturename = "Custom050!"
string powertiptext = "$$HEX31$$2104470438044204300442044c04200041043f04380441043e043a0420003f043e043b04380441043e04320420003804370420004404300439043b043004$$ENDHEX$$"
end type

event clicked;call super::clicked;integer	li_rc
OLEObject myoleobject
long 	ll_rowcount, ll_row, ll_r, ll_last_row, ll_ret
integer	ll_res
string		ls_error
window	lw_parent
blob	lblb_data
String ls_policy_number, ls_book
 
ll_res = GetFileOpenName ( "$$HEX11$$12044b0431043e04400420004404300439043b043004$$ENDHEX$$",  is_path, is_file, "TXT", "Text Files (*.TXT),*.TXT, $$HEX6$$2404300439043b044b042000$$ENDHEX$$Excel (*.xls;*.xlsx),*.xls;*.xlsx" , "C:\")

IF ll_res = 1 Then
	st_file.Text = is_path
ELSEIF ll_res = -1 THEN
	is_file = ''
	st_file.Text = '$$HEX21$$1e044804380431043a04300420003e0442043a0440044b04420438044f0420004404300439043b043004$$ENDHEX$$'
	return -1
else 
	return 0
END IF

SetPointer(HourGlass!)

if cbx_all_base.checked then
	// SYBASE-19108 ABogachenkov 10.04.2026
	cbx_all_base.checked=false
	cbx_all_base.event Clicked ()
end if

this.of_GetPArentWindow (lw_parent)

IF  uo_proc.event OpenShared(uo_proc.is_shared_name, "GENERATION_REPORT_IMPORT_POLICY", lw_parent, ls_error) < 0 THEN 
	MEssageBox("$$HEX6$$1e044804380431043a043004$$ENDHEX$$", ls_error)
	uo_proc.post event CloseShared()
	return 0
END IF

 lblb_data = BLOB("")
 dw_list.GetFullState(lblb_data)
  
 uo_proc.inv_callback.ia_param[1] = is_path
 uo_proc.inv_callback.ia_param[2] =  dw_list.DataObject
 uo_proc.inv_callback.ia_param[3] = lblb_data
 
ib_run_shared = TRUE
uf_set_enabled(FALSE)

uo_proc.event Start()


return 0


IF uo_proc.inv_callback.ia_output[1]  > 0 THEN
	
	lblb_data =  uo_proc.inv_callback.ia_output[2] 
	dw_list.SetFullState(lblb_data)
	dw_list.resetupdate()
	
	dw_list.ScrollToRow(dw_list.rowcount())
END IF


//
//
//datastore lds_policy
//
//lds_policy = CREATE datastore
//lds_policy.DataObject = "d_import_policy_list"
//lds_policy.SetTransObject(sqlca)
//
//IF UPPER(RIGHT(is_path, 3) ) = 'TXT' THEN
//	
//	ll_row = lds_policy.ImportFile(Text!, is_path)
//	IF ll_row <= 0 THEN 
//		Messagebox("", string(ll_row))
//		RETURN -1
//	END IF
//
//	dw_list.SetFilter("")
//	dw_list.Filter()
//	ll_rowcount = dw_list.rowcount()
//	FOR ll_row = ll_rowcount TO 1 STEP -1
//		IF nvl(dw_list.GetItemDecimal(ll_row, "marked"), 0) = 0 THEN dw_list.DeleteRow(ll_row)
//	NEXT
//	dw_list.ResetUpdate()
//	
//	ll_rowcount = 0
//	FOR ll_row = 2 To lds_policy.Rowcount()
//		ls_policy_number =  TRIM(NVL(lds_policy.GEtItemString(ll_row, "policy_number"), ""))
//		if TRIM(nvl(ls_policy_number,''))= '' then EXIT
//		IF  dw_list.rowcount()> 0 THEN
//			IF dw_list.Find("num_agreement = '" + ls_policy_number + "'", 1, dw_list.rowcount()) > 0 THEN CONTINUE
//		END IF
//			
//		ll_rowcount = ll_rowcount + 1
//		ll_r = dw_list.InsertRow(0)
//		dw_list.SetItem(ll_r, "num_agreement",  ls_policy_number)
//		dw_list.SetItem(ll_r, "system",  NVL(lds_policy.GEtItemString(ll_row, "system"), ""))
//		st_process.Text = '$$HEX10$$17043004330440044304360435043d043e042000$$ENDHEX$$' + string(ll_rowcount) + " $$HEX3$$410442044004$$ENDHEX$$."
//	
//	NEXT
//	dw_list.ResetUpdate()
//	MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX18$$1704300433044004430437043a043004200037043004320435044004480435043d043004$$ENDHEX$$. ~n$$HEX15$$17043004330440044304360435043d043e0420004104420440043e043a04$$ENDHEX$$: " + string(ll_rowcount))
//
//ELSEIF  nvl(is_file, '') <> '' THEN
//		
//	open_ole()
//	ll_ret = open_doc(is_path)
//	if ll_ret < 0 then
//		run("excel.exe")
//		ll_ret = open_doc(is_path)
//	end if	
//	
//	TRY
//
//		dw_list.SetFilter("")
//		dw_list.Filter()
//		ll_last_row = get_last_position(is_path,'')		
//		ls_book = get_workbook(is_path)
//		ll_rowcount = dw_list.rowcount()
//		FOR ll_row = ll_rowcount TO 1 STEP -1
//			IF nvl(dw_list.GetItemDecimal(ll_row, "marked"), 0) = 0 THEN dw_list.DeleteRow(ll_row)
//		NEXT
//		dw_list.ResetUpdate()
//		
//		
//		
//		// $$HEX22$$2704420435043d043804350420003f043504400432043e0433043e042000410442043e043b04310446043004$$ENDHEX$$
//		ll_rowcount = 0
//		for ll_row= 2 to  ll_last_row
//			ls_policy_number =  trim(string(nvl(ole_object.workbooks(ls_book).worksheets(1).cells(ll_row,1).value,'')))
//			IF trim(nvl(ls_policy_number,''))= '' then EXIT
//			
//			IF ll_rowcount > 0 THEN
//				IF dw_list.Find("num_agreement = '" + ls_policy_number + "'", 1, ll_rowcount) > 0 THEN CONTINUE
//			END IF
//			
//			ll_rowcount = ll_rowcount + 1
//			ll_r = dw_list.InsertRow(0)
//			dw_list.SetItem(ll_r, "num_agreement",  ls_policy_number)
//			dw_list.SetItem(ll_r, "system",  '?')
//			st_process.Text = '$$HEX10$$17043004330440044304360435043d043e042000$$ENDHEX$$' + string(ll_rowcount) + " $$HEX3$$410442044004$$ENDHEX$$."
//		next		
//		
//		dw_list.ResetUpdate()
//
//		close_doc(is_path)
//		destroy_ole()
//		MessageBox("$$HEX8$$12043d0438043c0430043d0438043504$$ENDHEX$$", "$$HEX18$$1704300433044004430437043a043004200037043004320435044004480435043d043004$$ENDHEX$$. ~n$$HEX15$$17043004330440044304360435043d043e0420004104420440043e043a04$$ENDHEX$$: " + string(ll_rowcount))
//		
//	catch ( throwable e )
//		MessageBox("$$HEX6$$1e044804380431043a043004$$ENDHEX$$", "RuntimeError: " + e.GetMessage() )
//		IF IsValid(ole_object) THEN ole_object.Visible = TRUE	
//		destroy_ole()
//		li_rc = -1
//		
//	end try	
//	
//END IF
end event

type pb_editfile from u_pb within w_import_report
string tag = "$$HEX9$$1f0440043e0441043c043e04420440042000$$ENDHEX$$Excel-$$HEX5$$4404300439043b043004$$ENDHEX$$"
integer x = 3959
integer y = 20
integer width = 101
integer height = 88
integer taborder = 10
string text = ""
string picturename = "Preview!"
string powertiptext = "$$HEX9$$1f0440043e0441043c043e04420440042000$$ENDHEX$$Excel-$$HEX5$$4404300439043b043004$$ENDHEX$$"
end type

event clicked;call super::clicked;integer li_rc
OLEObject myoleobject

IF nvl(is_path, '') <> '' THEN
	//myoleobject = inv_oleobject		//$$HEX23$$12043c043504410442043e0420004d0442043e0433043e042000340435043b04300435043c042000420430043a04$$ENDHEX$$:
	
	//$$HEX23$$1f043504400435043d043504410420003a043e043404200038043704200041043e0431044b04420438044f042000$$ENDHEX$$Open $$HEX4$$3e043a043d043004$$ENDHEX$$
	myoleobject = CREATE OLEObject
	li_rc = myoleobject.ConnectToNewObject ( "Excel.Application" )
	IF li_rc  <>  0 THEN
		MessageBox("$$HEX6$$1e044804380431043a043004$$ENDHEX$$", "Error on Connect to Excel application: " + string(li_rc))
		DESTROY(myoleobject)
		//this.post event pfc_close()
		return -1
	END IF
	
	TRY
		myoleobject.Workbooks.Open(is_path)
		myoleobject.Visible = TRUE	
		
	catch ( throwable e )
		
		MessageBox("$$HEX6$$1e044804380431043a043004$$ENDHEX$$", "RuntimeError: " + e.GetMessage() )
		li_rc = -1
		
	end try	

END IF
end event

type dw_filter from u_dw within w_import_report
integer x = 37
integer y = 128
integer width = 3145
integer height = 292
integer taborder = 11
boolean bringtotop = true
string dataobject = "d_import_policy_filter"
boolean vscrollbar = false
boolean border = false
boolean livescroll = false
end type

event itemchanged;call super::itemchanged;string	ls_agent_type
string	ls_com_type

if row < 1 then return

choose case lower(dwo.name)
	case "com_type"
		ls_com_type =  this.GetItemString(row, "com_type")
		
		//of_setlist_agent_type(data) 
		//$$HEX34$$370430043404300451043c04200041043f04380441043e043a0420003f043e043404420438043f043e04320420003f043e0441044004350434043d0438043a0430042000$$ENDHEX$$
		dw_filter.ClearValues("agent_type")
			
		//if string(nvl(is_com_type, '')) = 'B' then
		if data = 'B' then
			dw_filter.SetValue("agent_type", 1, "$$HEX3$$320441043504$$ENDHEX$$~t")
			dw_filter.SetValue("agent_type", 2, "$$HEX2$$2e041b04$$ENDHEX$$~t$$HEX2$$2e041b04$$ENDHEX$$")
			dw_filter.SetValue("agent_type", 3, "$$HEX5$$1f0411041e042e041b04$$ENDHEX$$~t$$HEX5$$1f0411041e042e041b04$$ENDHEX$$")
			dw_filter.SetValue("agent_type", 4, "$$HEX7$$4404380437043b04380446043e04$$ENDHEX$$~t$$HEX7$$4404380437043b04380446043e04$$ENDHEX$$")
		else
			dw_filter.SetValue("agent_type", 1, "$$HEX3$$320441043504$$ENDHEX$$~t")
			dw_filter.SetValue("agent_type", 2, "$$HEX5$$1f0411041e042e041b04$$ENDHEX$$~t$$HEX5$$1f0411041e042e041b04$$ENDHEX$$")
			dw_filter.SetValue("agent_type", 3, "$$HEX7$$4404380437043b04380446043e04$$ENDHEX$$~t$$HEX7$$4404380437043b04380446043e04$$ENDHEX$$")
		end if 
end choose
end event

type cb_select_all from u_cb within w_import_report
string tag = "$$HEX37$$1e0442043c0435044204380442044c042000370430043f04380441043804200034043b044f04200032043a043b044e04470435043d0438044f042000320420003e044204470435044204$$ENDHEX$$"
integer x = 466
integer y = 1972
integer width = 389
integer height = 96
integer taborder = 40
boolean bringtotop = true
string text = "$$HEX11$$12044b0431044004300442044c042000320441043504$$ENDHEX$$"
end type

event clicked;call super::clicked;dw_list.SelectRow(0, TRUE)
RETURN uf_set_marked(TRUE)
end event

type cb_unselect_all from u_cb within w_import_report
string tag = "$$HEX23$$21043d044f0442044c0420003e0442043c04350442043a043804200041042000370430043f043804410435043904$$ENDHEX$$"
integer x = 1385
integer y = 1972
integer width = 434
integer height = 96
integer taborder = 50
boolean bringtotop = true
string text = "$$HEX12$$1e0442043c0435043d04380442044c042000120441043504$$ENDHEX$$"
end type

event clicked;call super::clicked;dw_list.SelectRow(0, TRUE)
RETURN uf_set_marked(FALSE)
end event

type cb_state from u_cb within w_import_report
integer x = 2811
integer y = 1972
integer width = 347
integer height = 96
integer taborder = 11
boolean bringtotop = true
string text = "$$HEX8$$180437043c0435043d04380442044c04$$ENDHEX$$"
end type

event clicked;call super::clicked;//========================================================
// 	SYBASE-3020 $$HEX12$$13043e043b043e0432043004470435043204300420001504$$ENDHEX$$.$$HEX1$$1204$$ENDHEX$$. 22.07.2016
//	$$HEX22$$21043c0435043d0430042000410442043004420443044104300420003a043e043c0438044104410438043904$$ENDHEX$$
//	$$HEX15$$21043a043e043f04380440043e04320430043d043e042000380437042000$$ENDHEX$$w_middleman_commission_b2b $$HEX24$$410420003d0435043a043e0442043e0440044b043c0438042000380437043c0435043d0435043d0438044f043c043804$$ENDHEX$$
//========================================================
string		ls_state_name, ls_state, ls_error, ls_tmp, ls_update_foundation_old
long		ll_row, ll_count, ll_result, ll_rc
decimal	ld_ag_id, ld_com_id
window 	lw_state
any		la_result, la_update_foundation
boolean 	lb_user_access
string 	ls_date_begin, ls_date, ls_update_foundation, ls_info

string		ls_state_cur		//$$HEX23$$220435043a044304490438043904200041044204300442044304410420003a043e043c0438044104410438043804$$ENDHEX$$
string		ls_com_type		//$$HEX12$$220438043f0420003a043e043c0438044104410438043804$$ENDHEX$$. $$HEX38$$1f0440043e043204350440043a04300420003e0440043804330438043d0430043b04300420003d04430436043d043004200034043b044f0420003a043e043c04380441044104380439042000$$ENDHEX$$'A' - $$HEX6$$1004330435043d0442043004$$ENDHEX$$, 'B' - $$HEX7$$110440043e043a04350440043004$$ENDHEX$$, $$HEX30$$34043b044f0420003e044104420430043b044c043d044b04450420003e043d04300420003d0435042000420440043504310443043504420441044f04$$ENDHEX$$, $$HEX19$$420430043a0420003a0430043a0420003d043504200034043e0433043e0432043e0440043004$$ENDHEX$$.
long		ll_com_id		//ID $$HEX8$$3a043e043c0438044104410438043804$$ENDHEX$$
string		ls_update_foundation_new	//$$HEX60$$1a043e043c043c0435043d044204300440043804390420003a043e0433043404300420003504410442044c04200032043e043f0440043e0441044b0420003f043e042000380437043c0435043d0435043d0438044e042000410442043004420443044104300420003a043e043c0438044104410438043804$$ENDHEX$$.
long		ll_count_bad	//$$HEX23$$2104470438044204300435043c0420003f043b043e0445043804350420003a043e043c0438044104410438043804$$ENDHEX$$
boolean	lb_update		//$$HEX45$$1f044004380437043d0430043a0420003d0435043e04310445043e04340438043c043e04410442043804200037043004440438043a044104380440043e043204300442044c042000380437043c0435043d0435043d0438044f04$$ENDHEX$$.
integer  li_add_base = 1  // $$HEX32$$120441043504330434043004200034043e043104300432043b044f0435043c0420003d043e0432043e04350420003e0441043d043e04320430043d0438043504$$ENDHEX$$

// $$HEX41$$1f04400430043204300420003d043004200041043c0435043d04430420004104420430044204430441043004200034043b044f0420001004330435043d04420441043a0438044504200020001a0412042000$$ENDHEX$$($$HEX19$$32044104350420003e044104420430043b044c043d044b04350420003c043e0436043d043e04$$ENDHEX$$)
lb_user_access = (gnv_app.ib_admin_role or gnv_app.ib_form_report)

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
if ll_row <= 0 then ll_row = dw_list.getrow()

if ll_row <= 0 then return 0

// SYBASE-19108  $$HEX38$$1a043e044004400435043a044204380440043e0432043a04300420003e0441043d043e04320430043d0438044f04200034043b044f042000380437043c0435043d0435043d04380439042000$$ENDHEX$$ABogachenkov 09.04.2026   -->>
// $$HEX22$$180441043f043e043b044c043704430435043c0420003d043e0432043e04350420003e043a043d043e042000$$ENDHEX$$w_com_state_change $$HEX30$$38042000410442043004320438043c042000320420003804370432043504410442043d043e04410442044c04200040043e0431043e0442043e043204$$ENDHEX$$
// SYBASE-18766 $$HEX38$$1a043e044004400435043a044204380440043e0432043a04300420003e0441043d043e04320430043d0438044f04200034043b044f042000380437043c0435043d0435043d04380439042000$$ENDHEX$$ABogachenkov 12.02.2026 
// $$HEX8$$17043404350441044c04200038043704$$ENDHEX$$-$$HEX33$$37043004200040043e0431043e0442043e04320420003e0441044204300432043b044f0435043c04200041044204300440043e04350420003e043a043d043e042000$$ENDHEX$$w_com_state_change $$HEX17$$3804200041044204300440044b043904200030043b0433043e044004380442043c04$$ENDHEX$$
// ls_tmp=''
// dw_list.inv_parmlinkage.of_setparmvalue("base_name", ls_tmp)

if dw_list.GetSelectedRow (ll_row) > 0 then
	ls_tmp=''
else
	ls_tmp = nvl (dw_list.object.update_foundation[ll_row], '')
	if ls_tmp = '' then ls_tmp = '#1'	// $$HEX14$$470442043e0431044b0420003e0442043b0438044704380442044c04$$ENDHEX$$, $$HEX28$$470442043e0420003e043104400430043104300442044b043204300435043c0420003e0434043d04430420004104420440043e043a044304$$ENDHEX$$, $$HEX23$$3f0440043e04410442043e0420003e0441043d043e04320430043d043804350420003f044304410442043e043504$$ENDHEX$$
end if
dw_list.inv_parmlinkage.of_setparmvalue ("base_name", ls_tmp)
dw_list.inv_parmlinkage.of_setparmvalue ("window_name", 'w_import_report')
// <<--
dw_list.inv_parmlinkage.of_setparmvalue("state_name", ls_state_name)
dw_list.inv_parmlinkage.of_setparmvalue("result", "")

OpenWithParm (lw_state, dw_list.inv_parmlinkage, "w_com_state_change_new")		// SYBASE-19108 $$HEX18$$3d043e0432043e04350420003e043a043d043e04200032043c043504410442043e042000$$ENDHEX$$w_com_state_change

if dw_list.inv_parmlinkage.of_getparmvalue("result", la_result) = 1 then
	if string(la_result) <> "OK" then return 0
else
	return 0
end if
//IF dw_list.inv_parmlinkage.of_getparmvalue("base_name", la_result) = 1 THEN ls_update_foundation = string(la_result)
dw_list.inv_parmlinkage.of_getparmvalue ("base_name", la_update_foundation) 

// SYBASE-18766 SYBASE-19108  $$HEX38$$1a043e044004400435043a044204380440043e0432043a04300420003e0441043d043e04320430043d0438044f04200034043b044f042000380437043c0435043d0435043d04380439042000$$ENDHEX$$ABogachenkov 09.04.2026
// add_base = 1 - $$HEX24$$34043e04310430043204380442044c0420003d043e0432043e04350420003e0441043d043e04320430043d0438043504$$ENDHEX$$, 0 - $$HEX21$$370430043c0435043d04380442044c042000410443044904350441044204320443044e04490435043504$$ENDHEX$$
if dw_list.inv_parmlinkage.of_getparmvalue ("add_base", la_result) = 1 then 
	li_add_base = integer (la_result)
end if

// SYBASE-19995  ABogachenkov 07.10.2026  $$HEX21$$1f043e04380441043a04200010041404200034043b044f0420003a043e043c0438044104410438043904$$ENDHEX$$, $$HEX17$$350441043b04380420003e0442044104430442044104420432044304350442042000$$ENDHEX$$-->>
// $$HEX73$$1f04350440043504340420003f044004380435043c043e043c0420003a043e043c043804410441043804390420003f0440043e0432043504400438043c0420003804450420003d04300420003e044204410443044204410442043204380435042000100414042000380420003f043e043f0440043e043104430435043c042000350433043e0420003d043004390442043804$$ENDHEX$$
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

SetPointer(HourGlass!)
ll_count_bad = 0
ll_count = 0
DO WHILE (ll_row > 0)
	//$$HEX42$$17043404350441044c0420003a0430043604340430044f0420003a043e043c0438044104410438044f0420003e0431043d043e0432043b044f043504420441044f0420003e044204340435043b044c043d043e04$$ENDHEX$$.
	ll_com_id = dw_list.GetItemNumber(ll_row, "com_id")			//$$HEX7$$270438044204300435043c042000$$ENDHEX$$ID $$HEX8$$3a043e043c0438044104410438043804$$ENDHEX$$
	ls_com_type = dw_list.GetItemString(ll_row, "com_type")		//$$HEX19$$270438044204300435043c042000420438043f0420003a043e043c0438044104410438043804$$ENDHEX$$
	lb_update = False
	
	// SYBASE-18766 SYBASE-19108  $$HEX38$$1a043e044004400435043a044204380440043e0432043a04300420003e0441043d043e04320430043d0438044f04200034043b044f042000380437043c0435043d0435043d04380439042000$$ENDHEX$$ABogachenkov 09.04.2026
	ls_update_foundation_old = trim (nvl (dw_list.object.update_foundation[ll_row], ''))
	if ls_update_foundation_old <> '' and right (ls_update_foundation_old, 2) <> char(13) + char(10) then  &
		ls_update_foundation_old += char(13) + char(10)
	
	//SYBASE-7595
	if ls_state = "$$HEX19$$1e0441043d043e04320430043d04380435042000380437043c0435043d0435043d0438043904$$ENDHEX$$" then
		//$$HEX19$$1f0440043e04410442043e0420003c0435043d044f0435043c0420003f043e043b0435042000$$ENDHEX$$"$$HEX19$$1e0441043d043e04320430043d04380435042000380437043c0435043d0435043d0438043904$$ENDHEX$$", $$HEX17$$41044204300442044304410420003d0435042000420440043e043304300435043c04$$ENDHEX$$.	
		//dw_list.SetItem(ll_row, "update_foundation", la_update_foundation)
		// SYBASE-18766 SYBASE-19108  $$HEX38$$1a043e044004400435043a044204380440043e0432043a04300420003e0441043d043e04320430043d0438044f04200034043b044f042000380437043c0435043d0435043d04380439042000$$ENDHEX$$ABogachenkov 09.04.2026
		// li_add_base = 1 - $$HEX24$$34043e04310430043204380442044c0420003d043e0432043e04350420003e0441043d043e04320430043d0438043504$$ENDHEX$$, 0 - $$HEX21$$370430043c0435043d04380442044c042000410443044904350441044204320443044e04490435043504$$ENDHEX$$
		if li_add_base = 1 then
			//dw_list.object.update_foundation[ll_row] = ls_update_foundation_old + string (la_update_foundation)
			ls_update_foundation_new = parent.uf_set_update_foundation (ls_update_foundation_old, la_update_foundation, false)
			//$$HEX2$$12042000$$ENDHEX$$UPDATE $$HEX25$$3204410435043304340430042000410442043004320438043c0420003f043504400435043c0435043d043d0443044e042000$$ENDHEX$$ls_update_foundation_new
			dw_list.object.update_foundation[ll_row] = ls_update_foundation_new
		else
			dw_list.SetItem(ll_row, "update_foundation", la_update_foundation)
			ls_update_foundation_new = la_update_foundation	
		end if
		//
		dw_list.SetItem(ll_row, "update_user", sqlca.logid)
		ll_count = ll_count + 1
		lb_update = True	//$$HEX16$$21044204300442044304410420003d04350420003c0435043d044f0435043c04$$ENDHEX$$, $$HEX31$$3d043e0420003d043e0432044b04390420003a043e043c043c0435043d04420420003d04300434043e04200041043e044504400430043d04380442044c04$$ENDHEX$$.
		GOTO NEXT_ROW
		//ll_row = dw_list.GetSelectedRow(ll_row)
		//continue
	end if
	//$$HEX21$$1004200037043404350441044c0420003c0435043d044f0435043c042000410442043004420443044104$$ENDHEX$$
	ls_state_cur = dw_list.GetItemString(ll_row, "state")		//$$HEX30$$270438044204300435043c042000420435043a044304490438043904200041044204300442044304410420003a043e043c0438044104410438043804$$ENDHEX$$
	if ls_state_cur = ls_state then	 //$$HEX51$$150441043b0438042000320420003a043e043c04380441043804380420003804410445043e0434043d044b0439042000380420003a043e043d04350447043d044b0439042000410442043004420443044104200041043e0432043f043004340430044e044204$$ENDHEX$$, $$HEX26$$3c0435043d044f0442044c04200041044204300442044304410420003d0435042000420440043504310443043504420441044f04$$ENDHEX$$, $$HEX26$$3f0440043e04410442043e0420003f0440043e043f04430441043a04300435043c0420003a043e043c0438044104410438044e04$$ENDHEX$$.
		ll_count_bad = ll_count_bad + 1
		GOTO NEXT_ROW
		//ll_row = dw_list.GetSelectedRow(ll_row)
		//continue
	end if
	//$$HEX23$$170430043f0440043504420438043c04200041043c0435043d044304200041044204300442044304410430042000$$ENDHEX$$'$$HEX8$$120420003e0442044704350442043504$$ENDHEX$$'. $$HEX57$$1f0440043e0434043e043b04360435043d043804350420003e043f0435044004300446043804380420003e0437043d043004470430043504420420003f0435044004350445043e04340420003d043004200041043b043504340443044e04490443044e0420004104420440043e043a044304$$ENDHEX$$.
	if dw_list.GetItemString(ll_row, "state")  = 'R' then
		ll_result = MessageBox("$$HEX13$$21043c0435043d04300420004104420430044204430441043004$$ENDHEX$$", dw_list.GetItemString(ll_row, 1) + ": $$HEX7$$2104420430044204430441042000$$ENDHEX$$'$$HEX8$$120420003e0442044704350442043504$$ENDHEX$$' $$HEX21$$3d04350420003c043e04360435044204200031044b0442044c042000380437043c0435043d0435043d04$$ENDHEX$$.  $$HEX26$$1c043e0436043d043e04200040043004410444043e0440043c04380440043e043204300442044c0420003e044204470451044204$$ENDHEX$$." & 
							+ "~r~n$$HEX60$$1f0435044004350439044204380420003d043004200041043b043504340443044e04490443044e0420004104420440043e043a0443042000380420001f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d043804350420003e043f04350440043004460438043804$$ENDHEX$$?", & 
							Question!, YesNo!)
		if ll_result = 1 then
			ll_count_bad = ll_count_bad + 1
			GOTO NEXT_ROW
			//ll_row = dw_list.GetSelectedRow(ll_row)
			//continue
		else
			ll_count_bad = ll_count_bad + 1
			exit
		end if
	end if
	IF dw_list.object.com_type[ll_row] = 'A'  and not lb_user_access  THEN 
		//if MessageBox("$$HEX13$$21043c0435043d04300420004104420430044204430441043004$$ENDHEX$$", dw_list.GetItemString(ll_row, "num_agreement") + & 
		//										  ": $$HEX35$$1d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d043004200040043504340430043a044204380440043e04320430043d0438043504$$ENDHEX$$.~r$$HEX30$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d043804350420003e043f04350440043004460438043804$$ENDHEX$$?", & 
		//					Question!, YesNo!) <> 1 then EXIT
		//GOTO NEXT_ROW
		ll_result = MessageBox("$$HEX13$$21043c0435043d04300420004104420430044204430441043004$$ENDHEX$$", dw_list.GetItemString(ll_row, "num_agreement") + & 
												  ": $$HEX35$$1d04350434043e0441044204300442043e0447043d043e0420003f0440043004320420003d043004200040043504340430043a044204380440043e04320430043d0438043504$$ENDHEX$$.~r$$HEX30$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d043804350420003e043f04350440043004460438043804$$ENDHEX$$?", & 
							Question!, YesNo!)
		if ll_result = 1 then
			ll_count_bad = ll_count_bad + 1
			GOTO NEXT_ROW
			//ll_row = dw_list.GetSelectedRow(ll_row)
			//continue
		else
			ll_count_bad = ll_count_bad + 1
			exit
		end if
	END IF
		
	//$$HEX35$$1f0440043e043204350440043a0430042000430441043b043e04320438043904200034043b044f04200041043c0435043d044b04200041044204300442044304410430042000$$ENDHEX$$($$HEX15$$38043704200041044204300440043e0433043e0420003a043e0434043004$$ENDHEX$$).		
	IF ls_state = 'A'  THEN  
		
		IF dw_list.object.com_type[ll_row] = 'A'  and NVL(dw_list.object.ag_id[ll_row] , 0) <= 0 and cbx_ignore.checked = FALSE  THEN
			//IF MessageBox("$$HEX13$$21043c0435043d04300420004104420430044204430441043004$$ENDHEX$$", dw_list.GetItemString(ll_row, "num_agreement") + & 
			//									  ": $$HEX27$$1d043504200043043a043004370430043d0420003004330435043d04420441043a0438043904200034043e0433043e0432043e044004$$ENDHEX$$.~r$$HEX30$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d043804350420003e043f04350440043004460438043804$$ENDHEX$$?", & 
			//				Question!, YesNo!) <> 1 then EXIT
			//GOTO NEXT_ROW
			ll_result = MessageBox("$$HEX13$$21043c0435043d04300420004104420430044204430441043004$$ENDHEX$$", dw_list.GetItemString(ll_row, "num_agreement") + & 
												  ": $$HEX27$$1d043504200043043a043004370430043d0420003004330435043d04420441043a0438043904200034043e0433043e0432043e044004$$ENDHEX$$.~r$$HEX30$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d043804350420003e043f04350440043004460438043804$$ENDHEX$$?", & 
							Question!, YesNo!)
			if ll_result = 1 then
				ll_count_bad = ll_count_bad + 1
				GOTO NEXT_ROW
				//ll_row = dw_list.GetSelectedRow(ll_row)
				//continue
			else
				ll_count_bad = ll_count_bad + 1
				exit
			end if
		END IF
			
		ls_date_begin = dw_list.object.begin_date[ll_row]
		ls_date = Mid(ls_date_begin, 7) + '-' + MID(ls_date_begin, 4, 2) + '-'  + MID(ls_date_begin, 1, 2)
		IF NOT IsDate(	ls_date) and cbx_ignore_date.checked = FALSE THEN 
			//IF MessageBox("$$HEX13$$21043c0435043d04300420004104420430044204430441043004$$ENDHEX$$", dw_list.GetItemString(ll_row, "num_agreement") + & 
			//									  ": $$HEX34$$1d043504200043043a043004370430043d0430042000340430044204300420003d043004470430043b0430042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$.~r$$HEX30$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d043804350420003e043f04350440043004460438043804$$ENDHEX$$?", & 
			//				Question!, YesNo!) <> 1 then EXIT
			//GOTO NEXT_ROW
			ll_result = MessageBox("$$HEX13$$21043c0435043d04300420004104420430044204430441043004$$ENDHEX$$", dw_list.GetItemString(ll_row, "num_agreement") + & 
												  ": $$HEX34$$1d043504200043043a043004370430043d0430042000340430044204300420003d043004470430043b0430042000410442044004300445043e04320430043d0438044f04$$ENDHEX$$.~r$$HEX30$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d043804350420003e043f04350440043004460438043804$$ENDHEX$$?", & 
							Question!, YesNo!)
			if ll_result = 1 then
				ll_count_bad = ll_count_bad + 1
				GOTO NEXT_ROW
				//ll_row = dw_list.GetSelectedRow(ll_row)
				//continue
			else
				ll_count_bad = ll_count_bad + 1
				exit
			end if
		END IF	
					
		IF  Date(ls_date) > Today() and cbx_ignore_date.checked = FALSE THEN
			//IF MessageBox("$$HEX13$$21043c0435043d04300420004104420430044204430441043004$$ENDHEX$$", dw_list.GetItemString(ll_row, "num_agreement") + & 
			//									  ": $$HEX37$$140430044204300420003d043004470430043b0430042000410442044004300445043e04320430043d0438044f0420003d04350420003d0430044104420443043f0438043b0430042000$$ENDHEX$$(" + ls_date_begin + ").~r$$HEX30$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d043804350420003e043f04350440043004460438043804$$ENDHEX$$?", & 
			//				Question!, YesNo!) <> 1 then EXIT
			//GOTO NEXT_ROW
			ll_result = MessageBox("$$HEX13$$21043c0435043d04300420004104420430044204430441043004$$ENDHEX$$", dw_list.GetItemString(ll_row, "num_agreement") + & 
												  ": $$HEX37$$140430044204300420003d043004470430043b0430042000410442044004300445043e04320430043d0438044f0420003d04350420003d0430044104420443043f0438043b0430042000$$ENDHEX$$(" + ls_date_begin + ").~r$$HEX30$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d043804350420003e043f04350440043004460438043804$$ENDHEX$$?", & 
							Question!, YesNo!)
			if ll_result = 1 then
				ll_count_bad = ll_count_bad + 1
				GOTO NEXT_ROW
				//ll_row = dw_list.GetSelectedRow(ll_row)
				//continue
			else
				ll_count_bad = ll_count_bad + 1
				exit
			end if
		END IF	
	END IF
	
	//SYBASE-7595 $$HEX6$$1f0443043d043a0442042000$$ENDHEX$$3. 
	//$$HEX48$$150441043b043804200041044204300442044304410420003a043e043c043804410441043804380420003c0435043d044f043504420441044f042000410420001d043e0432044b04390420003d04300420001f04400438043d044f0442043e04$$ENDHEX$$, 
	if ls_state_cur = 'N' and ls_state = 'A' then
		
		// SYBASE-14327 $$HEX45$$14043e044004300431043e0442043a04300420003f0440043e043204350440043a04380420003e0420004104340430043d043d044b04450420003e0440043804330438043d0430043b0430044504200014042104200020002000$$ENDHEX$$03.07.2024   ABogachenkov   -->>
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
		
		select dbo.fn_ais_check_original_ag4comm (:ll_com_id) into :ls_update_foundation_new from (select 'One' as 'X') T ;
		// <<--
		
		if sqlca.sqlcode <> 0 then
			//$$HEX25$$1e044804380431043a043004200032044b043f043e043b043d0435043d0438044f042000370430043f0440043e0441043004$$ENDHEX$$, $$HEX16$$3d0430042000320441044f043a0438043904200041043b044304470430043904$$ENDHEX$$.
			MessageBox ("$$HEX17$$180437043c0435043d0435043d043804350420004104420430044204430441043004$$ENDHEX$$", "$$HEX35$$1e044804380431043a04300420003f043e043b044304470435043d0438044f042000340430043d043d044b04450420003f043e0420003a043e043c0438044104410438042000$$ENDHEX$$com_id = " + string (ll_com_id) + &
			            ": ~nfn_ais_check_original_ag4comm ~n" + sqlca.sqlerrtext)	
			ll_count_bad = ll_count_bad + 1
			
		else	//$$HEX10$$120441045104200045043e0440043e0448043e04$$ENDHEX$$, $$HEX19$$3f0440043e0434043e043b043604300435043c04200040043004370433043e0432043e044004$$ENDHEX$$.
			//$$HEX36$$1f0440043e0432043504400438043c04200040043504370443043b044c0442043004420420003a043e043d04420440043e043b044f0420003a043e043c0438044104410438043804$$ENDHEX$$
			if ls_update_foundation_new = "<$$HEX21$$1f04400438043d044f044204300420003004320442043e043c043004420438044704350441043a043804$$ENDHEX$$.>" then //$$HEX10$$120441045104200045043e0440043e0448043e04$$ENDHEX$$, $$HEX19$$3f0440043e0434043e043b043604300435043c04200040043004370433043e0432043e044004$$ENDHEX$$.
				// SYBASE-18766 SYBASE-19108  $$HEX38$$1a043e044004400435043a044204380440043e0432043a04300420003e0441043d043e04320430043d0438044f04200034043b044f042000380437043c0435043d0435043d04380439042000$$ENDHEX$$ABogachenkov 09.04.2026
				// li_add_base = 1 - $$HEX24$$34043e04310430043204380442044c0420003d043e0432043e04350420003e0441043d043e04320430043d0438043504$$ENDHEX$$, 0 - $$HEX21$$370430043c0435043d04380442044c042000410443044904350441044204320443044e04490435043504$$ENDHEX$$
				if li_add_base = 1 then
					//ls_update_foundation_new = ls_update_foundation_old + string (la_update_foundation)
					ls_update_foundation_new = parent.uf_set_update_foundation (ls_update_foundation_old, la_update_foundation, false)
				else
					ls_update_foundation_new = la_update_foundation
				end if
				
				dw_list.SetItem(ll_row, "state", ls_state)
				ll_count = ll_count + 1
				
			else	//$$HEX3$$270442043e04$$ENDHEX$$-$$HEX34$$42043e0420003d04350420003d044004300432043804420441044f0420003c043d0435042000320420004d0442043e04390420003a043e043c0438044104410438043804$$ENDHEX$$, $$HEX21$$41044204300442044304410420003f043e043a04300420003d04350420003c0435043d044f0435043c04$$ENDHEX$$.
				//$$HEX25$$1f0440043e0432043504400438043c04200041043e04410442043e044f043d0438043504200044043b043004330430042000$$ENDHEX$$"$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$"
				if ls_update_foundation_new = "<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>" or ls_update_foundation_new = "<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>" then
					if cbx_ignore_original.checked then 	//$$HEX17$$1f044204380447043a04300420003f043e0441044204300432043b0435043d043004$$ENDHEX$$, $$HEX18$$380433043d043e04400438044004430435043c0420003e044804380431043a0438042000$$ENDHEX$$"<$$HEX19$$1e0440043804330438043d0430043b0420001004140420003d04350420004104340430043d04$$ENDHEX$$.>" $$HEX2$$38042000$$ENDHEX$$"<$$HEX19$$1e0440043804330438043d0430043b0420001404210420003d04350420004104340430043d04$$ENDHEX$$.>"
																		//$$HEX7$$32043c043504410442043e042000$$ENDHEX$$"<$$HEX9$$1e0440043804330438043d0430043b042000$$ENDHEX$$XX $$HEX7$$3d04350420004104340430043d04$$ENDHEX$$.>" $$HEX6$$3f043804480435043c042000$$ENDHEX$$<$$HEX10$$1a04120420003f04400438043d044f0442043004$$ENDHEX$$, $$HEX12$$3d043e0420003e0440043804330438043d0430043b042000$$ENDHEX$$XX $$HEX7$$3d04350420004104340430043d04$$ENDHEX$$.>
						ls_update_foundation_new = "<$$HEX10$$1a04120420003f04400438043d044f0442043004$$ENDHEX$$, $$HEX3$$3d043e042000$$ENDHEX$$" + Replace(ls_update_foundation_new, 1, 2, "$$HEX1$$3e04$$ENDHEX$$")
						dw_list.SetItem(ll_row, "state", ls_state)
						ll_count = ll_count + 1
					else
						ll_count_bad = ll_count_bad + 1
						//lb_update = True	//$$HEX16$$21044204300442044304410420003d04350420003c0435043d044f0435043c04$$ENDHEX$$, $$HEX31$$3d043e0420003d043e0432044b04390420003a043e043c043c0435043d04420420003d04300434043e04200041043e044504400430043d04380442044c04$$ENDHEX$$.
					end if
					
				else	//$$HEX39$$14043b044f0420003404400443043304380445042000320430044004380430043d0442043e04320420003e0441044204300432043b044f0435043c0420003a0430043a04200031044b043b043e04$$ENDHEX$$. $$HEX39$$180433043d043e04400438043c0420004d044204380420003e044804380431043a0438042000380420003f04400438043d0438043c04300435043c0420003a043e043c0438044104410438044e04$$ENDHEX$$.
					ll_count = ll_count + 1
					//$$HEX20$$18043b04380420003d04350420003c0435043d044f0435043c042000410442043004420443044104$$ENDHEX$$
					//ll_count_bad = ll_count_bad + 1
					dw_list.SetItem(ll_row, "state", ls_state)
					//lb_update = True	//$$HEX26$$14043004360435042000350441043b043804200021044204300442044304410420003d04350420003c0435043d044f0435043c04$$ENDHEX$$, $$HEX31$$3d043e0420003d043e0432044b04390420003a043e043c043c0435043d04420420003d04300434043e04200041043e044504400430043d04380442044c04$$ENDHEX$$.
				end if
				// SYBASE-18766 SYBASE-19108  $$HEX38$$1a043e044004400435043a044204380440043e0432043a04300420003e0441043d043e04320430043d0438044f04200034043b044f042000380437043c0435043d0435043d04380439042000$$ENDHEX$$ABogachenkov 09.04.2026
				// $$HEX6$$34043b0438043d0430042000$$ENDHEX$$update_foundation $$HEX20$$3d043504200034043e043b0436043d04300420003f044004350432044b044804300442044c042000$$ENDHEX$$255 $$HEX8$$410438043c0432043e043b043e043204$$ENDHEX$$
				ls_update_foundation_new = left (Trim (ls_update_foundation_new + " " + la_update_foundation), 255)
				if li_add_base = 1 then
					ls_update_foundation_new = parent.uf_set_update_foundation (ls_update_foundation_old, ls_update_foundation_new, true)
				end if
			end if
		end if
	else 
		//$$HEX51$$150441043b043804200041044204300442044304410420003a043e043c043804410441043804380420003c0435043d044f043504420441044f0420003d0435042000410420001d043e0432044b04390420003d04300420001f04400438043d044f0442043e04$$ENDHEX$$, $$HEX41$$3d0438043a0430043a0438044504200034043e043f043e043b043d043804420435043b044c043d044b04450420003f0440043e043204350440043e043a0420003d0435042000340435043b04300435043c04$$ENDHEX$$.
		// SYBASE-18766 SYBASE-19108  $$HEX38$$1a043e044004400435043a044204380440043e0432043a04300420003e0441043d043e04320430043d0438044f04200034043b044f042000380437043c0435043d0435043d04380439042000$$ENDHEX$$ABogachenkov 09.04.2026
		if li_add_base = 1 then
			//ls_update_foundation_new = ls_update_foundation_old + string (la_update_foundation)
			ls_update_foundation_new = parent.uf_set_update_foundation (ls_update_foundation_old, la_update_foundation, false)
		else
			ls_update_foundation_new = la_update_foundation
		end if
		
		dw_list.SetItem(ll_row, "state", ls_state)
		ll_count = ll_count + 1
	end if
	//$$HEX31$$21044204300442044304410420003c044b042000430436043504200033043404350420003d04300434043e0420003f043e043c0435043d044f043b043804$$ENDHEX$$, $$HEX34$$420435043f04350440044c042000370430043f043804480435043c0420003a043e043c043c0435043d04420430044004380439042000320420003f043e043b0435042000$$ENDHEX$$update_foundation
	dw_list.SetItem(ll_row, "update_foundation", ls_update_foundation_new)
	dw_list.SetItem(ll_row, "update_user", sqlca.logid)
	lb_update = True	//$$HEX26$$14043004360435042000350441043b043804200021044204300442044304410420003d04350420003c0435043d044f0435043c04$$ENDHEX$$, $$HEX31$$3d043e0420003d043e0432044b04390420003a043e043c043c0435043d04420420003d04300434043e04200041043e044504400430043d04380442044c04$$ENDHEX$$.
	//ll_row = dw_list.GetSelectedRow(ll_row)
//LOOP

	///////////////////////////////////////////////////////////	
	//$$HEX20$$21044204300440044b04390420003a043e0434042000370430043a0440044b043204300435043c04$$ENDHEX$$.	
	//ld_com_id = NVL(dw_list.object.com_id[ll_row], -1)
	//if ld_com_id <= 0  then GOTO NEXT_ROW	
	//IF dw_list.GetItemString(ll_row, "state")  =  ls_state then GOTO NEXT_ROW
	//if dw_list.GetItemString(ll_row, "state")  = 'R' then
	//	if MessageBox("$$HEX13$$21043c0435043d04300420004104420430044204430441043004$$ENDHEX$$", dw_list.GetItemString(ll_row, "num_agreement") + ": $$HEX7$$2104420430044204430441042000$$ENDHEX$$'$$HEX8$$120420003e0442044704350442043504$$ENDHEX$$' $$HEX21$$3d04350420003c043e04360435044204200031044b0442044c042000380437043c0435043d0435043d04$$ENDHEX$$.~r$$HEX30$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d043804350420003e043f04350440043004460438043804$$ENDHEX$$?", & 
	//						Question!, YesNo!) <> 1 then EXIT
	//	GOTO NEXT_ROW
	//end if
		
 	NEXT_ROW:
	if lb_update then
		if ls_state = "$$HEX19$$1e0441043d043e04320430043d04380435042000380437043c0435043d0435043d0438043904$$ENDHEX$$" then	//$$HEX19$$1f0440043e04410442043e0420003c0435043d044f0435043c0420003f043e043b0435042000$$ENDHEX$$"$$HEX19$$1e0441043d043e04320430043d04380435042000380437043c0435043d0435043d0438043904$$ENDHEX$$", $$HEX17$$41044204300442044304410420003d0435042000420440043e043304300435043c04$$ENDHEX$$.	
			update ais_commission set update_user = suser_name(), update_foundation = :ls_update_foundation_new		//SUPRT-6426. $$HEX8$$2304310438044004300435043c042000$$ENDHEX$$set state = :ls_state, 
			WHERE com_id = :ll_com_id			//ld_com_id		//$$HEX8$$12043e044204200031043b0438043d04$$ENDHEX$$, $$HEX2$$38043704$$ENDHEX$$-$$HEX67$$3704300420004d0442043e04390420003d04350442043e0447043d043e0441044204380420003204350441044c04200041044b044004200031043e044004200031044b043b042000410420003d043504380437043c0435043d0435043d04380435043c042000410442043004420443044104300420003a043e04410438044104410438043904$$ENDHEX$$.
			USING sqlca;
		else
			//sqlca.AutoCommit = TRUE
			update ais_commission set state = :ls_state, update_user = suser_name(), update_foundation = :ls_update_foundation_new		//:ls_update_foundation
			WHERE com_id = :ll_com_id			//ld_com_id		//$$HEX8$$12043e044204200031043b0438043d04$$ENDHEX$$, $$HEX2$$38043704$$ENDHEX$$-$$HEX67$$3704300420004d0442043e04390420003d04350442043e0447043d043e0441044204380420003204350441044c04200041044b044004200031043e044004200031044b043b042000410420003d043504380437043c0435043d0435043d04380435043c042000410442043004420443044104300420003a043e04410438044104410438043904$$ENDHEX$$.
			USING sqlca;
			//sqlca.AutoCommit = False
		end if
	
		IF sqlca.sqlcode <> 0 THEN
			ls_error = NVL(sqlca.sqlerrtext, "")
			//sqlca.of_rollback()			//$$HEX6$$17043004470435043c042000$$ENDHEX$$rollback $$HEX38$$34043b044f042000370430043f0440043e044104300420003d0430042000380437043c0435043d0435043d043804350420003e0434043d043e04390420004204300431043b04380446044b04$$ENDHEX$$? $$HEX21$$1e043d043004200038042000420430043a0420003d04350420003c0435043d044f043b04300441044c04$$ENDHEX$$, $$HEX16$$350441043b043804200031044b043b04300420003e044804380431043a043004$$ENDHEX$$.
			IF MessageBox("$$HEX20$$1e044804380431043a043004200041043c0435043d044b0420004104420430044204430441043004$$ENDHEX$$", dw_list.GetItemString(ll_row, "num_agreement") + & 
													  ": $$HEX20$$3e044804380431043a043004200041043c0435043d044b0420004104420430044204430441043004$$ENDHEX$$~r" + ls_error + "~r~r$$HEX30$$1f0440043e0434043e043b043604380442044c04200032044b043f043e043b043d0435043d043804350420003e043f04350440043004460438043804$$ENDHEX$$?", & 
								Question!, YesNo!) <> 1 then EXIT
		ELSE
			sqlca.of_commit()		//$$HEX10$$100420004d0442043e0420003d04300434043e04$$ENDHEX$$, $$HEX11$$3f043e0442043e043c04430420003a0430043a042000$$ENDHEX$$sqlca.AutoCommit = False
			//dw_list.SetItem(ll_row, "state", ls_state)
			//dw_list.SetItem(ll_row, "update_foundation", ls_update_foundation)
			//dw_list.SetItem(ll_row, "update_user", sqlca.logid)
		END IF
	end if
	ll_row = dw_list.GetSelectedRow(ll_row)
LOOP

//if ll_count > 0 then 
		dw_list.ResetUpdate()
//		MessageBox("$$HEX17$$180437043c0435043d0435043d043804350420004104420430044204430441043004$$ENDHEX$$", "$$HEX14$$180437043c0435043d0435043d042000410442043004420443044104$$ENDHEX$$, $$HEX5$$4104420440043e043a04$$ENDHEX$$: " + string(ll_count) )	
//end if
if ls_state = "$$HEX19$$1e0441043d043e04320430043d04380435042000380437043c0435043d0435043d0438043904$$ENDHEX$$" then
	MessageBox("$$HEX15$$180437043c0435043d0435043d043804350420003f043e043b044f042000$$ENDHEX$$'$$HEX19$$1e0441043d043e04320430043d04380435042000380437043c0435043d0435043d0438043904$$ENDHEX$$'", "$$HEX9$$180437043c0435043d0435043d043e042000$$ENDHEX$$, $$HEX5$$4104420440043e043a04$$ENDHEX$$: " + string(ll_count) + "~r~n$$HEX11$$1d0435042000380437043c0435043d0435043d043e04$$ENDHEX$$, $$HEX5$$4104420440043e043a04$$ENDHEX$$: " + string(ll_count_bad))	
else
	MessageBox("$$HEX26$$180437043c0435043d0435043d04380435042000410442043004420443044104300420003a043e043c0438044104410438043904$$ENDHEX$$", "$$HEX14$$180437043c0435043d0435043d042000410442043004420443044104$$ENDHEX$$, $$HEX5$$4104420440043e043a04$$ENDHEX$$: " + string(ll_count) + "~r~n$$HEX17$$1d0435042000380437043c0435043d0435043d042000410442043004420443044104$$ENDHEX$$, $$HEX5$$4104420440043e043a04$$ENDHEX$$: " + string(ll_count_bad))	
end if

return 0
end event

type st_state from statictext within w_import_report
integer x = 1815
integer y = 1992
integer width = 206
integer height = 52
boolean bringtotop = true
integer textsize = -8
integer weight = 700
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 8388608
long backcolor = 67108864
string text = "$$HEX6$$210442043004420443044104$$ENDHEX$$"
alignment alignment = right!
boolean focusrectangle = false
end type

type ddlb_state from dropdownlistbox within w_import_report
integer x = 2030
integer y = 1980
integer width = 750
integer height = 408
integer taborder = 50
boolean bringtotop = true
integer textsize = -8
integer weight = 700
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
boolean sorted = false
string item[] = {"$$HEX5$$3d043e0432044b043904$$ENDHEX$$","$$HEX7$$3f04400438043d044f0442043e04$$ENDHEX$$","$$HEX9$$3e0442043a043b043e043d0435043d043e04$$ENDHEX$$","$$HEX8$$3e0442043b043e04360435043d043e04$$ENDHEX$$","$$HEX19$$1e0441043d043e04320430043d04380435042000380437043c0435043d0435043d0438043904$$ENDHEX$$"}
borderstyle borderstyle = stylelowered!
end type

type ln_1 from line within w_import_report
long linecolor = 8421504
integer linethickness = 4
integer beginy = 120
integer endx = 4110
integer endy = 120
end type

type ln_2 from line within w_import_report
long linecolor = 16777215
integer linethickness = 4
integer beginy = 124
integer endx = 4110
integer endy = 124
end type

type ln_3 from line within w_import_report
long linecolor = 8421504
integer linethickness = 4
integer beginy = 564
integer endx = 4110
integer endy = 564
end type

type ln_4 from line within w_import_report
long linecolor = 16777215
integer linethickness = 4
integer beginy = 568
integer endx = 4110
integer endy = 568
end type

type uo_proc from uo_async_process within w_import_report
boolean visible = true
integer x = 46
integer y = 596
integer width = 3982
integer height = 76
integer taborder = 30
long backcolor = 553648127
borderstyle borderstyle = styleraised!
string is_shared_name = "myshared"
string is_operation_name = "READ_FILE"
end type

on uo_proc.destroy
call uo_async_process::destroy
end on

type st_bar from statictext within w_import_report
integer x = 18
integer y = 580
integer width = 4032
integer height = 104
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 8388608
long backcolor = 134217730
boolean border = true
borderstyle borderstyle = stylelowered!
boolean focusrectangle = false
end type

type st_1 from statictext within w_import_report
integer x = 2683
integer y = 600
integer width = 1339
integer height = 68
boolean bringtotop = true
integer textsize = -8
integer weight = 400
fontcharset fontcharset = russiancharset!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "MS Sans Serif"
long textcolor = 8388608
long backcolor = 553648127
string text = "$$HEX51$$1e0442043c043504470435043d043d044b0435042000370430043f0438044104380420003e044104420430044e04420441044f0420003204200041043f04380441043a04350420003f0440043804200041043c0435043d04350420004404300439043b043004$$ENDHEX$$"
alignment alignment = center!
boolean focusrectangle = false
end type

type cbx_ignore_original from checkbox within w_import_report
integer x = 3218
integer y = 320
integer width = 727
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
string text = "$$HEX25$$12043a043b044e04470430044f0420001a041204200031043504370420003e0440043804330438043d0430043b043e043204$$ENDHEX$$"
boolean checked = true
end type

type cbx_all_base from checkbox within w_import_report
integer x = 3218
integer y = 476
integer width = 869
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
string text = " $$HEX28$$1f043e043a0430043704300442044c0420003e0441043d043e04320430043d0438044f042000380437043c0435043d0435043d0438043904$$ENDHEX$$"
end type

event clicked;// SYBASE-19108  $$HEX38$$1a043e044004400435043a044204380440043e0432043a04300420003e0441043d043e04320430043d0438044f04200034043b044f042000380437043c0435043d0435043d04380439042000$$ENDHEX$$($$HEX8$$3804370420004404300439043b043004$$ENDHEX$$) ABogachenkov 10.04.2026
if this.checked then
	dw_list.Object.update_foundation.Height.AutoSize = "Yes"
	dw_list.Object.DataWindow.Detail.Height.AutoSize = "Yes"
else
	//dw_list.Object.DataWindow.Detail.Height.AutoSize = "No"
	dw_list.Object.update_foundation.Height.AutoSize = "No"
end if
end event

