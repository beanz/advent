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
my $reader = \&read_lines;
my $i = $reader->($file);
my $i2 = $reader->($file);

my $MAX64 = 9223372036854775807;
my $MIN64 = -$MAX64 - 1;

sub offset {
  use integer;
  my ($lo, $hi, $delta) = @_;
  return ([$lo, $hi]) if ($delta == 0);

  if ($delta > 0) {
    my $overflow_start = $MAX64 - $delta + 1;
    return ([$lo + $delta, $hi + $delta]) if ($hi < $overflow_start);
    return (
      [$MIN64 + ($lo - $overflow_start), $MIN64 + ($hi - $overflow_start)])
      if ($lo >= $overflow_start);
    return ([$lo + $delta, $MAX64], [$MIN64, $MIN64 + ($hi - $overflow_start)]);
  }
  my $underflow_end = $MIN64 - $delta - 1;
  return ([$lo + $delta, $hi + $delta]) if ($lo > $underflow_end);
  return ([$MAX64 - ($underflow_end - $lo), $MAX64 - ($underflow_end - $hi)])
    if ($hi <= $underflow_end);
  return ([$MAX64 - ($underflow_end - $lo), $MAX64], [$MIN64, $hi + $delta]);
}

sub neg {
  use integer;
  my ($lo, $hi) = @_;
  return ([-$hi, -$lo]) if ($lo > $MIN64);
  return ([$MIN64, $MIN64]) if ($hi == $MIN64);
  return ([$MIN64, $MIN64], [-$hi, $MAX64]);
}

sub merge {
  return () unless @_;
  my @s = sort {$a->[MIN] <=> $b->[MIN]} @_;
  my @m = shift @s;
  for my $r (@s) {
    if ($r->[MIN] <= $m[-1][MAX] + 1) {
      $m[-1][MAX] = $r->[MAX] if ($r->[MAX] > $m[-1][MAX]);
    } else {
      push @m, $r;
    }
  }
  return @m;
}

sub calc {
  my ($in) = @_;
  my $p1 = 2026;
  for my $l (@$in) {
    if ($l =~ / if acc < (-?\d+)$/) {
      next unless ($p1 < $1);
    } elsif ($l =~ / if acc > (-?\d+)$/) {
      next unless ($p1 > $1);
    }
    if ($l =~ /= (-?\d+)/) {
      $p1 = $1 - $p1;
    } elsif ($l =~ /\+ (-?\d+)/) {
      $p1 += $1;
    } else {
      die "L: $l\n";
    }
  }

  my @p2 = ([2026, 2026]);
  for my $l (reverse @$in) {
    my ($cmp, $lim);
    if ($l =~ s/ if acc < (-?\d+)$//) {
      ($cmp, $lim) = ('<', $1);
    } elsif ($l =~ s/ if acc > (-?\d+)$//) {
      ($cmp, $lim) = ('>', $1);
    }

    my ($op, $v);
    if ($l =~ /= (-?\d+)/) {
      ($op, $v) = ('sub', $1);
    } elsif ($l =~ /\+ (-?\d+)$/) {
      ($op, $v) = ('add', $1);
    } else {
      die "L: $l\n";
    }

    my @np2;
    for my $r (@p2) {
      my ($lo, $hi) = @$r;

      if (defined $cmp) {
        if ($cmp eq '<') {
          push @np2, [max($lo, $lim), $hi] if ($hi >= $lim);
        } else {
          push @np2, [$lo, min($hi, $lim)] if ($lo <= $lim);
        }
      }

      my @inv;
      if ($op eq 'add') {
        @inv = offset($lo, $hi, -$v);
      } else {
        for my $neg (neg($lo, $hi)) {
          push @inv, offset($neg->[0], $neg->[1], $v);
        }
      }

      for my $ir (@inv) {
        my ($ilo, $ihi) = @$ir;
        if (!defined $cmp) {
          push @np2, [$ilo, $ihi];
        } elsif ($cmp eq '<') {
          push @np2, [$ilo, min($ihi, $lim - 1)] if ($ilo < $lim);
        } else {
          push @np2, [max($ilo, $lim + 1), $ihi] if ($ihi > $lim);
        }
      }
    }

    @p2 = merge(@np2);

    #print join(',', map {$_->[MIN] . "-" . $_->[MAX]} @p2), "\n";
  }

  my $p2 = 0;
  for my $r (@p2) {
    $p2 += ($r->[1] - $r->[0] + 1);
  }
  return [$p1, $p2];
}

RunTests(sub {my $f = shift; calc($reader->($f), @_)}) if (TEST);

my $res = calc($i);
printf "Part 1: %s\nPart 2: %s\n", @$res;
