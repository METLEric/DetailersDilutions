#!/bin/sh
# Runs the logic tests. With only Apple's Command Line Tools installed,
# the Testing library has to be located explicitly.
cd "$(dirname "$0")" || exit 1
case "$(xcode-select -p)" in
*CommandLineTools*)
    F=/Library/Developer/CommandLineTools/Library/Developer/Frameworks
    exec swift test --disable-xctest --enable-swift-testing -Xswiftc -F -Xswiftc "$F" -Xlinker -F -Xlinker "$F" -Xlinker -rpath -Xlinker "$F" ;;
*) exec swift test ;;
esac
