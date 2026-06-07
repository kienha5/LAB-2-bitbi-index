# tests/runtests.jl
# Main test script

using Test

println("Running tests for Frequent Itemset Mining Project...")

@testset "Frequent Itemset Mining Tests" begin
    include("test_correctness.jl")
    include("test_benchmark.jl")
end
