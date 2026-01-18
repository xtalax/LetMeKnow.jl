using LetMeKnow
using Test

@testset "LetMeKnow.jl" begin
    @testset "Verbosity Constants" begin
        @test SILENT == 0
        @test QUIET == 1
        @test NORMAL == 2
        @test VERBOSE == 3
        @test DEBUG == 4
        @test SILENT < QUIET < NORMAL < VERBOSE < DEBUG
    end

    @testset "Verbosity Setting" begin
        # Save original level
        original = LetMeKnow.Verbosity.LEVEL[]

        set_verbosity!(SILENT)
        @test LetMeKnow.Verbosity.LEVEL[] == SILENT

        set_verbosity!(DEBUG)
        @test LetMeKnow.Verbosity.LEVEL[] == DEBUG

        set_verbosity!(NORMAL)
        @test LetMeKnow.Verbosity.LEVEL[] == NORMAL

        # Restore original
        set_verbosity!(original)
    end

    @testset "Verbosity Filtering" begin
        # Save original level
        original = LetMeKnow.Verbosity.LEVEL[]

        # At SILENT level, only SILENT notifications pass (level <= verbosity)
        set_verbosity!(SILENT)
        @test letmeknow("Test", "Message", level=QUIET) == false
        @test letmeknow("Test", "Message", level=NORMAL) == false
        @test letmeknow("Test", "Message", level=DEBUG) == false

        # At NORMAL level, VERBOSE and DEBUG should be suppressed
        set_verbosity!(NORMAL)
        @test letmeknow("Test", "Message", level=DEBUG) == false
        @test letmeknow("Test", "Message", level=VERBOSE) == false

        # Restore original
        set_verbosity!(original)
    end

    @testset "Macro Expansion" begin
        original = LetMeKnow.Verbosity.LEVEL[]

        set_verbosity!(SILENT)
        @test (@letmeknow NORMAL "Test" "Message") == false

        set_verbosity!(original)
    end

    @static if Sys.islinux()
        @testset "Linux Backend" begin
            @testset "has_notify_send" begin
                # This should return a boolean
                result = LetMeKnow.has_notify_send()
                @test result isa Bool
            end

            @testset "Notification Sending" begin
                if LetMeKnow.has_notify_send()
                    original = LetMeKnow.Verbosity.LEVEL[]
                    set_verbosity!(DEBUG)

                    # Test basic notification
                    @test letmeknow("LetMeKnow Test", "Running tests") == true

                    # Test with options
                    @test letmeknow("Test Options", "With urgency",
                                    urgency=:low, timeout=1000) == true

                    set_verbosity!(original)
                else
                    @warn "notify-send not available, skipping send tests"
                end
            end

            @testset "linux_notify Options" begin
                if LetMeKnow.has_notify_send()
                    # Test different urgency levels
                    @test LetMeKnow.linux_notify("Test", "low", urgency=:low) == true
                    @test LetMeKnow.linux_notify("Test", "normal", urgency=:normal) == true
                    @test LetMeKnow.linux_notify("Test", "critical",
                                                  urgency=:critical, timeout=1000) == true

                    # Test with icon parameter (may warn if icon not found, but shouldn't fail)
                    result = LetMeKnow.linux_notify("Test", "with icon", icon="info")
                    @test result isa Bool
                end
            end
        end
    end
end
