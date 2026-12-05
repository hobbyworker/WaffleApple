//
//  WaffleTests.swift
//  WaffleTests
//
//  The tests that need the app itself — its bundle, its windows, its views — one
//  subject each in the sibling files. The host is the app (`TEST_HOST`), so they run
//  inside a real process whose `applicationDidFinishLaunching` has completed. The
//  layers' own tests run without it: `swift test --package-path Packages/WaffleKit`.
//
