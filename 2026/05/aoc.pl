#!/usr/bin/env perl
use warnings FATAL => 'all';
use strict;
use v5.10;
use lib "../../lib-perl";
no warnings 'portable';
use AoC::Helpers qw/:all/;

#use Carp::Always qw/carp verbose/;
use Algorithm::Combinatorics
  qw/variations_with_repetition permutations combinations/;
$; = $" = ',';

my $file = shift // "input.txt";

my $reader = \&read_stuff;
my $i = $reader->($file);
my $i2 = $reader->($file);

sub read_stuff {
  my $file = shift;
  my $in = read_lines($file)->[0];
  return [split /\s+/, $in];
}

sub press {
  my ($p) = @_;
  my $a = 0;
  for my $t (@$p) {
    $a = button($t, $a);
  }
  return $a;
}

sub button {
  my ($t, $a) = @_;
  $t =~ s/[\[\]]//g;
  if ($t =~ /^(\d+)$/) {
    if ($a == 0) {
      $a = $1;
    } else {
      $a .= $1;
    }
  } elsif ($t =~ /^\/(\d+)$/) {
    $a = int($a / $1);
  } elsif ($t =~ /^\*(\d+)$/) {
    $a = int($a * $1);
  } elsif ($t =~ /^(\d+)->(\d+)$/) {
    my $r = $2;
    $a =~ s/$1/$r/g;
  } elsif ($t =~ /^oct$/) {
    $a = sprintf "%o", $a;
  } elsif ($t =~ /^bksp$/) {
    if ($a < 10) {
      $a = 0;
    } else {
      $a = substr $a, 0, 1;
    }
  }
  return $a;
}

sub calc {
  my ($in) = @_;
  my $p1 = 0;
  my @c = variations_with_repetition($in, 3);
  my %s;
  for my $l (@c) {
    my $p = press($l);
    $s{$p}++;
  }
  $p1 = sum keys %s;
  my $p2 = 0;
  my @todo = (0);
  %s = ();
  while (@todo) {
    my $c = shift @todo;
    for my $b (@$in) {
      my $a = button($b, $c);
      next if (length $a > 4);
      next if (exists $s{$a});
      $s{$a}++;
      push @todo, $a;
      $p2 += $a;
    }
  }
  return [$p1, $p2];
}

RunTests(sub {my $f = shift; calc($reader->($f), @_)}) if (TEST);

my $res = calc($i);
printf "Part 1: %s\nPart 2: %s\n", @$res;
