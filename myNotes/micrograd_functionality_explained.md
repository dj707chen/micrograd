# Micrograd Functionality Explanation

Micrograd provides a **tiny autograd engine** and **neural network library** for educational purposes. Here's what it does:

## 1. Autograd Engine (`engine.py`)

The core is the `Value` class, which implements **automatic differentiation** (backpropagation) over scalar values.

### Key Features

**Scalar Value Wrapper:**
- Wraps a single number and tracks its gradient
- Builds a computational graph automatically as you perform operations

**Supported Operations:**
- Addition (`+`), subtraction (`-`)
- Multiplication (`*`), division (`/`)
- Power (`**`)
- ReLU activation function
- Supports both forward and reverse operations (e.g., `a + b` and `5 + a`)

**Automatic Differentiation:**
- `backward()` method computes gradients for all variables in the computation graph
- Uses topological sort to traverse the graph in correct order
- Applies chain rule automatically to compute derivatives

### Example Usage

```python
x = Value(2.0)
y = Value(3.0)
z = x * y + x**2
z.backward()  # Computes dz/dx and dz/dy
print(x.grad)  # Gradient of z with respect to x
```

## 2. Neural Network Library (`nn.py`)

Provides PyTorch-like building blocks for creating neural networks.

### Components

**Module (Base Class):**
- `parameters()` - returns all learnable parameters
- `zero_grad()` - resets all gradients to zero

**Neuron:**
- Single neuron with weights and bias
- Computes weighted sum: `w₁x₁ + w₂x₂ + ... + b`
- Optional ReLU activation

**Layer:**
- Collection of neurons running in parallel
- Creates a layer of `nout` neurons, each taking `nin` inputs

**MLP (Multi-Layer Perceptron):**
- Full neural network with multiple layers
- Takes architecture like `MLP(2, [16, 16, 1])` = 2 inputs → 16 neurons → 16 neurons → 1 output
- Last layer is linear (no ReLU), others use ReLU

### Example Usage

```python
model = MLP(2, [16, 16, 1])  # 2-input, 2 hidden layers, 1 output
x = [Value(1.0), Value(-2.0)]
output = model(x)
loss = output**2  # Some loss function
loss.backward()  # Compute gradients for all weights
```

## 3. Training Workflow

The typical usage pattern:

```python
# Forward pass
scores = [model(x) for x in inputs]
loss = compute_loss(scores, targets)

# Backward pass
model.zero_grad()
loss.backward()

# Update parameters (manual SGD)
for p in model.parameters():
    p.data -= learning_rate * p.grad
```

## Key Educational Value

1. **Simplicity:** Only ~100 lines for autograd, ~50 lines for neural nets
2. **Clarity:** Shows exactly how backpropagation works without library magic
3. **Scalar Operations:** Unlike PyTorch (tensors), this works on individual scalars, making the computation graph explicit
4. **Complete:** Despite simplicity, can train real neural networks (see demo.ipynb - achieves 100% accuracy on moon dataset)

## Comparison to PyTorch

| Feature | Micrograd | PyTorch |
|---------|-----------|---------|
| Operations | Scalars | Tensors (arrays) |
| Speed | Slow (educational) | Fast (optimized) |
| Complexity | ~150 lines | Millions of lines |
| Purpose | Learning | Production |
| Backprop | Explicit, visible | Hidden in C++ |

## Testing

The tests (`test/test_engine.py`) verify correctness by comparing micrograd's gradient calculations against PyTorch's, ensuring the implementation is mathematically correct.

### Test Example

```python
# Micrograd computation
x = Value(-4.0)
z = 2 * x + 2 + x
q = z.relu() + z * x
h = (z * z).relu()
y = h + q + q * x
y.backward()

# PyTorch computation (same operations)
x_pt = torch.Tensor([-4.0]).double()
x_pt.requires_grad = True
z_pt = 2 * x_pt + 2 + x_pt
# ... same operations ...
y_pt.backward()

# Verify gradients match
assert x.grad == x_pt.grad.item()
```

## Architecture Details

### Value Class Structure

Each `Value` object contains:
- `data`: The scalar value
- `grad`: The gradient (derivative)
- `_prev`: Set of parent Values in the computation graph
- `_op`: The operation that created this Value (for debugging)
- `_backward`: Function to compute gradients during backpropagation

### Computation Graph

When you write: `z = x * y + w`

Micrograd builds:
```
    x ──┐
        ├──> (*)──> temp1 ──┐
    y ──┘                   ├──> (+)──> z
                        w ──┘
```

The `backward()` method traverses this graph in reverse, applying the chain rule at each node.

## Real-World Example

The `demo.ipynb` notebook demonstrates training a binary classifier on the moons dataset:

1. **Dataset:** 100 samples, 2 features, 2 classes
2. **Model:** MLP with [2 → 16 → 16 → 1] architecture (337 parameters)
3. **Loss:** SVM max-margin loss
4. **Optimizer:** SGD with learning rate = 1.0
5. **Result:** 100% accuracy after 100 training steps
6. **Visualization:** Shows decision boundary separating the two classes

This proves that despite its simplicity, micrograd can train real neural networks that solve actual machine learning problems!
