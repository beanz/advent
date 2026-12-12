#!/usr/bin/env perl
use warnings FATAL => 'all';
use strict;
use v5.10;
use lib "../../lib-perl";
no warnings 'portable';
use AoC::Helpers qw/:all/;
use POE::XS::Queue::Array;

#use Carp::Always qw/carp verbose/;
$; = $" = ',';

my $file = shift // "input.txt";

my $reader = \&read_stuff;
my $i = $reader->($file);

use constant {
  UP => 0,
  DOWN => 1,
  LEFT => 2,
  RIGHT => 3,
};
my @REV = ([0, -1, DOWN], [0, 1, UP], [-1, 0, RIGHT], [1, 0, LEFT]);

sub read_stuff {
  my ($file) = @_;
  my $c = read_slurp($file);
  my $in = {
    map {
      my @r = split /\n\n/, $_;
      my $k = shift @r;
      $k =~ s/Room \"(.)\":/$1/ || die "L: $k\n";
      @r = map {DenseMap->from_lines([split /\n/, $_])} @r;
      $k => {r => $r[0], m => $r[1]}
    } split /\n\n\n/,
    $c
  };
  my $i = {r => $in, c => {}};
  my ($w, $h);
  for my $room (keys %{$i->{r}}) {
    my $r = $i->{r}->{$room};
    unless (defined $w) {
      $w = $r->{m}->width;
      $h = $r->{m}->height;
    }

    die "mundane width in $room" unless ($r->{m}->width == $w);
    die "mundane height in $room" unless ($r->{m}->height == $h);
    die "recursive width in $room" unless ($r->{r}->width == $w);
    die "recursive height in $room" unless ($r->{r}->height == $h);

    my @e;
    for my $y (0 .. $h - 1) {
      push @e, [0, $y, LEFT] if ($r->{m}->get(0, $y) eq '.');
      push @e, [$w - 1, $y, RIGHT] if ($r->{m}->get($w - 1, $y) eq '.');
    }
    for my $x (0 .. $w - 1) {
      push @e, [$x, 0, UP] if ($r->{m}->get($x, 0) eq '.');
      push @e, [$x, $h - 1, DOWN] if ($r->{m}->get($x, $h - 1) eq '.');
    }

    die "entrances in room $room" unless (@e == 4);

    $r->{d} = [1e9 x 16];
    for my $i (0 .. 3) {
      my ($x1, $y1, $s1) = @{$e[$i]};
      for my $j ($i + 1 .. 3) {
        my ($x2, $y2, $s2) = @{$e[$j]};
        my $d = $r->{m}->bfs($x1, $y1, $x2, $y2) // next;
        $r->{d}->[$s1 + ($s2 << 2)] = $d;
        $r->{d}->[$s2 + ($s1 << 2)] = $d;
      }
    }
  }
  $i->{w} = $w;
  $i->{h} = $h;
  return $i;
}

sub key {
  ((($_[0] << 5) + $_[1]) << 2) + $_[2];
}

sub unkey {
  my ($k) = @_;
  my $dir = $k & 3;
  $k >>= 2;
  my $y = $k & 0x1f;
  $k >>= 5;
  return [$k, $y, $dir];
}

sub solve {
  my ($in, $name, $depth, $start, $end) = @_;
  my $room = $in->{r}->{$name};

  if ($depth == 0) {
    return $room->{d}->[$start + ($end << 2)];
  }

  my $k = pack "S*", ord($name), $depth, $start, $end;
  return $in->{c}->{$k} if (exists $in->{c}->{$k});

  my ($w, $h) = ($in->{w}, $in->{h});
  my $todo = POE::XS::Queue::Array->new();
  my $size = key($in->{w}, $in->{h}, RIGHT);
  my @v = 0 x $size;
  my @t = 0 x $size;
  my @best = 1e9 x $size;

  my $dim = ($start == LEFT || $start == RIGHT) ? $h - 1 : $w - 1;
  for my $i (0 .. $dim) {
    my ($sx, $sy) =
        $start == UP ? ($i, 0)
      : $start == DOWN ? ($i, $h - 1)
      : $start == LEFT ? (0, $i)
      : ($w - 1, $i);
    my $s_id = key($sx, $sy, $start);
    $best[$s_id] = 0;
    $todo->enqueue(0, $s_id);
  }

  $dim = ($end == LEFT || $end == RIGHT) ? $h - 1 : $w - 1;
  for my $i (0 .. $dim) {
    my ($ex, $ey) =
        $end == UP ? ($i, 0)
      : $end == DOWN ? ($i, $h - 1)
      : $end == LEFT ? (0, $i)
      : ($w - 1, $i);
    $t[key($ex, $ey, $end)] = 1;
  }

  sub maybe {
    my ($todo, $best, $d, $state) = @_;
    return if (defined $best->[$state] && $d >= $best->[$state]);
    $best->[$state] = $d;
    $todo->enqueue($d, $state);
  }

  while ($todo->get_item_count() > 0) {
    my ($d, undef, $cur) = $todo->dequeue_next();
    next if ($v[$cur]);
    $v[$cur] = 1;
    my ($x, $y, $side) = @{unkey($cur)};

    if ($t[$cur]) {
      return $in->{c}->{$k} = $d;
    }

    my $nr = $room->{r}->get($x, $y);
    for my $ns (LEFT, RIGHT, UP, DOWN) {
      next if ($ns == $side);
      my $next = key($x, $y, $ns);
      next if ($v[$next]);
      my $cost = solve($in, $nr, $depth - 1, $side, $ns);
      next unless (defined $cost);
      maybe($todo, \@best, $d + $cost, $next);
    }

    my ($dx, $dy, $opp) = @{$REV[$side]};
    $x += $dx;
    $y += $dy;
    next if ($x < 0 || $x >= $in->{w} || $y < 0 || $y >= $in->{h});
    my $next = key($x, $y, $opp);
    next if ($v[$next]);
    maybe($todo, \@best, $d + 1, $next);
  }

  return $in->{c}->{$k} = undef;
}

sub calc {
  my ($in) = @_;
  my $p1 = solve($in, 'T', 9, LEFT, RIGHT);
  return [$p1, 2];
}

RunTests(sub {my $f = shift; calc($reader->($f), @_)}) if (TEST);

my $res = calc($i);
printf "Part 1: %s\nPart 2: %s\n", @$res;
