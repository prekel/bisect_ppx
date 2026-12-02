Keep the result type of a trailing function and count each arm of an
or-pattern separately. An attribute on a trailing function suppresses coverage
for its cases.

  $ echo '(lang dune 2.7)' > dune-project
  $ cat > dune <<'EOF'
  > (test
  >  (name test)
  >  (instrumentation (backend bisect_ppx)))
  > EOF
  $ cat > counted.ml <<'EOF'
  > let f = fun p : (int option -> int) -> function
  >   | None | Some 0 -> p
  >   | Some n -> p + n
  > EOF
  $ cat > excluded.ml <<'EOF'
  > let f = fun p -> function[@coverage off]
  >   | None -> p
  >   | Some n -> p + n
  > EOF
  $ cat > test.ml <<'EOF'
  > [@@@coverage exclude_file]
  > let () =
  >   let f = Counted.f 3 in
  >   assert (f None = 3);
  >   assert (f (Some 2) = 5);
  >   assert (Excluded.f 3 (Some 2) = 5)
  > EOF
  $ dune runtest --instrument-with bisect_ppx --force
  $ bisect-ppx-report summary --per-file
   66.67 %   2/3   counted.ml
  100.00 %   0/0   excluded.ml
   66.67 %   2/3   Project coverage
