# tests/test_correctness.jl

using Test
include("../src/utils.jl")
include("../src/algorithm/index_bittablefi.jl")

# Helper function to convert result list into a Dict of itemset (Set) -> support
function results_to_dict(results)
    return Dict(Set(itemset) => sup for (itemset, sup) in results)
end

@testset "Correctness Tests" begin

    @testset "Paper Example (Table 1)" begin
        # 1=A, 2=B, 3=C, 4=D, 5=E, 6=F, 7=G
        transactions = read_spmf("data/toy/paper_example.txt")
        minsup = 2
        
        results = index_bittablefi(transactions, minsup)
        res_dict = results_to_dict(results)
        
        # Total number of frequent itemsets mentioned in example: 43
        @test length(results) == 43
        
        # Spot check some specific itemsets mentioned in the paper:
        # Support of B=2, F=2, D=2, A=8, C=8, E=8, G=5
        @test res_dict[Set([2])] == 2  # B
        @test res_dict[Set([6])] == 2  # F
        @test res_dict[Set([4])] == 2  # D
        @test res_dict[Set([1])] == 8  # A
        @test res_dict[Set([3])] == 8  # C
        @test res_dict[Set([5])] == 8  # E
        @test res_dict[Set([7])] == 5  # G
        
        # Test Theorem 2 (subsume combinations of B which is FACE (6,1,3,5))
        # B combined with subsets of FACE should have support 2
        @test res_dict[Set([2, 6])] == 2 # BF
        @test res_dict[Set([2, 1])] == 2 # BA
        @test res_dict[Set([2, 6, 1, 3, 5])] == 2 # BFACE
        
        # Test that all output itemsets are correctly sorted ascendingly internally
        # which is required by SPMF
        for (itemset, sup) in results
            @test issorted(itemset)
        end
    end
    
    @testset "Simple Toy Dataset" begin
        transactions = read_spmf("data/toy/simple.txt")
        # 1 2 3
        # 1 2 4
        # 1 3 4
        # 1 2 3 4
        # 2 3 5
        # 1 3 5
        
        minsup = 3
        results = index_bittablefi(transactions, minsup)
        res_dict = results_to_dict(results)
        
        # 1 appears 5 times
        # 2 appears 4 times
        # 3 appears 5 times
        # 4 appears 3 times
        # 5 appears 2 times (not frequent)
        
        @test res_dict[Set([1])] == 5
        @test res_dict[Set([2])] == 4
        @test res_dict[Set([3])] == 5
        @test res_dict[Set([4])] == 3
        
        @test res_dict[Set([1, 2])] == 3
        @test res_dict[Set([1, 3])] == 4
        @test res_dict[Set([2, 3])] == 3
        @test res_dict[Set([1, 4])] == 3
        
        # 1,2,3 support is 2 (not freq)
        @test !haskey(res_dict, Set([1,2,3]))
    end

    @testset "Edge Cases" begin
        # Empty transactions
        @test isempty(index_bittablefi(Vector{Vector{Int}}(), 1))
        
        # minsup > all supports
        transactions = [[1, 2], [1, 3]]
        @test isempty(index_bittablefi(transactions, 3))
        
        # Single item
        transactions = [[1], [1], [1]]
        results = index_bittablefi(transactions, 2)
        @test length(results) == 1
        @test results[1] == ([1], 3)
    end
end
