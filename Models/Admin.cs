namespace ServerDB.Models
{
    //може називатись models, а може entity як на лекції
    public class Admin
    {
        public int Id { get; set; }
        public string Username { get; set; } = string.Empty;
        public string Password { get; set; } = string.Empty; 
    }
}
