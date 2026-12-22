StateMachine = Class{}

function StateMachine:init(states)
    self.empty = {
        name = "empty",
        render = function() end,
        update = function() end,
        processAI = function() end,
        enter = function() end,
        exit = function() end,
    }
    self.states = states or {} -- [name] -> [function that returns states]
    self.current = self.empty
end

function StateMachine:change(state_name, params)
    assert(self.states[state_name]) -- Checks if future state exists
    self.current:exit() -- Exits previous state

    self.current = self.states[state_name]() -- Changes current state for the future state, and also runs the new state's init method, but doesn't insert the given parameters yet
    self.current:enter(params) -- Boot up the new state effectively with the given params, if any
end

function StateMachine:update(dt)
    self.current:update(dt)
end

function StateMachine:render()
    self.current:render()
end

function StateMachine:processAI(params, dt)
    self.current:processAI(params, dt)
end

