#!/usr/bin/env perl
use warnings FATAL => 'all';
use strict;
use v5.10;
use lib "../../lib-perl";
no warnings 'portable';
use AoC::Helpers qw/:all/;

#use Carp::Always qw/carp verbose/;
#use Algorithm::Combinatorics qw/permutations combinations/;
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

sub calc {
  my ($in) = @_;
  my $p1 = 0;
  my $p2 = 0;
  my $h = $in->height();
  my $w = $in->width();

  for my $y (0 .. $h - 2) {
    for my $x (0 .. $w - 1) {
      next unless ($in->get($x, $y) eq '#');
      my $max_dx = min($w - 1 - $x, $h - 1 - $y);
      for my $dx (1 .. $max_dx) {
        my $max_dy = min($x, $h - 1 - $y -$dx);
        for my $dy (0 .. $max_dy) {
          if ( $in->get($x + $dx, $y + $dy) eq '#'
            && $in->get($x + $dx - $dy, $y + $dy + $dx) eq '#'
            && $in->get($x - $dy, $y + $dx) eq '#')
          {
            $p1++ if ($dy==0);
            $p2++;
          }
        }
      }
    }
  }
  return [$p1, $p2];
}

RunTests(sub {my $f = shift; calc($reader->($f), @_)}) if (TEST);

my $res = calc($i);
printf "Part 1: %s\nPart 2: %s\n", @$res;
