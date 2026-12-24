FROM nvidia/cuda:12.6.3-cudnn-devel-ubuntu24.04 AS builder

RUN apt-get update && apt-get install -y \
    cmake build-essential git libssl-dev libgomp1 \
    && rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 https://github.com/ggerganov/llama.cpp /llama.cpp

WORKDIR /llama.cpp
# GGML_BACKEND_DL compiles CUDA as a dynamic backend; combined with
# --allow-shlib-undefined this matches the upstream cuda.Dockerfile pattern
# where libcuda.so is injected at runtime by the NVIDIA container runtime.
RUN cmake -B build \
    -DGGML_CUDA=ON \
    -DGGML_BACKEND_DL=ON \
    -DGGML_CPU_ALL_VARIANTS=ON \
    -DGGML_NATIVE=OFF \
    -DLLAMA_BUILD_TESTS=OFF \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_EXE_LINKER_FLAGS=-Wl,--allow-shlib-undefined \
    && cmake --build build --config Release --target llama-server -j$(nproc)

FROM nvidia/cuda:12.6.3-cudnn-runtime-ubuntu24.04

RUN apt-get update && apt-get install -y libgomp1 && rm -rf /var/lib/apt/lists/*

COPY --from=builder /llama.cpp/build/bin/llama-server /usr/local/bin/llama-server
COPY --from=builder /llama.cpp/build/bin/*.so* /usr/local/lib/
RUN ldconfig

EXPOSE 8000
ENTRYPOINT ["/usr/local/bin/llama-server"]
