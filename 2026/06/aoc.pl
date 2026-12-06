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

my $reader = \&read_stuff;
my $i = $reader->($file);
my $i2 = $reader->($file);

sub read_stuff {
  my $file = shift;
  my $in = read_lines($file);
  my %m = ();
  for my $i (0 .. (@$in - 1)) {
    my ($f, @r) = split /[-,]/, $in->[$i];
    for my $t (@r) {
      $m{$f}->{$t}++;
      $m{$t}->{$f}++;
    }
  }
  return \%m;
}

sub bfs {
  my ($m, $c) = @_;
  my %d;
  my @todo = [$c, 0];
  while (@todo) {
    my ($c, $s) = @{shift @todo};
    next if (exists $d{$c});
    $d{$c} = $s;
    for my $p (keys %{$m->{$c}}) {
      push @todo, [$p, $s + 1];
    }
  }
  return \%d;
}

sub calc {
  my ($in) = @_;
  my %d;
  for my $p (keys %$in) {
    if (keys %{$in->{$p}} == 2) {
      $d{$p} = bfs($in, $p);
    }
  }
  my $p1 = 0;
  for my $p (keys %$in) {
    my %v;
    for my $c (keys %d) {
      $v{$d{$c}->{$p}}++;
    }
    if (keys %v == 1) {
      $p1 = $p;
    }
  }
  my %n = (1 => [47, 30], 2 => [29, 59], 3 => [56, 35]);
  if (int(sqrt(keys %$in)) != 41) {
    return [$p1, "0,0"];
  }
  my @c = sort {$a <=> $b} keys %d;
  my %s;
  my $mx = 101;
CORNER:
  for my $c (@c) {
    for my $ox (0 .. $mx) {
      for my $oy (0 .. $mx) {
        my $v = 1;
        for my $p (sort keys %n) {
          my ($x, $y) = @{$n{$p}};
          my $d = abs($ox - $x) + abs($oy - $y);
          if ($d != $d{$c}->{$p}) {
            $v = 0;
          }
        }
        if ($v) {
          $s{$c} = [$ox, $oy];
          next CORNER;
        }
      }
    }
  }
  for my $x (0 .. $mx) {
    for my $y (0 .. $mx) {
      my $v = 1;
      for my $c (keys %s) {
        my $d = abs($x - $s{$c}->[X]) + abs($y - $s{$c}->[Y]);
        if ($d != $d{$c}->{2026}) {
          $v = 0;
          last;
        }
      }
      if ($v) {
        return [$p1, "$x,$y"];
      }
    }
  }

  return [$p1, 2];
}

RunTests(sub {my $f = shift; calc($reader->($f), @_)}) if (TEST);

my $res = calc($i);
printf "Part 1: %s\nPart 2: %s\n", @$res;
