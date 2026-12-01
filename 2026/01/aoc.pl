#!/usr/bin/env perl
use warnings FATAL => 'all';
use strict;
use v5.10;
use lib "../../lib-perl";
no warnings 'portable';
use AoC::Helpers qw/:all/;

$; = $" = ',';

my $file = shift // "input.txt";

my $reader = \&read_2024;
my $i = $reader->($file);

sub calc {
  my ($in) = @_;
  my %c;
  for (@$in) {
    $c{$_}++;
  }
  my @a = sort { $c{$b} <=> $c{$a} } keys %c;
  my $p1 = $a[0]*$a[1]*$a[2];
  @a = reverse @a;
  my $p2 = $a[0]*$a[1]*$a[2];
  return [$p1, $p2];
}

RunTests(sub { my $f = shift; calc($reader->($f), @_) }) if (TEST);

my $res = calc($i);
printf "Part 1: %s\nPart 2: %s\n", @$res;
