//
//  Queue.swift
//  nhl-daily
//
//  Created by Ben Faraone on 2025-11-30.
//

class Queue {
    
    var queue: [Any] = []
    var front: Int = 0
    var size: Int = 5
    
    
    func enqueue(value: Any) {
        let back = (front + queue.count) % size
        queue[back] = value
    }
    
    func dequeue() -> Any {
        
    }
}
