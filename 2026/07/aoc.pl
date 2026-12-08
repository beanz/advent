#!/usr/bin/env perl
use warnings FATAL => 'all';
use strict;
use v5.10;
use lib "../../lib-perl";
no warnings 'portable';
use AoC::Helpers qw/:all/;
use Gauss;

#use Carp::Always qw/carp verbose/;
#use Algorithm::Combinatorics qw/permutations combinations/;
$; = $" = ',';

my $file = shift // "input.txt";

my $reader = \&read_equations;
my $i = $reader->($file);

sub read_equations {
  my $file = shift;
  my $in = read_lines($file);
  my $g = Gauss->new();
  for my $i (0 .. (@$in - 1)) {
    my $l = $in->[$i];
    my @w = split /\s+/, $l;
    my $p = shift @w;
    shift @w;
    if ($w[0] eq 'at') {
      my ($x, $y) = split /,/, $w[1];
      $g->equation({$p => 1}, $x, $y);
    } elsif ($w[0] eq 'between') {
      $g->equation({$p => 2, $w[1] => -1, $w[3] => -1}, 0, 0);
    } elsif ($w[1] eq 'from') {
      my ($dx, $dy) = split /,/, $w[0];
      $g->equation({$p => 1, $w[2] => -1}, $dx, $dy);
    } else {
      die "$i: $l\n";
    }
  }
  return $g;
}

sub calc {
  my ($g) = @_;

  my ($p1, $p2) = ('-1,-1', '-1,-1');
  my $s1 = $g->solve('SHOVEL');
  if (defined $s1) {
    $p1 = "@{$s1}";
  }
  my $s2 = $g->solve('X');
  if (defined $s2) {
    $p2 = "@{$s2}";
  }
  return [$p1, $p2];
}

RunTests(sub {my $f = shift; calc($reader->($f), @_)}) if (TEST);

my $res = calc($i);
printf "Part 1: %s\nPart 2: %s\n", @$res;
