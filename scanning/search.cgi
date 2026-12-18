#!/usr/bin/perl
print "Content-type: text/html\r\n\r\n";

do 'perl.pl';
&Cookie_Script;

$Job_Number = &param("job_number");
$submitted = &param("submit");

if (-d "$basescandir/$Job_Number" && ($submitted eq "Submit" || $Job_Number ne "")) {
    &To_Dir;
} else {
    &HTMLBegin;
    if ($submitted eq "Submit" || $Job_Number ne "") { 
        &CantFind; 
    } else {
        print "<title>Quick Selector</title>";
    }
    &HTMLEnd;
}

sub To_Dir {
print <<EOM
<HTML>
<script language="JavaScript">

function SelectDir() {
    window.opener.location="http://$server_name/cgi-bin/Display_Picture_Directories?dir=$basescandir/$Job_Number";
    close();
}
</script>
<body onLoad="SelectDir();">
</body>
</html>
EOM
;
}

sub HTMLBegin {
print <<EOM
<html>
<head>
   <meta http-equiv="Content-Type" content="text/html; charset=iso-8859-1">
   <meta name="GENERATOR" content="Mozilla/4.5 [en] (X11; I; SunOS 5.7 i86pc) [Netscape]">
</head>
</script>

<body text="#000040" bgcolor="#C2B2BB" link="#000080" vlink="#0000FF">
<form action="$script_file" METHOD=POST Name="search_form">
<center><table BORDER CELLSPACING=0 CELLPADDING=0 COLS=1 WIDTH="100%" NOSAVE >
<tr NOSAVE>
<td COLSPAN="2" NOSAVE>
<center>Enter Job Number:&nbsp;<input SIZE=20 NAME="job_number" VALUE=$Job_Number></center>
</td>
</tr>

<tr>
<td COLSPAN="2">
<center><input TYPE="submit" NAME="submit" VALUE="Submit" onClick=""></center>
</td>
</tr>
</table></center>
<p></form>
EOM
;
}

sub CantFind {
print "<title>Can't Find Job: $Job_Number</title>";
print "<CENTER><H3>Can't Find Job: $Job_Number.<P> Please correct and type again.<P></H3></CENTER>";
}

sub HTMLEnd {
print <<EOM
</body>
<script language="JavaScript">
   window.focus();
   squ = document.search_form.elements['job_number'];
   squ.select();
   squ.focus();
</script>
</html>
EOM
;
}
