<%@ Page Title="Salary Processing" Language="C#" MasterPageFile="~/payroll_nested.master" AutoEventWireup="true" CodeBehind="salary_processing.aspx.cs" Inherits="SigmaERP.payroll.salary.salary_processing" %>
<%@ Register Assembly="ComplexScriptingWebControl" Namespace="ComplexScriptingWebControl" TagPrefix="cc1" %>
<%@ Register assembly="AjaxControlToolkit" namespace="AjaxControlToolkit" tagprefix="asp" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        #cblEmpType label { margin: 0 14px 0 4px; font-weight: normal; }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="server">
     <asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="false" ></asp:ScriptManager>
    <asp:UpdatePanel ID="uplMessage" runat="server">
        <ContentTemplate>
            <p class="message" id="lblMessage" clientidmode="Static" runat="server"></p>
        </ContentTemplate>
    </asp:UpdatePanel>
    <div class="row">
                  <div class="col-md-12 ds_nagevation_bar">
               <div style="margin-top: 5px">
                   <ul>
                       <li><a href="/default.aspx">Dashboard</a></li>
                    
                       <li> <a class="seperator" href="#"></a>/</li>                  
                        <li><a href="<%= Session["__topMenuforSalary__"] %>">Salary</a></li>
                        <li> <a class="seperator" href="#"></a>/</li>
                       <li> <a href="#" class="ds_negevation_inactive Pactive">Salary Processing</a></li>
                   </ul>               
             </div>          
             </div>
       </div>
        <div class="main_box Mbox">
        <div class="main_box_header PBoxheader">
            <h2 runat="server" id="heading">Salary Processing </h2>
        </div>
    	<div class="main_box_body Pbody">
            <div class="main_box_content">
                <asp:UpdatePanel ID="up2" runat="server" UpdateMode="Conditional">
                        <Triggers>                           
                            <asp:AsyncPostBackTrigger ControlID="ddlCompanyList" />
                           <%-- <asp:AsyncPostBackTrigger ControlID="btnGenerate" />--%>
                            <asp:PostBackTrigger ControlID="btnGenerate" />
                            <asp:AsyncPostBackTrigger ControlID="rblProcessOn" />                           
                            <asp:AsyncPostBackTrigger ControlID="ddlEmpCardNo" />                           
                        </Triggers>
                        <ContentTemplate>
                           <div class="bonus_generation" style="width: 66%; margin: 0px auto;">   
                              
                                <table runat="server" visible="true" id="tblGenerateType"  style="width:80%; margin:0px auto"> 
                                   
                                    <tr>
                                         <td>
                                            Process On
                                        </td>                                      
                                        <td>
                                            <asp:RadioButtonList ID="rblProcessOn" runat="server"  ClientIDMode="Static" RepeatDirection="Horizontal" AutoPostBack="true" OnSelectedIndexChanged="rblProcessOn_SelectedIndexChanged" >
                                                <asp:ListItem Selected="True" Value="0">Regular Employees</asp:ListItem>
                                                <asp:ListItem Value="1">Separation Employees</asp:ListItem>
                                                <asp:ListItem Value="2">Final Settlement</asp:ListItem>
                                            </asp:RadioButtonList>
                                        </td>
                                       
                                    </tr>
                                    <tr>
                                         <td>
                                            Company
                                        </td>
                                      
                                        <td  >
                                            <asp:DropDownList ID="ddlCompanyList" runat="server" AutoPostBack="True" OnSelectedIndexChanged="ddlCompanyList_SelectedIndexChanged" CssClass="form-control select_width" ClientIDMode="Static"  ></asp:DropDownList>
                                        </td>
                                       
                                    </tr>
                                    <tr>
                                        <td> Select Month
                                        </td>
                                        <td>
                                            <asp:DropDownList ID="ddlMonthID" ClientIDMode="Static" CssClass="form-control select_width" runat="server" AutoPostBack="True" OnSelectedIndexChanged="ddlMonthID_SelectedIndexChanged"></asp:DropDownList>

                                            <asp:TextBox CssClass="form-control text_box_width"  ClientIDMode="Static" ID="txtGenerateMonth" runat="server" autocomplete="off" PLaceHolder="To Date (dd-MM-yyyy)"></asp:TextBox>
                                            <asp:CalendarExtender ID="txtGenerateMonth_CalendarExtender" Format="dd-MM-yyyy" runat="server" TargetControlID="txtGenerateMonth">
                                            </asp:CalendarExtender>
                                        </td>
                                    </tr>
                                    <tr id="trEmpType" runat="server">
                                        <td>
                                            Employee Type
                                        </td>
                                        <td>
                                            <%-- none checked = all employee types --%>
                                            <asp:CheckBoxList ID="cblEmpType" runat="server" ClientIDMode="Static" RepeatDirection="Horizontal" RepeatLayout="Flow" CellPadding="4"></asp:CheckBoxList>
                                            <div style="font-size:11px;color:#777;">No type checked = all employee types. Salary period: month setup start date to the selected date.</div>
                                        </td>
                                    </tr>
                                     <tr>                          
                                        <td>
                                            Employee
                                        </td>
                                        <td>
                                            <asp:RadioButtonList ID="rbGenaratingType" runat="server"  AutoPostBack="false" ClientIDMode="Static" onChange="EnableControl(this);" RepeatDirection="Horizontal">
                                                <asp:ListItem Selected="True" Value="0">Full</asp:ListItem>
                                                <asp:ListItem Value="1">Partial</asp:ListItem>
                                            </asp:RadioButtonList>
                                        </td>

                                    </tr>
                                    <tr>
                                        <td>
                                            <asp:TextBox ID="txtEmpCardNo" ClientIDMode="Static" Enabled="false" runat="server" CssClass="form-control text_box_width" PLaceHolder="Type or Select Card No" EnableTheming="True"></asp:TextBox>
                                        </td>
                                        <td>
                                            <asp:DropDownList ID="ddlEmpCardNo" runat="server" Enabled="false" ClientIDMode="Static" Width="310px"  CssClass="form-control select_width" onChange="getCardNo()"></asp:DropDownList>
                                        </td>
                                    </tr>
                                      <tr>
                                        <td>
                                            Excepted Card No
                                        </td>
                                        <td>
                                           <asp:TextBox ID="txtExceptedEmpCardNo"  ClientIDMode="Static" runat="server" CssClass="form-control text_box_width" PLaceHolder="990001,990002,990003,......n" autocomplete="off"></asp:TextBox>
                                        </td>
                                    </tr>
                                     <tr>
                                        <td colspan="3">
                                            <asp:CheckBox runat="server" ClientIDMode="Static" ID="ckbPF" Text="PF" Checked="false" Visible="false"  />
                                            <asp:CheckBox runat="server" ClientIDMode="Static" ID="ckbTiffinBill" Text="Tiffin Bill" Checked="true" Visible="false" />                                      
                                            <asp:CheckBox runat="server" ClientIDMode="Static" ID="ckbNightBill" Text="Night Bill" Checked="true"  Visible="false"/>
                                            <asp:CheckBox runat="server" ClientIDMode="Static" ID="ckbAttendanceBonus" Text="Attendance Bonus" Checked="true" />
                                            <asp:CheckBox runat="server" ClientIDMode="Static" ID="ckbHolidayAllow" Text="Holiday Allowance" Checked="false" Visible="false" />
                                            <asp:CheckBox runat="server" ClientIDMode="Static" ID="ckbLateDeduction" Text="Late Deduction" Checked="true" />
                                            <asp:CheckBox runat="server" ClientIDMode="Static" ID="ckbAdvanceDeduction" Text="Advance Deduction" Checked="true" />
                                            <asp:CheckBox runat="server" ClientIDMode="Static" ID="ckbStampDeduction" Text="Stamp Deduction" Checked="true" />
                                        </td>
                                    </tr>
                                      <tr>
                                        <td colspan="3">
                                            <asp:CheckBox runat="server" ClientIDMode="Static" ID="ckbSpecialGrossPer" Text="Special Gross (%)" Checked="false" />
                                       <asp:TextBox runat="server" ID="txtSpecialGrossPer" placeholder="%" CssClass="form-control text_box_width" Text="60"></asp:TextBox>
                                        </td>
                                    </tr>

                                          <tr id="Tr1" runat="server" visible="false">
                                        <td>
                                            Tiffin not count (Card no) 
                                        </td>
                                        <td>
                                           <asp:TextBox runat="server" ID="txtNotTiffinCardno" placeholder="0000,0001,......,nnnn" CssClass="form-control text_box_width"></asp:TextBox>
                                        </td>
                                    </tr>

                                    <tr>
                                        <td>
                                           
                                        </td>
                                        <td>
                                            <asp:Image ID="imgLoading" runat="server" ImageUrl="~/images/loading.gif" ClientIDMode="Static"  />
                                        </td>
                                    </tr>
                                </table>

                               <div style="display:flex; justify-content:flex-end; margin-top:10px;width:89%">
                                   <asp:Button ID="btnGenerate" CssClass="Pbutton" ClientIDMode="Static" runat="server" Text="Process Salary" OnClientClick="return processing();"  OnClick="btnGenerate_Click" />                               </div>                                
  
                            </div>                  
                            <div  style="width: 61%; margin: 0px auto; overflow: hidden;display:none">
                                <div style="width: 50%; margin: 0px auto; overflow: hidden">                                  
                                    
                                    <asp:Button ID="Button3" runat="server" Text="Close" PostBackUrl="~/payroll_default.aspx" CssClass="Pbutton" Style="float: left"  Visible="false"/>

                                    <asp:Button ID="btnBDTNoteGenerate" runat="server" Text="BDT Note Generate" CssClass="Pbutton" Style="float: left; width: 166px;" OnClientClick="return validation();" OnClick="btnBDTNoteGenerate_Click" Visible="false" /><br />
                                </div>
                            </div>
                            <br />
                        <hr />
                            <br />
                     <div id="progressbar" style="width:100%;position:relative;"></div>
                     <asp:Label ID="lblM" runat="server" ClientIDMode="Static" Text="" style=" font-weight:bold; position: absolute; margin-top: -23px; margin-left: 22%;"  ></asp:Label>

                            <div class="bonus_generation" style="width: 66%; margin: 0px auto;">   
                            <%-- Repeater instead of GridView: one column per employee type comes from HRD_EmployeeType at runtime --%>
                            <asp:Repeater runat="server" ID="rptSalaryList" OnItemCommand="rptSalaryList_ItemCommand" OnItemDataBound="rptSalaryList_ItemDataBound">
                                <HeaderTemplate>
                                    <table class="gvdisplay1" cellspacing="0" rules="all" border="1" style="width:100%;border-collapse:collapse;">
                                        <tr style="color:White;background-color:#ffa500;height:28px;">
                                            <th scope="col">SL</th>
                                            <th scope="col">Month</th>
                                            <th scope="col">From Date</th>
                                            <th scope="col">To Date</th>
                                            <%# GetEmpTypeHeaderCells() %>
                                            <th scope="col">Total</th>
                                            <th scope="col" style="width:30px;">Delete</th>
                                        </tr>
                                </HeaderTemplate>
                                <ItemTemplate>
                                        <tr>
                                            <td style="text-align:center;"><%# Container.ItemIndex + 1 %></td>
                                            <td><%# Eval("MonthYear") %></td>
                                            <td><%# Eval("FromDate") %></td>
                                            <td><%# Eval("ToDate") %></td>
                                            <%# GetEmpTypeCells(Container.DataItem) %>
                                            <td><%# Eval("Total") %></td>
                                            <td style="text-align:center;">
                                                <asp:Button ID="btnRemove" runat="server" CommandName="Remove" Width="55px" Height="30px" Font-Bold="true" ForeColor="red" Text="Delete" CommandArgument='<%# Eval("ToDate") + "|" + Eval("IsSeperationGeneration") %>' />
                                            </td>
                                        </tr>
                                </ItemTemplate>
                                <FooterTemplate>
                                    </table>
                                </FooterTemplate>
                            </asp:Repeater>
                                </div>
                     </ContentTemplate>
                    </asp:UpdatePanel> 
            </div>
        </div>
    </div>
    <script type="text/javascript">

       $(document).ready(function () {

           $(document).on("keypress", "body", function (e) {
               if (e.keyCode == 13) e.preventDefault();
               // alert('deafault prevented');

           });
           load();
           // Master's EndRequest only shows messages after async postbacks; Process Salary is a full postback
           if ($('#lblMessage').text().length > 1) {
               showMessage($('#lblMessage').text(), '');
           }
       });
       function load() {
           $("#ddlEmpCardNo").select2();
           $("#ddlMonthID").select2();
           $('#imgLoading').hide();
       }
       $('#imgLoading').hide();
    function getCardNo() {

        var e = document.getElementById('ddlEmpCardNo');
        var text = e.options[e.selectedIndex].text;
        var splitValue = text.split(' ');

        document.getElementById('txtEmpCardNo').value = splitValue[0];

    }
    function indivisualvalidation()
    {
        if (validation() == false) return false;
        if ($('#ddlEmpCardNo option:selected').text().length == 0) {
            showMessage("warning->Please Select Card No ");
            $('#ddlEmpCardNo').focus();
            return false;
        }
        return true;
    }
    function validation()
    {
        // Separation and Final Settlement use the month dropdown; the date box is not rendered for them
        if ($("[id*=rblProcessOn] input:checked").val() != 0) {
            if ($('#ddlMonthID').val() == null || $('#ddlMonthID').val().trim().length == 0) {
                showMessage("warning->Please Select Month ");
                $('#ddlMonthID').focus();
                return false;
            }
            return true;
        }
        if ($('#txtGenerateMonth').val().trim().length == 0) {
            showMessage("warning->Please Select Date ");
            $('#txtGenerateMonth').focus();
            return false;
        }
    }
    function EnableControl(e)
    {
        var checked_radio = $("[id*=rbGenaratingType] input:checked");

        if (checked_radio.val() == 0) {
            $("#txtEmpCardNo").prop("disabled", true);
            $("#ddlEmpCardNo").prop("disabled", true);
         
        }
        else {
            $("#txtEmpCardNo").prop("disabled", false);
            $("#ddlEmpCardNo").prop("disabled", false);            
          
        }
    }
    function processing()
    {
        var checked_radio = $("[id*=rbGenaratingType] input:checked");

        if (checked_radio.val() == 0) {
            if (validation() == false) return false;
        }
        else
        {
           if (indivisualvalidation() == false) return false;
        }         
        $('#imgLoading').show();
        return true;
    }
    function ProcessingEnd(total) {
        showMessage("success->Successfully payroll generated of " + total + "");
        $('#imgLoading').hide();
        load();
    }
    function ProcessingEror(total) {
        showMessage("error->" + total + "");
        $('#imgLoading').hide();
        load();
    }
    function goToNewTabandWindow(url) {       
        window.open(url);
        ProcessingEnd();
    }

</script>

</asp:Content>
