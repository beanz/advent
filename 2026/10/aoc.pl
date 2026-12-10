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
  my $in = read_chunks($file);
  my @r = map {DenseMap->from_lines([split /\n/, $_])} @$in;
  return \@r;
}

use POE::XS::Queue::Array;

sub solve_astar {
  my ($m, $r) = @_;
  my ($W, $H) = ($m->width, $m->height);

  my @dist;
  my @bfs_q;
  for my $y (0 .. $H - 1) {
    for my $x (0 .. $W - 1) {
      my $ch = $m->get($x, $y);
      if ($ch eq 'S') {
        $dist[$y][$x] = 0;
        push @bfs_q, [$x, $y, 0];
      } else {
        $dist[$y][$x] = 999_999;
      }
    }
  }

  my @dirs = ([0, -1], [0, 1], [-1, 0], [1, 0]);
  while (@bfs_q) {
    my ($cx, $cy, $d) = @{ shift @bfs_q };
    for my $o (@dirs) {
      my ($nx, $ny) = ($cx + $o->[X], $cy + $o->[Y]);
      next if $nx < 0 || $ny < 0 || $nx >= $W || $ny >= $H;
      next if $m->get($nx, $ny) eq '#';
      if ($dist[$ny][$nx] > $d + 1) {
        $dist[$ny][$nx] = $d + 1;
        push @bfs_q, [$nx, $ny, $d + 1];
      }
    }
  }

  my $calc_h = sub {
    my ($bots) = @_;
    my $max_d = 0;
    for my $b (@$bots) {
      my $d = $dist[$b->[Y]][$b->[X]];
      $max_d = $d if $d > $max_d;
    }
    return $max_d;
  };

  my @init = sort { $a->[X] <=> $b->[X] || $a->[Y] <=> $b->[Y] } @$r;
  my $init_h = $calc_h->(\@init);
  return -1 if $init_h >= 999_999;
  return 0  if $init_h == 0;

  my $pq = POE::XS::Queue::Array->new();
  my $init_key = pack('S*', map { $_->[X], $_->[Y] } @init);
  my %best_g = ($init_key => 0);

  $pq->enqueue($init_h, [\@init, 0]);

  while (my ($priority, $id, $payload) = $pq->dequeue_next()) {
    last unless defined $payload;
    my ($rr, $g) = @$payload;

    my $k = pack('S*', map { $_->[X], $_->[Y] } @$rr);
    next if $g > $best_g{$k};

    for my $o (@dirs) {
      my ($dx, $dy) = @$o;

      my @ordered = sort {
        ($b->[X] * $dx + $b->[Y] * $dy) <=> ($a->[X] * $dx + $a->[Y] * $dy)
      } @$rr;

      my %occupied;
      my @n;
      my $c = 0;

      for my $bot (@ordered) {
        my ($nx, $ny) = ($bot->[X] + $dx, $bot->[Y] + $dy);
        if ($m->get($nx, $ny) eq '#' || $occupied{"$nx,$ny"}) {
          ($nx, $ny) = ($bot->[X], $bot->[Y]);
        }
        $occupied{"$nx,$ny"} = 1;
        $c++ if $m->get($nx, $ny) eq 'S';
        push @n, [$nx, $ny];
      }

      my $ng = $g + 1;
      return $ng if $c == @init;

      @n = sort { $a->[X] <=> $b->[X] || $a->[Y] <=> $b->[Y] } @n;
      my $nk = pack('S*', map { $_->[X], $_->[Y] } @n);

      if (!exists $best_g{$nk} || $ng < $best_g{$nk}) {
        $best_g{$nk} = $ng;
        my $nh = $calc_h->(\@n);
        $pq->enqueue($ng + $nh, [\@n, $ng]);
      }
    }
  }

  return -1;
}

sub calc {
  my ($in) = @_;
  my ($p1, $p2) = (1, 1);
  for my $m (@$in) {
    my @r;
    for my $x (1 .. $m->width - 2) {
      push @r, [$x, 1] if ($m->get($x, 1) eq '@');
    }
    my $s1 = 0;
    for my $r (@r) {
      my $st = solve_astar($m, [$r]);
      #print "1: @$r $st\n";
      $s1 += $st;
    }
    my $st = solve_astar($m, \@r);
    #print "2: $st\n";
    $p2 *= $st;
    $p1 *= $s1;
  }
  return [$p1, $p2];
}

RunTests(sub {my $f = shift; calc($reader->($f), @_)}) if (TEST);

my $res = calc($i);
printf "Part 1: %s\nPart 2: %s\n", @$res;
