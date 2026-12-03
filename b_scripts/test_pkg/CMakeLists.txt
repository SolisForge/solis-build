cmake_minimum_required(VERSION 3.25)
project(test_pkg CXX)

add_executable(
    test
    ./src/main.cxx
    )

install(
    TARGETS test
)