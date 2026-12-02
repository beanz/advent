#!/usr/bin/env perl
use warnings FATAL => 'all';
use strict;
use v5.10;
use lib "../../lib-perl";
no warnings 'portable';
use AoC::Helpers qw/:all/;

#use Carp::Always qw/carp verbose/;
use Algorithm::Combinatorics qw/permutations combinations/;
$; = $" = ',';

my $file = shift // "input.txt";

#my $reader = \&read_stuff;
my $reader = \&read_2024;
my $i = $reader->($file);
my $i2 = $reader->($file);

sub read_stuff {
  my $file = shift;
  my $in = read_lines($file);
  my %m = (lines => $in);
  for my $i (0 .. (@$in - 1)) {
    my $l = $in->[$i];
    print "$i: $l\n";
  }
  return \%m;
}

my @w = split //, qw/roygbv/;

sub move {
  my ($in) = @_;
  my $p1 = 0;
  for my $c (split //, $in) {
    $p1++;
    while ($w[$p1 % 6] ne $c) {
      $p1++;
    }
  }
  return $p1;
}

sub calc {
  my ($in) = @_;

  #dd([$in], [qw/in/]);
  my $p1 = move $in;
  my %c = map {$_ => 0} @w;
  for (split //, $in) {
    $c{$_}++;
  }

  my $p2 = 0;
  my $in2;
  for (qw/r v b g y o/) {
    if ($c{$_}) {
      $p2 += 6*($c{$_}-1);
      $in2 .= $_;
    }
  }
  $p2 += move $in2;
  return [$p1, $p2];
}

RunTests(sub {my $f = shift; calc($reader->($f), @_)}) if (TEST);

my $res = calc($i);
printf "Part 1: %s\nPart 2: %s\n", @$res;
