#! /usr/bin/perl
# load CGI module to decode information given by web server
#use CGI ':standard';

# constants.
$lprcmd="/usr/bin/lp";
$netpbmdir="/opt/sfw/netpbm/bin";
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

%ScanningServers = (
"Air Scanner" => "10.197.0.132",
"Manchester Land Carica" => "salmon192-125",
"Manchester Land Dean" => "10.192.0.111",
"File Upload" => "manstore"
);

sub Line { print "<IMG SRC=\"http://$server_name/images/line.jpg\" width=\"100%\" height=3 name=\"line\">&nbsp;"; }

sub Alphabetically { lc($a) cmp lc($b) }

#sub ShowScanningServers
#{
#  print "<form name=ScannerSelection action=ShowScanningPage>\n";
#    if ("$job_number") {
#      print "<input type=\"hidden\" name=\"job_number\" value=\"$job_number\">\n";
#    }
#    print "<Select Name=\"ScanningServer\">\n";
#    foreach $key (keys %ScanningServers) 
#    {
#      print "<option Value=\"$ScanningServers{$key}\">$key</option>\n";
#    }
#    print "</select>";
#    print "<input type=\"submit\" value=\"Go\">";
#  print "</form>";
#}

