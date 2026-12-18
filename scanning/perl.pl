#! /usr/bin/perl
# load CGI module to decode information given by web server
use CGI ':standard';

# constants.
$lprcmd="/usr/bin/lp";
$netpbmdir="/usr/bin";
$jpegdir="/usr/bin";
$scandir="/usr/bin";

$basescandir="/sal/cambridge/scans";
%basehttpdir = (
        "scans" => "",
        "invoices" => "Invoices",
        "pesticides" => "Pesticides",
        );

#$basehttpdir="/pics";

$zcat="gunzip < ";

# get the job number in ...
$job_number = (param("Job_Number")) ? param("Job_Number") : (param("job_number")) ? param("job_number") : "";

#$default_company="SAL";
#
#
%ScanningServers = (
"Air Scanner" => "10.197.0.132",
"Manchester Land Carica" => "salmon192-125",
"Manchester Land Dean" => "10.192.0.111",
"File Upload" => "manstore"
);
#
@PrinterList = (
"pmcopier",
"svoclp4",
"mancopier",
"qalp1",
"mansalfoodlp1"
);

#
#
# Selected Servers
#$scanning_server = "scanpc";
$scanning_server = "salmon192-125";
$lims_server = "limsgate.uk.sgs.com:129";
#$displaying_server = "limsgate.uk.sgs.com:129";
$displaying_server = $ENV{SERVER_NAME} . ($ENV{SERVER_PORT} == 80 ? "" : ":" . $ENV{SERVER_PORT});

# machine constants.
$server_name = $ENV{SERVER_NAME} . ($ENV{SERVER_PORT} == 80 ? "" : ":" . $ENV{SERVER_PORT});
#$server_name = $displaying_server;
$doc_root = $ENV{DOCUMENT_ROOT};
$script_file = $ENV{SCRIPT_NAME};
$referer = $ENV{HTTP_REFERER};

#while (($key, $value) = each %ENV) {
#	print "$key = $value<P>";
#}

sub Line { print "<IMG SRC=\"http://$server_name/images/line.jpg\" width=\"100%\" height=3 name=\"line\">&nbsp;"; }

sub Alphabetically { lc($a) cmp lc($b) }


sub ShowScanningServers
{
  print "<form name=ScannerSelection action=ShowScanningPage>\n";
    if ("$job_number") {
      print "<input type=\"hidden\" name=\"job_number\" value=\"$job_number\">\n";
    }
    print "<Select Name=\"ScanningServer\">\n";
    foreach $key (keys %ScanningServers) 
    {
      print "<option Value=\"$ScanningServers{$key}\">$key</option>\n";
    }
    print "</select>";
    print "<input type=\"submit\" value=\"Go\">";
  print "</form>";
}

sub Cookie_Script {
print <<EOM
<SCRIPT LANGUAGE = "JavaScript">
<!-- 
var exp = new Date();                                   // make new date object
exp.setTime(exp.getTime() + (1000 * 60 * 60 * 24 * 31)); // set it 31 days ahead

// Use this function to retrieve a cookie.
function getCookie(name){
var cname = name + "=";
var dc = document.cookie;
    if (dc.length > 0) {
    begin = dc.indexOf(cname);
        if (begin != -1) {
        begin += cname.length;
        end = dc.indexOf(";", begin);
            if (end == -1) end = dc.length;
            return unescape(dc.substring(begin, end));
        }
    }
return null;
}
    var Company = getCookie("Company");
    if (!Company) { Company = "$default_company"; }

// Use this function to save a cookie.
function setCookie(name, value) {
    document.cookie = name + "=" + escape(value) + "; path=/" +
    ((exp == null) ? "" : "; exp=" + exp.toGMTString());
}
//-->
</SCRIPT>
EOM
;

#// Use this function to delete a cookie.
#function delCookie(name) {
#document.cookie = name + "=; exp=Thu, 01-Jan-70 00:00:01 GMT" +  "; path=/";
#}
#
#//-->
#</SCRIPT>
#EOM
#;
}
