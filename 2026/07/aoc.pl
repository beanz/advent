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

my $reader = \&read_equations;
my $i = $reader->($file);

sub read_equations {
  my $file = shift;
  my $in = read_lines($file);
  my (%ids, @vars, @rows);
  my $id = sub {
    my $name = shift;
    $ids{$name} //= do {push @vars, $name; $#vars};
  };

  for my $i (0 .. (@$in - 1)) {
    my $l = $in->[$i];
    my @w = split /\s+/, $l;
    my $p = shift @w;
    shift @w;
    if ($w[0] eq 'at') {
      my ($x, $y) = split /,/, $w[1];
      push @rows, [{$id->($p) => 1}, $x, $y];
    } elsif ($w[0] eq 'between') {
      push @rows,
        [{$id->($p) => 2, $id->($w[1]) => -1, $id->($w[3]) => -1}, 0, 0];
    } elsif ($w[1] eq 'from') {
      my ($dx, $dy) = split /,/, $w[0];
      push @rows, [{$id->($p) => 1, $id->($w[2]) => -1}, $dx, $dy];
    } else {
      die "$i: $l\n";
    }
  }
  return {ids => \%ids, vars => \@vars, rows => \@rows};
}

sub calc {
  my ($in) = @_;
  my ($ids, $vars, $rows) = @{$in}{qw/ids vars rows/};

  my $ncols = scalar @$vars;
  my $nrows = scalar @$rows;
  my @mat;
  for my $r (@$rows) {
    my @row = (0) x ($ncols + 2);
    $row[$_] = $r->[0]{$_} for keys %{$r->[0]};
    $row[$ncols] = $r->[1];
    $row[$ncols + 1] = $r->[2];
    push @mat, \@row;
  }

  my $pivot_row = 0;
  my %pivot_col_to_row;
  for my $col (0 .. $ncols - 1) {
    last if $pivot_row >= $nrows;
    my $best = $pivot_row;
    for my $r ($pivot_row + 1 .. $nrows - 1) {
      $best = $r if abs($mat[$r][$col]) > abs($mat[$best][$col]);
    }
    next if abs($mat[$best][$col]) < 1e-9;

    @mat[$pivot_row, $best] = @mat[$best, $pivot_row];
    my $div = $mat[$pivot_row][$col];
    $mat[$pivot_row][$_] /= $div for $col .. $ncols + 1;

    for my $r (0 .. $nrows - 1) {
      next if $r == $pivot_row;
      my $factor = $mat[$r][$col];
      next if abs($factor) < 1e-9;
      $mat[$r][$_] -= $factor * $mat[$pivot_row][$_] for $col .. $ncols + 1;
    }
    $pivot_col_to_row{$col} = $pivot_row++;
  }

  my ($p1, $p2) = ('-1,-1', '-1,-1');
  if (exists $ids->{'SHOVEL'}) {
    my $row = $pivot_col_to_row{$ids->{'SHOVEL'}};
    $p1 = "@{[ int($mat[$row][$ncols]),int($mat[$row][$ncols + 1])]}";
  }
  if (exists $ids->{'X'}) {
    my $row = $pivot_col_to_row{$ids->{'X'}};
    $p2 = "@{[ int($mat[$row][$ncols]),int($mat[$row][$ncols + 1])]}";
  }
  return [$p1, $p2];
}

RunTests(sub {my $f = shift; calc($reader->($f), @_)}) if (TEST);

my $res = calc($i);
printf "Part 1: %s\nPart 2: %s\n", @$res;
