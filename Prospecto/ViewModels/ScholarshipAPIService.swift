import Foundation

class ScholarshipAPIService {
    // A mock URL just for demonstrating fetching capability.
    private let endpointURL = URL(string: "https://api.example.com/scholarships")!
    
    enum APIError: Error {
        case invalidResponse
        case networkError(Error)
        case decodingError(Error)
    }
    
    func fetchScholarships() async throws -> [Scholarship] {
        do {
            let (data, response) = try await URLSession.shared.data(from: endpointURL)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode) else {
                throw APIError.invalidResponse
            }
            
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode([Scholarship].self, from: data)
            
        } catch let error as URLError {
            throw APIError.networkError(error)
        } catch let error as DecodingError {
            throw APIError.decodingError(error)
        } catch {
            throw APIError.networkError(error)
        }
    }
}
