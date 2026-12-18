#!/usr/bin/perl

do 'perl.pl';

# JON: remember to make /dev/bus/usb/007/004 to writable.


#REQUIRES PERL 5.004, sane (scanimage), cjpeg, the pbmplus/netpbm utilities,
#and pnmtopng! See the documentation for details!

#Released under the GNU Public License. Copyright 1998,
#Boutell.Com, Inc.

#REQUIRED CONFIGURATION

#scanimage command, including device
#$scanimage = "$scandir/scanimage -d canon:/dev/scanner";
$scanimage = "$scandir/scanimage";

#NO CHANGES REQUIRED BELOW HERE

$t = &safenum(param("t"));
$l = &safenum(param("l"));
$b = &safenum(param("b"));
$r = &safenum(param("r"));
$q = &safenum(param("q"));
$th = &safenum(param("th"));
$ty = param("ty");
$color = param("color");

if ($ty eq "gif") {
	$conv = "$netpbmdir/ppmquant 256 | $netpbmdir/ppmtogif";
	$gifc = " checked";
} elsif ($ty eq "png") {
	$conv = "$netpbmdir/pnmtopng";
	$pngc = " checked";
} else {
	$ty = "jpeg";
	$conv = "$jpegdir/cjpeg -quality $q";
	$jpegc = " checked";
}
	
$res = &safenum(param("res"));

$img = &safenum(param("img"));

$submit = param("submit");

if (($color ne "Color") && ($color ne "Gray") && ($color ne "LineArt")) {
	$color = "Color";
}

if ($color eq "LineArt") {
	# cjpeg hates pbm
	$conv = "$netpbmdir/pbmtopgm 1 1 | " . $conv;
}

# rgbi:1/1/1 

if ($img) {
	print "Content-type: image/$ty\n\n";
	$ol = $l * 25.4;
	$ot = $t * 25.4;
	$ox = ($r - $l) * 25.4;
	$oy = ($b - $t) * 25.4;
	$cmd = "($scanimage -l $ol -t $ot -x $ox -y $oy " .
		"--threshold $th --resolution $res " .
		"--mode $color | $conv) 2> /tmp/$$.errors |";
	open(IN, $cmd);
	$good = 0;
	while (read IN, $line, 16384) {
		print $line;
		$good = 1;
	}
	close(IN);
	if (!$good) {
		if ($color eq "LineArt") {
			$cmd = "$netpbmdir/pbmtext < /tmp/$$.errors | " .
				" $conv |";
		} else {
			$cmd = "$netpbmdir/pbmtext < /tmp/$$.errors | " .
				" $netpbmdir/pbmtopgm 1 1 | $conv |";
		}
		open(IN, $cmd);
		while (read IN, $line, 16384) {
			print $line;
		}
		close(IN);
	}
	unlink("/tmp/$$.errors");		
} else {
	print "Content-type: text/html\n\n";
	print "<title>SANE Scanner CGI Interface</title>\n";
	if ($submit ne "")  {
		# A random cookie to make the URL unique,
		# so the browser never caches the result.
		$cookie = time . "," . $$;
		$url = "$script_file?l=$l&t=$t&r=$r&b=$b&q=$q&th=$th" .
			"&color=$color&color=$color&res=$res&img=1&ty=$ty&" .
			"cookie=$cookie";
		print "<img src=\"$url\"><p>\n";
	}
	if ($l eq "") {
		$l = 0;
	}
	if ($t eq "") {
		$t = 0;
	}
	if ($r eq "") {
		$r = 8;
	}
	if ($b eq "") {
		$b = 11;
	}
	if ($res eq "") {
		$res = 300;
	}
	if ($ty eq "") {
		$ty = "jpeg";
	}
	if ($th eq "") {
		$th = "200";
	}
	if ($q eq "") {
		$q = "95";
	}
	if ($color eq "Color") {
		$cchecked = "checked";
	}
	if ($color eq "LineArt") {
		$lchecked = "checked";
	}
	if ($color eq "Gray") {
		$gchecked = "checked";
	}
print <<EOM
	<form action=$script_file method=POST>
	<input name=l value="$l" size=5> Left "<BR>
	<input name=t value="$t" size=5> Top "<BR>
	<input name=r value="$r" size=5> Right " (max 8.5)<BR>
	<input name=b value="$b" size=5> Bottom " (max 11.65)<BR>
	<input name=th value="$th" size=5> Threshold " (max ?)<BR>
	<input name=res value="$res" size=5> Resolution (dpi) (max $maxres)<br>
	<input name=ty type=radio value="gif" $gifc> GIF
	<input name=ty type=radio value="jpeg" $jpegc> JPEG
	<input name=q value="$q" size=3> JPEG Quality (0-100)
	<input name=ty type=radio value="png" $pngc> PNG<br>
	<input name=color type=radio value="Color" $cchecked> Color
	<input name=color type=radio value="Gray" $gchecked> Gray
	<input name=color type=radio value="LineArt" $lchecked> Line Art<br>
	<input type=submit name="submit" value="Scan Now">
	</form>
EOM
;
}

sub safenum {
	my($arg) = @_;
	$arg =~ s/[^0-9\.\-\+]//g;
	return $arg;
}
