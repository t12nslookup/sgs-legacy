#!/usr/bin/perl

# RDEV -- remail.cgi 96.11.28 (Happy Thanksgiving)
# John-Michael Keyes jk@infohiway.com
# Note to sysadmins: This is pretty vanilla Perl. The whole point
# is to let javascript do the pre-processing and the script simply
# bounces to sendmail or something
MAIN:
{
&getinput;
&startup;
&mailit;
&appendlog;
&show_next_page;
}

sub startup
{
#OK, fill in these variables to customize this program to your script.

	#on most unix machines the mail program will be here: Macintosh or NT will 
	#be something a little different...
$mail_program='/lib/sendmail -t';

	#this is where you want the form mailed.
$your_email='jadams';

	#this can be your name, or if you use a mail program that filters email,
	#you might want to put a keyword here. 
$your_name='Jon Adams';

	#here we look for a variable called remailer_sender and if it exists we
	#chop at the first space. or replace the $input{'remailer_sender'} with your
	#own from line.
#$input{'remailer_sender'}=~s/\s*// if defined($input{'remailer_sender'});
#$from_line="$input{'remailer_sender'}";
$from_line="Scanner_Machine";

	#this will be on the subject line of the email you receive, or if you use 
	#a mail program that filters email, you might want to put a keyword here. 
$your_subject='Scanned Picture Modifications';

	#this is the full address of the page that appears after mail is sent.
$your_reply_page=$input{'before_mailer'};
$timer=time;
$|=1;

}

sub getinput 
{
	#parse the variable buffer both get and post
	if ($ENV{'REQUEST_METHOD'} eq "GET"){$bigcontent = $ENV{'QUERY_STRING'};}
	else {read(STDIN, $bigcontent, $ENV{'CONTENT_LENGTH'});}
	@content = split(/&/, $bigcontent);
	foreach $content (@content)
	{
	    ($name, $value)= split(/=/,$content);
	    $value =~ tr/+/ /;
	    $value =~ s/%([a-fA-F0-9][a-fA-F0-9])/pack("C", hex($1))/eg;
	    $input{$name}=$value;
	}
}

sub mailit
{
    open (MAIL,"|$mail_program $your_email");
    print MAIL <<EOT;
To:      $your_name<$your_email>
From:    $from_line
Subject: $your_subject

EOT
    while(($form_name,$user_input)=each(%input))
    {
        #a form variable called delimited will format your mail.
        if ($input{'delimited'} eq 'comma' || $input{'delimited'} eq 'tab')
        {
            #transform returns and linefeeds to spaces for delimiting fields
            $user_input=~s/\r+|\n+|\f+/ /g;
            print MAIL "'$user_input'," if $input{'delimited'} eq 'comma';
            print MAIL "$user_input\t" if $input{'delimited'} eq 'tab';
        }
        else
        {
            $user_input =~ s/pics/scans/ if $form_name eq "PICTURE_NAME";
            print MAIL "$form_name: $user_input\n";	
        }
    }
}

sub appendlog
{
    $log_file=">> /scans/logs/mail.log";
    $name = $input{'name'};
    ($text = $input{'text'}) =~ s/\r+|\n+|\f+/ /g;
    ($pic_name = $input{'PICTURE_NAME'}) =~ s/pics/scans/;

    open (MAILLOG,$log_file);
    print MAILLOG "$name : $pic_name : $text\n";
    close (MAILLOG);
}

sub show_next_page
{
  if ($your_reply_page ne "") {
    print "Location: $your_reply_page\n\n";
  } else {
    print <<EOM
Content-type: text/html\r\n\r\n
<HTML>
<script language="Javascript">
<!--
function SentMailClose() {
    top.alert(\"Email Sent Successfully\");
    close();
}
//-->
</script>
<BODY OnLoad="SentMailClose();"><H2><CENTER>Email Sent</CENTER></H2></BODY>
</HTML>
EOM
;
  }
}
