# One addition of two small arrays in Julia, for the post *The price of a small array*: a
# `Vector`, which lives on the heap as nimarray's array does, and a tuple, whose length is in
# its type and which needs no memory of its own. Prints one line of JSON, nanoseconds for one
# whole operation, the fastest of eleven rounds. Run by measure.py.
const SIZES = (1, 2, 3, 4, 10, 30, 100, 300, 1000, 3000)

ramp(n, first) = [first + (i % 7) for i in 0:n-1]
@noinline plus(a, b) = a .+ b

# The clock is read every `batch` runs; `donotdelete` keeps an answer nobody reads.
function ns(a, b)
    fastest = Inf
    for _ in 1:11
        reps, start, elapsed = 0, time_ns(), 0
        while elapsed < 10_000_000
            for _ in 1:200
                Base.donotdelete(plus(a, b))
            end
            reps += 200
            elapsed = time_ns() - start
        end
        fastest = min(fastest, elapsed / reps)
    end
    round(fastest; digits = 2)
end

row(pairs) = "{" * join(("\"$n\": $t" for (n, t) in pairs), ", ") * "}"
vectors = [(n, ns(ramp(n, 1.0), ramp(n, 2.0))) for n in SIZES]
tuples = [(n, ns(Tuple(ramp(n, 1.0)), Tuple(ramp(n, 2.0)))) for n in (1, 2, 3, 4, 10)]
bytes = [(n, Base.summarysize(ramp(n, 1.0))) for n in (0, 10)]
@assert plus(ramp(10, 1.0), ramp(10, 2.0)) == [3.0 + 2 * (i % 7) for i in 0:9]
println("{\"target\": \"Julia $VERSION\", \"sizes\": $(row(vectors)), \"tuple\": $(row(tuples)), \"bytes\": $(row(bytes))}")
