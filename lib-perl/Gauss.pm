package Gauss;

use strict;
use warnings;
use v5.10;

use constant {DEBUG => $ENV{AoC_DEBUG} // 0};

require Exporter;

our @ISA = qw/Exporter/;

our %EXPORT_TAGS = ('all' => [qw()]);
our @EXPORT_OK = (@{$EXPORT_TAGS{'all'}});
our @EXPORT = qw();
our $VERSION = '0.01';

sub new {
  my ($pkg) = @_;
  return bless {
    equations => [],
    vars => [],
    ids => {},
  }, $pkg;
}

sub id {
  my ($self, $name) = @_;
  $self->{ids}->{$name} //= do {
    my $id = @{$self->{vars}};
    push @{$self->{vars}}, $name;
    $id;
  };
}

sub equation {
  my ($self, $terms, @s) = @_;
  if (exists $self->{s_cols}) {
    die "expected $self->{s_cols} solution columns got: @s"
      if (@s != $self->{s_cols});
  } else {
    $self->{s_cols} = @s;
  }
  my %t;
  for my $k (keys %$terms) {
    $t{$self->id($k)} = $terms->{$k};
  }
  push @{$self->{equations}}, [\%t, @s];
}

sub _gcd {
  my ($a, $b) = (abs($_[0]), abs($_[1]));
  ($a, $b) = ($b, $a % $b) while $b;
  return $a;
}

sub _reduce_row {
  my ($row) = @_;
  my $g = 0;
  for my $v (@$row) {
    next if $v == 0;
    $g = $g ? _gcd($g, $v) : abs($v);
    last if $g == 1;
  }
  if ($g > 1) {
    $_ /= $g for @$row;
  }
}

sub _solve {
  my ($self) = @_;
  my $ncols = scalar @{$self->{vars}};
  my $scols = $self->{s_cols} // 0;
  my $width = $ncols + $scols;
  my $nrows = scalar @{$self->{equations}};

  my @mat;
  for my $r (@{$self->{equations}}) {
    my @row = (0) x $width;
    $row[$_] = $r->[0]{$_} for keys %{$r->[0]};
    @row[$ncols .. $width - 1] = @{$r}[1 .. $scols] if $scols;
    push @mat, \@row;
  }

  my $pivot_row = 0;
  my %pivot_col_to_row;
  for my $col (0 .. $ncols - 1) {
    last if $pivot_row >= $nrows;

    my $best;
    for my $r ($pivot_row .. $nrows - 1) {
      next if $mat[$r][$col] == 0;
      $best = $r if !defined($best) || abs($mat[$r][$col]) < abs($mat[$best][$col]);
    }
    next unless defined $best;

    @mat[$pivot_row, $best] = @mat[$best, $pivot_row];

    if ($mat[$pivot_row][$col] < 0) {
      $_ = -$_ for @{$mat[$pivot_row]}[$col .. $width - 1];
    }

    my $piv = $mat[$pivot_row][$col];

    for my $r (0 .. $nrows - 1) {
      next if $r == $pivot_row;
      my $factor = $mat[$r][$col];
      next if $factor == 0;

      for my $c (0 .. $width - 1) {
        $mat[$r][$c] = $piv * $mat[$r][$c] - $factor * $mat[$pivot_row][$c];
      }
      _reduce_row($mat[$r]);
    }

    $pivot_col_to_row{$col} = $pivot_row++;
  }

  $self->{pivot_col_to_row} = \%pivot_col_to_row;
  $self->{mat} = \@mat;
}

sub solve {
  my ($self, $for) = @_;
  my $id = $self->{ids}->{$for} // return;
  unless (exists $self->{mat}) {
    $self->_solve();
  }
  my $row = $self->{pivot_col_to_row}->{$id} // return;
  my $m = $self->{mat}->[$row];
  my $div = $m->[$id];
  my ($si, $ei) = (@$m - $self->{s_cols}, @$m - 1);
  [ map { $_ / $div } @{$m}[$si .. $ei] ];
}

1;
