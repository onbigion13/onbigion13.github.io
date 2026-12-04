### Neural Network Robustness and Custom Operators

**2022-2025, Algorithm research and development**

* **Event-based adversarial attacks:** independently designed and implemented attacks on spiking neural networks, including data preprocessing, differentiable frame extraction, and attack optimization. Used Gumbel-Softmax to relax discrete events, adaptive sampling to handle varying inference steps, and L1 regularization to constrain perturbations.
* **Attack evaluation:** compared methods and evaluated individual components on four event datasets and two spiking ResNet architectures. On DVS128-Gesture with SpikingJelly ResNet-18, the average attack success rate over 1-16 inference steps reached 91.97%, exceeding the strongest compared fixed-step baseline (Gumbel) by 5.40 percentage points.
* **Network design and CUDA development:** proposed VexNet with non-iterative feature aggregation and weight sharing, implemented C++/CUDA operators, and integrated them into the model.
* **VexNet evaluation:** the model with weight sharing across all channels achieved 92.52% accuracy on CIFAR-10, improving on the dynamic-routing capsule network by 0.31 percentage points while reducing parameters from 2.59 million to 1.29 million.

### Language Model Quantization and Spiking Conversion

**First half of 2024 to second half of 2025, Algorithm implementation and experimental framework development**

* **Language model experiments:** used OmniQuant and PrefixQuant for quantization and spiking conversion experiments on Llama 2 (7B/13B/70B), Llama 3 (8B/70B), Qwen2-7B, and Mistral-7B-v0.3. Implemented algorithms and built the code framework for the temporal-coding spiking LLM paper accepted at NeurIPS 2026.
* **Spiking components and evaluation:** implemented multiple spiking neuron types and spiking counterparts of floating-point operators and layers; evaluated conversion errors and downstream task performance in collaboration with theoretical research partners.
* **Vision Transformer conversion:** built research code with scaled spiking neurons, quantized activation replacement, and adapted attention and feed-forward modules; implemented training, checkpoint loading, and evaluation of classification accuracy and firing rates across inference step counts.

### Medical Image Recognition and Detection

**2024, Algorithm team lead, collaborating with medical teams at Jilin University**

* **Algorithm development:** led three master's students in code development and experiments; built image processing, training, and evaluation frameworks using models including ResNet-18, ResNet-50, and VGG-19 for tumor-stroma ratio analysis, cancer image classification, and spinal osteophyte detection.
* **Data and annotation:** collaborated with medical teams on image annotation using tools including ImageScope, and organized images and annotations into training and evaluation inputs.
* **Team coordination:** coordinated algorithm implementation, model training, and result analysis, and communicated task requirements and experimental findings with medical partners responsible for data and clinical annotation.
