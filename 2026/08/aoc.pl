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

sub read_stuff {
  my $file = shift;
  my $in = read_lines($file);
  my %m;
  for my $i (0 .. (@$in - 1)) {
    my $l = $in->[$i];
    if ($l =~ /^Seed: (\w+)$/) {
      $m{seed} = $1;
    } elsif ($l =~ /start: (\d+)$/) {
      $m{start} = $1;
    } elsif ($l =~ /length: (\d+)$/) {
      $m{len} = $1;
    } else {
      print "$i: $l\n";
      die;
    }
  }
  return \%m;
}

sub at {
    my ($seed,$l, $o) = @_;

    while ($o >= $l) {
        my $i = int((sqrt(8 * ($o - $l) + 1) - 1) / 2);
        my $block_o = $l + ($i * ($i + 1)) / 2;
        $o = 2 * $i - ($o - $block_o);
    }

    return substr($seed, $o, 1);
}

sub calc {
  my ($in) = @_;
  my $s = $in->{seed};
  my ($p1, $p2) = ('', '');
  for my $i (0 .. $in->{len} - 1) {
    $p1 .= at($in->{seed}, length $in->{seed}, $in->{start} - 1 + $i);
    $p2 .= at($in->{seed}, length $in->{seed}, 100000000000000+$in->{start} - 1 + $i);
  }

  return [$p1, $p2];
}

RunTests(sub {my $f = shift; calc($reader->($f), @_)}) if (TEST);

my $res = calc($i);
printf "Part 1: %s\nPart 2: %s\n", @$res;
