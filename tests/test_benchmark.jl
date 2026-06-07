# tests/test_benchmark.jl

using Test
using BenchmarkTools
include("../src/utils.jl")
include("../src/algorithm/index_bittablefi.jl")
include("../src/algorithm/naive_dfs.jl")

@testset "Performance Benchmark" begin
    # We use the chess dataset for a quick benchmark
    chess_path = "data/benchmark/chess.txt"
    if isfile(chess_path)
        transactions = read_spmf(chess_path)
        minsup = 3000  # High minsup for quick test
        
        println("\n--- Benchmarking chess dataset (minsup=$minsup) ---")
        
        # Test correctness equality first
        res_index = index_bittablefi(transactions, minsup)
        res_naive = naive_dfs(transactions, minsup)
        
        @test length(res_index) == length(res_naive)
        
        println("Naive DFS:")
        @btime naive_dfs($transactions, $minsup)
        
        println("Index-BitTableFI:")
        @btime index_bittablefi($transactions, $minsup)
    else
        @warn "Chess dataset not found at $chess_path, skipping benchmark."
    end
end
