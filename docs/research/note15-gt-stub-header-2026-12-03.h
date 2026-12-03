/* Minimal stub environment to compile ndr_pull_USER_INFO_1_CONTAINER
   from BOTH pristine-vulnerable and patched 3.0.37 trees, isolating the
   loop-head shape difference. Semantics preserved, everything else stubbed. */
typedef unsigned int uint32_t;
typedef unsigned short uint16_t;
typedef int NTSTATUS;
struct TALLOC_CTX; typedef struct TALLOC_CTX TALLOC_CTX;
struct ndr_pull {
    TALLOC_CTX *mem_ctx;
    int current_mem_ctx_flags;
    uint32_t array_sizes[8];  /* stand-in so ndr_get_array_size compiles */
};
struct USER_INFO_1 { uint16_t name_idx; };
struct USER_INFO_1_CONTAINER { uint32_t entries_read; struct USER_INFO_1 *user1; };

#define NDR_SCALARS 1
#define NDR_BUFFERS 2
#define NDR_CHECK(x) do { NTSTATUS _r_ = (x); if (_r_) return _r_; } while (0)
#define NDR_PULL_GET_MEM_CTX(ndr) ((ndr)->mem_ctx)
#define NDR_PULL_SET_MEM_CTX(ndr, c, f) do { (ndr)->mem_ctx = (c); } while (0)
#define NDR_PULL_ALLOC(ndr, p) do { (p) = talloc_zero((ndr)->mem_ctx, sizeof(*(p))); } while (0)
#define NDR_PULL_ALLOC_N(ndr, p, n) do { (p) = talloc_array((ndr)->mem_ctx, sizeof(*(p)), (n)); } while (0)

extern NTSTATUS ndr_pull_align(struct ndr_pull *ndr, int size);
extern NTSTATUS ndr_pull_uint32(struct ndr_pull *ndr, int f, uint32_t *v);
extern NTSTATUS ndr_pull_generic_ptr(struct ndr_pull *ndr, uint32_t *p);
extern NTSTATUS ndr_pull_array_size(struct ndr_pull *ndr, void *p);
extern uint32_t ndr_get_array_size(struct ndr_pull *ndr, void *p);
extern NTSTATUS ndr_check_array_size(struct ndr_pull *ndr, void *p, uint32_t n);
extern NTSTATUS ndr_pull_USER_INFO_1(struct ndr_pull *ndr, int f, struct USER_INFO_1 *r);
extern void *talloc_zero(const void *c, int size);
extern void *talloc_array(const void *c, int size, uint32_t n);
#define NULL ((void*)0)
#define NT_STATUS_OK 0
