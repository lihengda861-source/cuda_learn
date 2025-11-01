#include <cstdio>
#include <cuda.h>
#include <stdlib.h>
#include <cuda_runtime.h>

#define THREAD_PER_BLOCK 256

__global__ void reduce(float *d_in,float *d_out) {
    
}

bool check(float *out,float *res,int n){
    for(int i=0;i<n;i++){
        if(abs(out[i] - res[i]) > 0.005)
            return false;
    }
    return true;
}


int main() {

    const int N=32*1024*1024;
    float *input=(float *)malloc(N*sizeof(float));
    float *d_input;
    cudaMalloc((void **)&d_input, N*sizeof(float));

    int block_num=N/THREAD_PER_BLOCK;
    float *out=(float *)malloc((N/THREAD_PER_BLOCK)*sizeof(float));
    float *d_out;
    cudaMalloc((void **)&d_out,(N/THREAD_PER_BLOCK)*sizeof(float));
    float *res=(float *)malloc((N/THREAD_PER_BLOCK)*sizeof(float));

    for (int i=0; i<N; i++) 
    {
        input[i] = 2.0 * (float)drand48() - 1.0;
    }

    for(int i=0;i<block_num;i++){
        float cur=0;
        for(int j=0;j<THREAD_PER_BLOCK;j++){
            cur+=input[i*THREAD_PER_BLOCK+j];
        }
        res[i]=cur;
    }

    cudaMemcpy(d_input, input, N * sizeof(float), cudaMemcpyHostToDevice);

    dim3 Grid(N / THREAD_PER_BLOCK,1);
    dim3 Block(THREAD_PER_BLOCK,1);
    
    reduce<<<Grid, Block>>>(d_input, d_out);

    cudaMemcpy(out,d_out,block_num*sizeof(float),cudaMemcpyDeviceToHost);

    if(check(out,res,block_num))printf("the ans is right\n");
    else{
        printf("the ans is wrong\n");
        for(int i=0;i<block_num;i++){
            printf("%lf ",out[i]);
        }
        printf("\n");
    }

    cudaFree(d_input);
    cudaFree(d_out);

    printf("hello reduce\n");
    return 0;
}