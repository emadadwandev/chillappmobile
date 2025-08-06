class ApiResponse<T> {
  final bool isSuccess;
  final T? data;
  final String? error;
  final Map<String, dynamic>? pagination;

  ApiResponse.success(this.data, {this.pagination}) 
      : isSuccess = true, error = null;
  
  ApiResponse.error(this.error) 
      : isSuccess = false, data = null, pagination = null;
}
