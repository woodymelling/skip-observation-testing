//
//  ObservableModel.swift
//  observation-testing
//
//  Created by Woodrow Melling on 12/1/26.
//

import Observation

@Observable
public class CounterModel {
    public init() {}

    public var count = 0

    public func increment() {
        count += 1
    }

    public func decrement() {
        count -= 1
    }
}

